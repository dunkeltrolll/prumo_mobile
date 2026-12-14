import 'dart:async';

import '../../domain/models/track.dart';

/// Fontes online suportadas pelo módulo isolado `lib/data/online/`.
enum OnlineProvider {
  youtube('youtube', 'YouTube', 'YouTube Music'),
  soundcloud('soundcloud', 'SoundCloud', 'SoundCloud');

  const OnlineProvider(this.sourceKey, this.shortLabel, this.displayLabel);

  final String sourceKey;
  final String shortLabel;
  final String displayLabel;

  static OnlineProvider? fromSourceKey(String key) {
    for (final p in values) {
      if (p.sourceKey == key) return p;
    }
    return null;
  }
}

/// Filtro de fonte na aba Explorar.
enum OnlineSearchFilter { all, youtube, soundcloud }

/// Representação de uma faixa vinda de uma fonte online antes (ou além) de
/// entrar na Biblioteca local.
class OnlineTrack {
  const OnlineTrack({
    required this.provider,
    required this.onlineId,
    required this.title,
    required this.artist,
    required this.durationMs,
    this.thumbnailUrl,
    this.pageUrl,
  });

  final OnlineProvider provider;
  final String onlineId;
  final String title;
  final String artist;
  final int durationMs;
  final String? thumbnailUrl;
  final String? pageUrl;

  String get onlineKey => '${provider.sourceKey}:$onlineId';

  /// ID negativo determinístico para faixas efêmeras (somente na fila).
  int get ephemeralId => -(onlineKey.hashCode.abs() % 1000000000 + 1);

  Track toTrack({
    int? persistedId,
    String? coverPath,
    bool isFavorite = false,
  }) =>
      Track(
        id: persistedId ?? ephemeralId,
        path: 'online://${provider.sourceKey}/$onlineId',
        title: title,
        artist: artist,
        album: provider.displayLabel,
        durationMs: durationMs,
        codec: provider == OnlineProvider.youtube ? 'OPUS' : 'AAC',
        coverPath: coverPath,
        isFavorite: isFavorite,
        source: provider.sourceKey,
        onlineId: onlineId,
        pageUrl: pageUrl,
        thumbnailUrl: thumbnailUrl,
      );

  Map<String, dynamic> toJson() => {
        'provider': provider.sourceKey,
        'onlineId': onlineId,
        'title': title,
        'artist': artist,
        'durationMs': durationMs,
        'thumbnailUrl': thumbnailUrl,
        'pageUrl': pageUrl,
      };

  static OnlineTrack? fromJson(Map<String, dynamic> json) {
    final provider =
        OnlineProvider.fromSourceKey((json['provider'] as String?) ?? '');
    final onlineId = (json['onlineId'] as String?)?.trim() ?? '';
    final title = (json['title'] as String?)?.trim() ?? '';
    final artist = (json['artist'] as String?)?.trim() ?? '';
    if (provider == null || onlineId.isEmpty || title.isEmpty) return null;
    return OnlineTrack(
      provider: provider,
      onlineId: onlineId,
      title: title,
      artist: artist.isEmpty ? 'Artista desconhecido' : artist,
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      pageUrl: json['pageUrl'] as String?,
    );
  }
}

/// Resultado da resolução de stream de áudio pronto para o `just_audio`.
class ResolvedAudioStream {
  const ResolvedAudioStream({
    required this.url,
    required this.codec,
    this.headers = const {},
  });

  final Uri url;
  final String codec;
  final Map<String, String> headers;
}

/// Informações do stream escolhido para download (formato original).
class DownloadStreamInfo {
  const DownloadStreamInfo({
    required this.url,
    required this.extension,
    required this.mimeType,
    required this.codec,
    this.totalBytes,
    this.headers = const {},
    this.isHls = false,
  });

  final Uri url;
  final String extension;
  final String mimeType;
  final String codec;
  final int? totalBytes;
  final Map<String, String> headers;
  final bool isHls;
}

/// Erro tratado e seguro para exibição ao usuário (nunca expõe URLs ou chaves).
class OnlineSourceException implements Exception {
  const OnlineSourceException({
    required this.provider,
    required this.userMessage,
    this.isRateLimited = false,
    this.isUnavailableItem = false,
  });

  final OnlineProvider provider;
  final String userMessage;
  final bool isRateLimited;
  final bool isUnavailableItem;

  @override
  String toString() => userMessage;
}

/// Interface comum para fontes online (YouTube, SoundCloud).
/// O restante do app conversa apenas com esta interface.
abstract interface class OnlineSource {
  OnlineProvider get provider;

  Future<List<OnlineTrack>> search(
    String query, {
    int limit = 15,
    int page = 0,
  });

  Future<ResolvedAudioStream> resolveAudioStream(String onlineId);

  Future<DownloadStreamInfo> resolveDownloadStream(String onlineId);

  Future<OnlineTrack?> resolveTrackFromUrl(String rawUrlOrId);

  void dispose();
}

/// Limitador de concorrência (máximo 2 requisições simultâneas) com espera
/// crescente (backoff) por fonte ao receber 429/403.
class OnlineRequestGuard {
  OnlineRequestGuard({this.maxConcurrent = 2});

  final int maxConcurrent;
  int _active = 0;
  final List<Completer<void>> _waiters = [];

  final Map<OnlineProvider, int> _failureCount = {};
  final Map<OnlineProvider, DateTime> _cooldownUntil = {};

  static const _backoffSeconds = [30, 120, 300];

  bool isCoolingDown(OnlineProvider provider) {
    final until = _cooldownUntil[provider];
    return until != null && DateTime.now().isBefore(until);
  }

  void recordRateLimit(OnlineProvider provider) {
    final count = (_failureCount[provider] ?? 0) + 1;
    _failureCount[provider] = count;
    final idx = (count - 1).clamp(0, _backoffSeconds.length - 1);
    _cooldownUntil[provider] =
        DateTime.now().add(Duration(seconds: _backoffSeconds[idx]));
  }

  void recordSuccess(OnlineProvider provider) {
    _failureCount.remove(provider);
    _cooldownUntil.remove(provider);
  }

  Future<T> run<T>(
    OnlineProvider provider,
    Future<T> Function() action, {
    required String unavailableMessage,
  }) async {
    if (isCoolingDown(provider)) {
      throw OnlineSourceException(
        provider: provider,
        userMessage: unavailableMessage,
        isRateLimited: true,
      );
    }

    while (_active >= maxConcurrent) {
      final c = Completer<void>();
      _waiters.add(c);
      await c.future;
    }
    _active++;
    try {
      final result = await action();
      recordSuccess(provider);
      return result;
    } on OnlineSourceException catch (e) {
      if (e.isRateLimited) recordRateLimit(provider);
      rethrow;
    } finally {
      _active--;
      if (_waiters.isNotEmpty) {
        _waiters.removeAt(0).complete();
      }
    }
  }
}
