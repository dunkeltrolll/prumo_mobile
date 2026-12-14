import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../core/l10n/app_strings.dart';
import 'online_source.dart';
import 'online_title_cleaner.dart';

/// Implementação isolada da fonte YouTube / YouTube Music usando
/// `youtube_explode_dart` (versão fixada no pubspec.yaml).
class YoutubeSource implements OnlineSource {
  YoutubeSource() : _yt = YoutubeExplode();

  final YoutubeExplode _yt;

  // Guarda o último cursor de paginação por consulta para carregamento ao rolar.
  String? _lastQuery;
  VideoSearchList? _lastSearchList;

  @override
  OnlineProvider get provider => OnlineProvider.youtube;

  @override
  Future<List<OnlineTrack>> search(
    String query, {
    int limit = 15,
    int page = 0,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    try {
      VideoSearchList? list;
      if (page == 0 || _lastQuery != trimmed || _lastSearchList == null) {
        list = await _yt.search.search(trimmed);
        _lastQuery = trimmed;
        _lastSearchList = list;
      } else {
        list = await _lastSearchList!.nextPage();
        if (list != null) {
          _lastSearchList = list;
        }
      }
      if (list == null || list.isEmpty) return const [];

      final out = <OnlineTrack>[];
      for (final v in list) {
        if (v.isLive) continue;
        final cleaned = OnlineTitleCleaner.clean(
          rawTitle: v.title,
          rawAuthor: v.author,
        );
        out.add(
          OnlineTrack(
            provider: OnlineProvider.youtube,
            onlineId: v.id.value,
            title: cleaned.title,
            artist: cleaned.artist,
            durationMs: v.duration?.inMilliseconds ?? 0,
            thumbnailUrl: v.thumbnails.highResUrl.isNotEmpty
                ? v.thumbnails.highResUrl
                : v.thumbnails.mediumResUrl,
            pageUrl: v.url,
          ),
        );
        if (out.length >= limit) break;
      }
      return out;
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<ResolvedAudioStream> resolveAudioStream(String onlineId) async {
    final id = VideoId(onlineId);
    Object? lastError;

    // Tenta cliente Android primeiro (testado e estável na v3.1.0), depois padrão.
    final attempts = <List<YoutubeApiClient>?>[
      [YoutubeApiClient.android],
      null,
    ];

    for (final clients in attempts) {
      try {
        final manifest = clients == null
            ? await _yt.videos.streamsClient.getManifest(id)
            : await _yt.videos.streamsClient.getManifest(id, ytClients: clients);
        final audioOnly = manifest.audioOnly;
        if (audioOnly.isEmpty) {
          continue;
        }
        final best = audioOnly.withHighestBitrate();
        final mime = best.codec.mimeType.toLowerCase();
        final codec = mime.contains('mp4') || mime.contains('m4a')
            ? 'AAC'
            : (mime.contains('webm') || mime.contains('opus') ? 'OPUS' : 'AUDIO');
        return ResolvedAudioStream(url: best.url, codec: codec);
      } catch (e) {
        lastError = e;
        if (_isPermanentUnavailable(e)) {
          throw const OnlineSourceException(
            provider: OnlineProvider.youtube,
            userMessage: AppStrings.exploreTrackUnavailable,
            isUnavailableItem: true,
          );
        }
      }
    }

    throw _mapError(lastError);
  }

  @override
  Future<DownloadStreamInfo> resolveDownloadStream(String onlineId) async {
    final id = VideoId(onlineId);
    Object? lastError;

    final attempts = <List<YoutubeApiClient>?>[
      [YoutubeApiClient.android],
      null,
    ];

    for (final clients in attempts) {
      try {
        final manifest = clients == null
            ? await _yt.videos.streamsClient.getManifest(id)
            : await _yt.videos.streamsClient.getManifest(id, ytClients: clients);
        final audioOnly = manifest.audioOnly;
        if (audioOnly.isEmpty) continue;

        // Prefere M4A (audio/mp4) para máxima compatibilidade com players
        // Android e gravação de tags; cai para o melhor áudio disponível.
        final mp4Streams = audioOnly
            .where((s) => s.codec.mimeType.toLowerCase().contains('mp4'))
            .toList();
        final best = mp4Streams.isNotEmpty
            ? (mp4Streams..sort((a, b) => b.bitrate.compareTo(a.bitrate))).first
            : audioOnly.withHighestBitrate();

        final mime = best.codec.mimeType.toLowerCase();
        final isMp4 = mime.contains('mp4') || mime.contains('m4a');
        return DownloadStreamInfo(
          url: best.url,
          extension: isMp4 ? 'm4a' : 'webm',
          mimeType: isMp4 ? 'audio/mp4' : 'audio/webm',
          codec: isMp4 ? 'AAC' : 'OPUS',
          totalBytes: best.size.totalBytes > 0 ? best.size.totalBytes : null,
        );
      } catch (e) {
        lastError = e;
        if (_isPermanentUnavailable(e)) {
          throw const OnlineSourceException(
            provider: OnlineProvider.youtube,
            userMessage: AppStrings.exploreTrackUnavailable,
            isUnavailableItem: true,
          );
        }
      }
    }

    throw _mapError(lastError);
  }

  @override
  Future<OnlineTrack?> resolveTrackFromUrl(String rawUrlOrId) async {
    try {
      final v = await _yt.videos.get(rawUrlOrId);
      if (v.isLive) return null;
      final cleaned = OnlineTitleCleaner.clean(
        rawTitle: v.title,
        rawAuthor: v.author,
      );
      return OnlineTrack(
        provider: OnlineProvider.youtube,
        onlineId: v.id.value,
        title: cleaned.title,
        artist: cleaned.artist,
        durationMs: v.duration?.inMilliseconds ?? 0,
        thumbnailUrl: v.thumbnails.highResUrl.isNotEmpty
            ? v.thumbnails.highResUrl
            : v.thumbnails.mediumResUrl,
        pageUrl: v.url,
      );
    } catch (e) {
      throw _mapError(e);
    }
  }

  bool _isPermanentUnavailable(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('age') ||
        msg.contains('private') ||
        msg.contains('members') ||
        msg.contains('premium') ||
        msg.contains('unavailable');
  }

  OnlineSourceException _mapError(Object? e) {
    final msg = e?.toString().toLowerCase() ?? '';
    final rateLimited = msg.contains('429') ||
        msg.contains('403') ||
        msg.contains('too many') ||
        msg.contains('bot');
    return OnlineSourceException(
      provider: OnlineProvider.youtube,
      userMessage: AppStrings.exploreYoutubeUnavailable,
      isRateLimited: rateLimited,
    );
  }

  @override
  void dispose() {
    _yt.close();
  }
}
