import 'package:soundcloud_explode_dart/soundcloud_explode_dart.dart';

import '../../core/l10n/app_strings.dart';
import 'online_source.dart';
import 'online_title_cleaner.dart';

/// Implementação isolada da fonte SoundCloud usando `soundcloud_explode_dart`
/// (versão fixada no pubspec.yaml).
class SoundCloudSource implements OnlineSource {
  SoundCloudSource() : _sc = SoundcloudClient();

  final SoundcloudClient _sc;

  @override
  OnlineProvider get provider => OnlineProvider.soundcloud;

  @override
  Future<List<OnlineTrack>> search(
    String query, {
    int limit = 15,
    int page = 0,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    try {
      final stream = _sc.search.getTracks(
        trimmed,
        offset: page * limit,
        limit: limit,
      );
      final batch = await stream.first;
      final out = <OnlineTrack>[];

      for (final t in batch) {
        final durMs = t.duration.round();
        // Faixas pagas/Go+ normalmente aparecem com duração de prévia <= 30 s.
        if (durMs <= 0) continue;
        final cleaned = OnlineTitleCleaner.clean(
          rawTitle: t.title,
          rawAuthor: t.user.username,
        );
        final rawArt = t.artworkUrl?.toString();
        final thumb = rawArt?.replaceAll('-large.', '-t500x500.');
        out.add(
          OnlineTrack(
            provider: OnlineProvider.soundcloud,
            onlineId: '${t.id}',
            title: cleaned.title,
            artist: cleaned.artist,
            durationMs: durMs,
            thumbnailUrl: thumb,
            pageUrl: t.permalinkUrl.toString(),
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
    final trackId = int.tryParse(onlineId);
    if (trackId == null) {
      throw const OnlineSourceException(
        provider: OnlineProvider.soundcloud,
        userMessage: AppStrings.exploreTrackUnavailable,
        isUnavailableItem: true,
      );
    }

    try {
      final streams = await _sc.tracks.getStreams(trackId);
      // Nunca contorna faixas pagas/Go+: descarta prévias (`isSnipped`).
      final playable = streams.where((s) => !s.isSnipped).toList();
      if (playable.isEmpty) {
        throw const OnlineSourceException(
          provider: OnlineProvider.soundcloud,
          userMessage: AppStrings.exploreSoundCloudPreviewOnly,
          isUnavailableItem: true,
        );
      }

      // Prefere progressive sobre HLS e alta qualidade quando disponível.
      playable.sort((a, b) {
        final aProg = a.protocol.toLowerCase().contains('progressive') ? 0 : 1;
        final bProg = b.protocol.toLowerCase().contains('progressive') ? 0 : 1;
        if (aProg != bProg) return aProg.compareTo(bProg);
        final aHq = a.quality == Quality.highQuality ? 0 : 1;
        final bHq = b.quality == Quality.highQuality ? 0 : 1;
        return aHq.compareTo(bHq);
      });

      final best = playable.first;
      final codec = best.container.toLowerCase().contains('mpeg')
          ? 'MP3'
          : (best.container.toLowerCase().contains('ogg') ? 'OPUS' : 'AAC');
      return ResolvedAudioStream(
        url: Uri.parse(best.url),
        codec: codec,
      );
    } on OnlineSourceException {
      rethrow;
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<DownloadStreamInfo> resolveDownloadStream(String onlineId) async {
    final trackId = int.tryParse(onlineId);
    if (trackId == null) {
      throw const OnlineSourceException(
        provider: OnlineProvider.soundcloud,
        userMessage: AppStrings.exploreTrackUnavailable,
        isUnavailableItem: true,
      );
    }

    try {
      final streams = await _sc.tracks.getStreams(trackId);
      final playable = streams.where((s) => !s.isSnipped).toList();
      if (playable.isEmpty) {
        throw const OnlineSourceException(
          provider: OnlineProvider.soundcloud,
          userMessage: AppStrings.exploreSoundCloudPreviewOnly,
          isUnavailableItem: true,
        );
      }

      // Prefere progressive (arquivo único contínuo). Quando a faixa só tem HLS
      // (padrão na maioria das faixas atuais do SoundCloud), usa HLS MP3/AAC
      // e o DownloadService junta os segmentos de forma segura e verificada.
      final progressive = playable
          .where((s) => s.protocol.toLowerCase().contains('progressive'))
          .toList();
      if (progressive.isNotEmpty) {
        progressive.sort((a, b) {
          final aHq = a.quality == Quality.highQuality ? 0 : 1;
          final bHq = b.quality == Quality.highQuality ? 0 : 1;
          return aHq.compareTo(bHq);
        });
        final best = progressive.first;
        final isMp3 = best.container.toLowerCase().contains('mpeg') ||
            best.container.toLowerCase().contains('mp3');
        return DownloadStreamInfo(
          url: Uri.parse(best.url),
          extension: isMp3 ? 'mp3' : 'm4a',
          mimeType: isMp3 ? 'audio/mpeg' : 'audio/mp4',
          codec: isMp3 ? 'MP3' : 'AAC',
          isHls: false,
        );
      }

      // Fallback HLS: prefere MPEG/MP3 (concatenação byte-a-byte 100% limpa),
      // depois AAC. Ignora OGG/Opus em HLS fragmentado.
      final hlsCandidates = playable.where((s) {
        final c = s.container.toLowerCase();
        return c.contains('mpeg') || c.contains('mp3') || c.contains('aac');
      }).toList();
      if (hlsCandidates.isEmpty) {
        throw const OnlineSourceException(
          provider: OnlineProvider.soundcloud,
          userMessage: AppStrings.downloaderNotAvailableForTrack,
          isUnavailableItem: true,
        );
      }

      hlsCandidates.sort((a, b) {
        final aMp3 = a.container.toLowerCase().contains('mpeg') ||
                a.container.toLowerCase().contains('mp3')
            ? 0
            : 1;
        final bMp3 = b.container.toLowerCase().contains('mpeg') ||
                b.container.toLowerCase().contains('mp3')
            ? 0
            : 1;
        if (aMp3 != bMp3) return aMp3.compareTo(bMp3);
        final aHq = a.quality == Quality.highQuality ? 0 : 1;
        final bHq = b.quality == Quality.highQuality ? 0 : 1;
        return aHq.compareTo(bHq);
      });

      final bestHls = hlsCandidates.first;
      final isMp3 = bestHls.container.toLowerCase().contains('mpeg') ||
          bestHls.container.toLowerCase().contains('mp3');
      return DownloadStreamInfo(
        url: Uri.parse(bestHls.url),
        extension: isMp3 ? 'mp3' : 'aac',
        mimeType: isMp3 ? 'audio/mpeg' : 'audio/aac',
        codec: isMp3 ? 'MP3' : 'AAC',
        isHls: true,
      );
    } on OnlineSourceException {
      rethrow;
    } catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<OnlineTrack?> resolveTrackFromUrl(String rawUrlOrId) async {
    try {
      final t = await _sc.tracks.getByUrl(rawUrlOrId);
      final cleaned = OnlineTitleCleaner.clean(
        rawTitle: t.title,
        rawAuthor: t.user.username,
      );
      final rawArt = t.artworkUrl?.toString();
      final thumb = rawArt?.replaceAll('-large.', '-t500x500.');
      return OnlineTrack(
        provider: OnlineProvider.soundcloud,
        onlineId: '${t.id}',
        title: cleaned.title,
        artist: cleaned.artist,
        durationMs: t.duration.round(),
        thumbnailUrl: thumb,
        pageUrl: t.permalinkUrl.toString(),
      );
    } catch (e) {
      throw _mapError(e);
    }
  }

  OnlineSourceException _mapError(Object e) {
    final msg = e.toString().toLowerCase();
    final rateLimited = msg.contains('429') ||
        msg.contains('403') ||
        msg.contains('401') ||
        msg.contains('unauthorized');
    return OnlineSourceException(
      provider: OnlineProvider.soundcloud,
      userMessage: AppStrings.exploreSoundCloudUnavailable,
      isRateLimited: rateLimited,
    );
  }

  @override
  void dispose() {}
}
