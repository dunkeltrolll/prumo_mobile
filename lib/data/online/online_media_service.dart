import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/logging/problem_log_service.dart';
import '../../domain/models/track.dart';
import '../db/app_database.dart' show AppDatabase, ExploreCacheCompanion;
import '../platform/system_channel.dart';
import '../repositories/settings_repository.dart';
import '../repositories/track_repository.dart';
import 'online_source.dart';
import 'online_title_cleaner.dart';
import 'soundcloud_source.dart';
import 'youtube_source.dart';

/// Seção de recomendações exibida na aba Explorar ("PORQUE VOCÊ OUVE `<ARTISTA>`").
class ExploreSection {
  const ExploreSection({
    required this.title,
    required this.seedArtist,
    required this.tracks,
  });

  final String title;
  final String seedArtist;
  final List<OnlineTrack> tracks;

  Map<String, dynamic> toJson() => {
        'title': title,
        'seedArtist': seedArtist,
        'tracks': tracks.map((t) => t.toJson()).toList(),
      };

  static ExploreSection? fromJson(Map<String, dynamic> json) {
    final title = (json['title'] as String?)?.trim() ?? '';
    final seed = (json['seedArtist'] as String?)?.trim() ?? '';
    final rawTracks = json['tracks'] as List<dynamic>? ?? const [];
    final tracks = [
      for (final item in rawTracks)
        if (item is Map<String, dynamic>) ?OnlineTrack.fromJson(item),
    ];
    if (title.isEmpty || tracks.isEmpty) return null;
    return ExploreSection(title: title, seedArtist: seed, tracks: tracks);
  }
}

/// Resultado de busca unificada (YouTube + SoundCloud) com avisos por fonte.
class OnlineSearchResult {
  const OnlineSearchResult({
    this.tracks = const [],
    this.errors = const [],
    this.hasMore = false,
  });

  final List<OnlineTrack> tracks;
  final List<String> errors;
  final bool hasMore;
}

/// Serviço central do módulo isolado `lib/data/online/`.
///
/// Orquestra busca, recomendações (cache 12h), resolução sob demanda de stream
/// de áudio e cache local de miniaturas para o cartão de mídia.
class OnlineMediaService {
  OnlineMediaService({
    required this._db,
    required this._trackRepo,
    required this._settingsRepo,
    OnlineSource? youtube,
    OnlineSource? soundcloud,
    http.Client? httpClient,
  })  : _youtube = youtube ?? YoutubeSource(),
        _soundcloud = soundcloud ?? SoundCloudSource(),
        _http = httpClient ?? http.Client();

  final AppDatabase _db;
  final TrackRepository _trackRepo;
  final SettingsRepository _settingsRepo;
  final OnlineSource _youtube;
  final OnlineSource _soundcloud;
  final http.Client _http;
  final OnlineRequestGuard _guard = OnlineRequestGuard(maxConcurrent: 2);

  static const _cacheTtl = Duration(hours: 12);
  static const _recCacheKeyPrefix = 'explore_rec_v1:';

  OnlineSource _sourceFor(OnlineProvider provider) => switch (provider) {
        OnlineProvider.youtube => _youtube,
        OnlineProvider.soundcloud => _soundcloud,
      };

  String _unavailableMessageFor(OnlineProvider provider) => switch (provider) {
        OnlineProvider.youtube => AppStrings.exploreYoutubeUnavailable,
        OnlineProvider.soundcloud => AppStrings.exploreSoundCloudUnavailable,
      };

  /// Verifica se o acesso online é permitido agora (configuração + internet + Wi-Fi).
  Future<OnlineNetworkDecision> checkNetworkAllowed() async {
    final playback = _settingsRepo.loadPlayback();
    if (!playback.onlineListeningEnabled) {
      return OnlineNetworkDecision.disabled;
    }
    final net = await SystemChannel.getNetworkState();
    return OnlineTitleCleaner.evaluateNetwork(
      onlineEnabled: playback.onlineListeningEnabled,
      wifiOnly: playback.onlineWifiOnly,
      hasInternet: net.hasInternet,
      isWifi: net.isWifi,
    );
  }

  /// Busca faixas no YouTube e/ou SoundCloud conforme o filtro selecionado.
  /// Falha em uma fonte não interrompe a outra.
  Future<OnlineSearchResult> search({
    required String query,
    required OnlineSearchFilter filter,
    int page = 0,
    int limitPerSource = 12,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const OnlineSearchResult();

    final decision = await checkNetworkAllowed();
    if (decision != OnlineNetworkDecision.allowed) {
      final msg = switch (decision) {
        OnlineNetworkDecision.noInternet => AppStrings.exploreNoInternet,
        OnlineNetworkDecision.wifiRequired => AppStrings.exploreWifiOnlyBlocked,
        _ => '',
      };
      return OnlineSearchResult(errors: [if (msg.isNotEmpty) msg]);
    }

    final ytEnabled = _settingsRepo.loadPlayback().youtubeExperimentalEnabled;
    if (filter == OnlineSearchFilter.youtube && !ytEnabled) {
      return const OnlineSearchResult(
        errors: [AppStrings.exploreYoutubeBlockedNotice],
      );
    }

    final providers = switch (filter) {
      OnlineSearchFilter.all => [
          if (ytEnabled) OnlineProvider.youtube,
          OnlineProvider.soundcloud,
        ],
      OnlineSearchFilter.youtube => [OnlineProvider.youtube],
      OnlineSearchFilter.soundcloud => [OnlineProvider.soundcloud],
    };

    final errors = <String>[];
    final perSource = <List<OnlineTrack>>[];

    // Executa em paralelo respeitando o limite de 2 requisições simultâneas.
    final futures = providers.map((prov) async {
      try {
        final items = await _guard.run(
          prov,
          () => _sourceFor(prov).search(
            trimmed,
            limit: limitPerSource,
            page: page,
          ),
          unavailableMessage: _unavailableMessageFor(prov),
        );
        return (items: items, error: null as String?);
      } on OnlineSourceException catch (e, st) {
        ProblemLogService.instance.record(
          source: 'online_${prov.sourceKey}',
          error: e,
          stackTrace: st,
          context: 'Busca online',
        );
        return (items: const <OnlineTrack>[], error: e.userMessage);
      } catch (e, st) {
        ProblemLogService.instance.record(
          source: 'online_${prov.sourceKey}',
          error: e,
          stackTrace: st,
          context: 'Busca online',
        );
        return (
          items: const <OnlineTrack>[],
          error: _unavailableMessageFor(prov),
        );
      }
    });

    final results = await Future.wait(futures);
    for (final r in results) {
      if (r.error != null) errors.add(r.error!);
      perSource.add(r.items);
    }

    // Intercala resultados de YouTube e SoundCloud quando no filtro "Tudo".
    final merged = <OnlineTrack>[];
    final seen = <String>{};
    final maxLen = perSource.fold<int>(0, (m, l) => l.length > m ? l.length : m);
    for (var i = 0; i < maxLen; i++) {
      for (final list in perSource) {
        if (i < list.length) {
          final t = list[i];
          if (seen.add(t.onlineKey)) {
            merged.add(t);
          }
        }
      }
    }

    return OnlineSearchResult(
      tracks: merged,
      errors: errors,
      hasMore: perSource.any((l) => l.length >= limitPerSource ~/ 2),
    );
  }

  /// Filtra as faixas de uma lista de seções de recomendação por fonte (função pura).
  static List<ExploreSection> filterSectionsBySource(
    List<ExploreSection> sections,
    OnlineSearchFilter filter,
  ) {
    if (filter == OnlineSearchFilter.all) return sections;
    final target = filter == OnlineSearchFilter.youtube
        ? OnlineProvider.youtube
        : OnlineProvider.soundcloud;
    return [
      for (final s in sections)
        ExploreSection(
          title: s.title,
          seedArtist: s.seedArtist,
          tracks: [
            for (final t in s.tracks)
              if (t.provider == target) t,
          ],
        ),
    ];
  }

  /// Mensagem curta quando uma seção não tem itens da fonte filtrada.
  static String emptySectionMessageFor(OnlineSearchFilter filter) =>
      switch (filter) {
        OnlineSearchFilter.youtube => AppStrings.exploreEmptySectionYoutube,
        OnlineSearchFilter.soundcloud =>
          AppStrings.exploreEmptySectionSoundCloud,
        OnlineSearchFilter.all => AppStrings.exploreEmptySectionAll,
      };

  /// Carrega até 3 seções de recomendações ("PORQUE VOCÊ OUVE `<ARTISTA>`")
  /// usando cache de 12 horas no SQLite, separado por fonte.
  Future<({List<ExploreSection> sections, String? error, bool hasHistory})>
      loadRecommendations({
    OnlineSearchFilter filter = OnlineSearchFilter.all,
    bool forceRefresh = false,
  }) async {
    final ytEnabled = _settingsRepo.loadPlayback().youtubeExperimentalEnabled;
    if (filter == OnlineSearchFilter.youtube && !ytEnabled) {
      return (
        sections: const <ExploreSection>[],
        error: AppStrings.exploreYoutubeBlockedNotice,
        hasHistory: true,
      );
    }

    final seedArtists = await _trackRepo.getTopArtistsForRecommendations(limit: 3);
    if (seedArtists.isEmpty) {
      return (sections: const <ExploreSection>[], error: null, hasHistory: false);
    }

    final sourceTag = switch (filter) {
      OnlineSearchFilter.youtube => 'yt',
      OnlineSearchFilter.soundcloud => 'sc',
      OnlineSearchFilter.all => ytEnabled ? 'all_ytsc' : 'all_sc',
    };
    final cacheKey =
        '$_recCacheKeyPrefix${sourceTag}_${seedArtists.map((a) => a.toLowerCase()).join('|')}';

    // 1. Tenta cache de 12h da fonte selecionada antes de qualquer chamada de rede.
    if (!forceRefresh) {
      final cached = await _readCachedSections(cacheKey);
      if (cached != null) {
        return (
          sections: filterSectionsBySource(cached, filter),
          error: null,
          hasHistory: true,
        );
      }
    }

    final decision = await checkNetworkAllowed();
    if (decision != OnlineNetworkDecision.allowed) {
      // Se tiver cache expirado, ainda serve como fallback offline.
      final stale = await _readCachedSections(cacheKey, ignoreTtl: true);
      if (stale != null && stale.isNotEmpty) {
        return (
          sections: filterSectionsBySource(stale, filter),
          error: null,
          hasHistory: true,
        );
      }
      final msg = decision == OnlineNetworkDecision.wifiRequired
          ? AppStrings.exploreWifiOnlyBlocked
          : AppStrings.exploreNoInternet;
      return (sections: const <ExploreSection>[], error: msg, hasHistory: true);
    }

    final lastfmKey = await _settingsRepo.loadSecureApiKey();
    final providers = switch (filter) {
      OnlineSearchFilter.youtube => [OnlineProvider.youtube],
      OnlineSearchFilter.soundcloud => [OnlineProvider.soundcloud],
      OnlineSearchFilter.all => [
          if (ytEnabled) OnlineProvider.youtube,
          OnlineProvider.soundcloud,
        ],
    };

    final sections = <ExploreSection>[];
    String? lastError;

    for (final artist in seedArtists) {
      try {
        final section = await _buildSectionForArtist(
          artist: artist,
          lastfmApiKey: lastfmKey,
          providers: providers,
        );
        sections.add(section);
      } on OnlineSourceException catch (e, st) {
        ProblemLogService.instance.record(
          source: 'online_recs',
          error: e,
          stackTrace: st,
          context: 'Recomendações',
        );
        lastError = e.userMessage;
      } catch (e, st) {
        ProblemLogService.instance.record(
          source: 'online_recs',
          error: e,
          stackTrace: st,
          context: 'Recomendações',
        );
        lastError = _unavailableMessageFor(providers.first);
      }
    }

    if (sections.any((s) => s.tracks.isNotEmpty)) {
      await _writeCachedSections(cacheKey, sections);
    }

    return (
      sections: filterSectionsBySource(sections, filter),
      error: sections.isEmpty ? lastError : null,
      hasHistory: true,
    );
  }

  Future<ExploreSection> _buildSectionForArtist({
    required String artist,
    required String lastfmApiKey,
    required List<OnlineProvider> providers,
  }) async {
    final similarArtists = lastfmApiKey.trim().isNotEmpty
        ? await _fetchSimilarArtistsLastfm(artist, lastfmApiKey.trim())
        : const <String>[];

    final perSource = <List<OnlineTrack>>[];
    for (final prov in providers) {
      final src = _sourceFor(prov);
      final unavail = _unavailableMessageFor(prov);
      final list = <OnlineTrack>[];
      final seen = <String>{};

      if (similarArtists.isNotEmpty) {
        for (final sim in similarArtists.take(3)) {
          if (list.length >= 6) break;
          try {
            final found = await _guard.run(
              prov,
              () => src.search('$sim music', limit: 3, page: 0),
              unavailableMessage: unavail,
            );
            var addedForArtist = 0;
            for (final t in found) {
              if (seen.add(t.onlineKey)) {
                list.add(t);
                addedForArtist++;
                if (addedForArtist >= 2 || list.length >= 6) break;
              }
            }
          } catch (_) {}
        }
      }

      if (list.isEmpty) {
        try {
          final direct = await _guard.run(
            prov,
            () => src.search(artist, limit: 8, page: 0),
            unavailableMessage: unavail,
          );
          for (final t in direct) {
            if (seen.add(t.onlineKey)) list.add(t);
          }
        } catch (_) {}
      }
      perSource.add(list);
    }

    // Intercala resultados quando mais de uma fonte está ativa ("Tudo").
    final merged = <OnlineTrack>[];
    final seenAll = <String>{};
    final maxLen = perSource.fold<int>(0, (m, l) => l.length > m ? l.length : m);
    for (var i = 0; i < maxLen && merged.length < 8; i++) {
      for (final list in perSource) {
        if (i < list.length) {
          final t = list[i];
          if (seenAll.add(t.onlineKey)) {
            merged.add(t);
            if (merged.length >= 8) break;
          }
        }
      }
    }

    final title = similarArtists.isNotEmpty
        ? '${AppStrings.exploreBecauseYouListen}$artist'
        : '${AppStrings.exploreMoreFrom}$artist';
    return ExploreSection(
      title: title,
      seedArtist: artist,
      tracks: merged,
    );
  }

  Future<List<String>> _fetchSimilarArtistsLastfm(
    String artist,
    String apiKey,
  ) async {
    try {
      final uri = Uri.https('ws.audioscrobbler.com', '/2.0/', {
        'method': 'artist.getsimilar',
        'artist': artist,
        'api_key': apiKey,
        'limit': '6',
        'format': 'json',
      });
      final res = await _http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return const [];
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final list =
          (json['similarartists'] as Map<String, dynamic>?)?['artist'] as List?;
      if (list == null) return const [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic> &&
              (item['name'] as String?)?.trim().isNotEmpty == true)
            (item['name'] as String).trim(),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// Resolve a URL de áudio (sob demanda) e baixa a miniatura em cache local
  /// para exibir no cartão de mídia.
  Future<({ResolvedAudioStream stream, String? localCoverPath})>
      resolveForPlayback(Track track) async {
    final provider = OnlineProvider.fromSourceKey(track.source);
    final onlineId = track.onlineId;
    if (provider == null || onlineId == null || onlineId.isEmpty) {
      throw const OnlineSourceException(
        provider: OnlineProvider.youtube,
        userMessage: AppStrings.exploreTrackUnavailable,
        isUnavailableItem: true,
      );
    }

    if (provider == OnlineProvider.youtube &&
        !_settingsRepo.loadPlayback().youtubeExperimentalEnabled) {
      throw const OnlineSourceException(
        provider: OnlineProvider.youtube,
        userMessage: AppStrings.exploreYoutubeBlockedNotice,
      );
    }

    final decision = await checkNetworkAllowed();
    if (decision == OnlineNetworkDecision.noInternet) {
      throw OnlineSourceException(
        provider: provider,
        userMessage: AppStrings.exploreNoInternetTrack,
      );
    }
    if (decision == OnlineNetworkDecision.wifiRequired) {
      throw OnlineSourceException(
        provider: provider,
        userMessage: AppStrings.exploreWifiOnlyBlocked,
      );
    }
    if (decision == OnlineNetworkDecision.disabled) {
      throw OnlineSourceException(
        provider: provider,
        userMessage: AppStrings.exploreTrackUnavailable,
      );
    }

    final stream = await _guard.run(
      provider,
      () => _sourceFor(provider).resolveAudioStream(onlineId),
      unavailableMessage: _unavailableMessageFor(provider),
    );

    final coverPath = track.coverPath != null && await File(track.coverPath!).exists()
        ? track.coverPath
        : await cacheThumbnail(track.thumbnailUrl, '${provider.sourceKey}_$onlineId');

    return (stream: stream, localCoverPath: coverPath);
  }

  /// Resolve o melhor stream de áudio para download (formato original).
  Future<DownloadStreamInfo> resolveDownloadStream({
    required OnlineProvider provider,
    required String onlineId,
  }) async {
    if (provider == OnlineProvider.youtube &&
        !_settingsRepo.loadPlayback().youtubeExperimentalEnabled) {
      throw const OnlineSourceException(
        provider: OnlineProvider.youtube,
        userMessage: AppStrings.exploreYoutubeBlockedNotice,
      );
    }
    return _guard.run(
      provider,
      () => _sourceFor(provider).resolveDownloadStream(onlineId),
      unavailableMessage: _unavailableMessageFor(provider),
    );
  }

  /// Resolve metadados de uma faixa a partir de um link colado do YouTube ou SoundCloud.
  Future<OnlineTrack?> resolveTrackFromLink({
    required OnlineProvider provider,
    required String target,
  }) async {
    if (provider == OnlineProvider.youtube &&
        !_settingsRepo.loadPlayback().youtubeExperimentalEnabled) {
      throw const OnlineSourceException(
        provider: OnlineProvider.youtube,
        userMessage: AppStrings.exploreYoutubeBlockedNotice,
      );
    }
    return _guard.run(
      provider,
      () => _sourceFor(provider).resolveTrackFromUrl(target),
      unavailableMessage: _unavailableMessageFor(provider),
    );
  }

  /// Baixa bytes de uma URL de miniatura (para gravar capa na tag / cache).
  Future<Uint8List?> fetchThumbnailBytes(String? url) async {
    if (url == null || url.trim().isEmpty) return null;
    try {
      final res = await _http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200 && res.bodyBytes.length > 256) {
        return res.bodyBytes;
      }
    } catch (_) {}
    return null;
  }

  /// Baixa e guarda a miniatura em `TemporaryDirectory/online_thumbs/` para
  /// servir de `artUri` no cartão de mídia sem inflar o armazenamento permanente.
  Future<String?> cacheThumbnail(String? url, String key) async {
    if (url == null || url.trim().isEmpty) return null;
    try {
      final temp = await getTemporaryDirectory();
      final dir = Directory(p.join(temp.path, 'online_thumbs'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final safeName = key.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final file = File(p.join(dir.path, '$safeName.jpg'));
      if (await file.exists() && await file.length() > 256) {
        return file.path;
      }
      final res = await _http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 8));
      if (res.statusCode == 200 && res.bodyBytes.length > 256) {
        await file.writeAsBytes(res.bodyBytes, flush: false);
        return file.path;
      }
    } catch (_) {}
    return null;
  }

  Future<List<ExploreSection>?> _readCachedSections(
    String cacheKey, {
    bool ignoreTtl = false,
  }) async {
    try {
      final row = await (_db.select(_db.exploreCache)
            ..where((c) => c.cacheKey.equals(cacheKey)))
          .getSingleOrNull();
      if (row == null) return null;
      if (!ignoreTtl &&
          DateTime.now().difference(row.fetchedAt) > _cacheTtl) {
        return null;
      }
      final decoded = jsonDecode(row.payloadJson) as List<dynamic>;
      final sections = [
        for (final item in decoded)
          if (item is Map<String, dynamic>) ?ExploreSection.fromJson(item),
      ];
      return sections.isEmpty ? null : sections;
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeCachedSections(
    String cacheKey,
    List<ExploreSection> sections,
  ) async {
    try {
      final encoded = jsonEncode(sections.map((s) => s.toJson()).toList());
      await _db.into(_db.exploreCache).insertOnConflictUpdate(
            ExploreCacheCompanion(
              cacheKey: Value(cacheKey),
              payloadJson: Value(encoded),
              fetchedAt: Value(DateTime.now()),
            ),
          );
    } catch (_) {}
  }

  void dispose() {
    _youtube.dispose();
    _soundcloud.dispose();
    _http.close();
  }
}
