import 'dart:async';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/logging/problem_log_service.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';
import '../platform/download_channel.dart';
import '../platform/system_channel.dart';
import '../repositories/settings_repository.dart';
import '../repositories/track_repository.dart';
import '../scanner/cover_color_extractor.dart';
import 'download_utils.dart';
import 'online_media_service.dart';
import 'online_source.dart';

/// Estados possíveis de um item na fila persistente de downloads.
abstract final class DownloadStatus {
  static const queued = 'queued';
  static const downloading = 'downloading';
  static const completed = 'completed';
  static const waitingWifi = 'waiting_wifi';
  static const cancelled = 'cancelled';
  static const failed = 'failed';
}

/// Item imutável exibido na fila de Configurações > Downloader.
class DownloadQueueItem {
  const DownloadQueueItem({
    required this.id,
    required this.source,
    required this.onlineId,
    this.pageUrl,
    required this.title,
    required this.artist,
    this.thumbnailUrl,
    required this.durationMs,
    required this.status,
    required this.progress,
    this.errorMessage,
    this.localPath,
  });

  final int id;
  final String source;
  final String onlineId;
  final String? pageUrl;
  final String title;
  final String artist;
  final String? thumbnailUrl;
  final int durationMs;
  final String status;
  final double progress;
  final String? errorMessage;
  final String? localPath;

  bool get isActive =>
      status == DownloadStatus.queued || status == DownloadStatus.downloading;
  bool get canRetry =>
      status == DownloadStatus.failed ||
      status == DownloadStatus.cancelled ||
      status == DownloadStatus.waitingWifi;
  bool get canCancel =>
      status == DownloadStatus.queued ||
      status == DownloadStatus.downloading ||
      status == DownloadStatus.waitingWifi;
}

/// Gerencia a fila persistente de downloads (1 por vez), serviço em primeiro
/// plano `dataSync`, verificação de espaço/Wi-Fi, gravação segura de tags com
/// releitura de validação, gravação via `MediaStore` em `Música/Prumo Downloads`
/// e promoção da faixa para local na Biblioteca sem duplicatas.
class DownloadService {
  DownloadService({
    required this._db,
    required this._trackRepo,
    required this._settingsRepo,
    required this._onlineMedia,
    this.onTrackPromoted,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final AppDatabase _db;
  final TrackRepository _trackRepo;
  final SettingsRepository _settingsRepo;
  final OnlineMediaService _onlineMedia;
  final void Function(domain.Track promoted)? onTrackPromoted;
  final http.Client _http;

  StreamSubscription<void>? _timeoutSub;
  bool _processing = false;
  bool _appInForeground = true;
  int? _activeItemId;
  int? _cancelledItemId;
  bool _timedOut = false;

  /// Margem mínima de segurança de espaço livre (50 MB).
  static const _minFreeMarginBytes = 50 * 1024 * 1024;

  Future<void> init() async {
    DownloadChannel.init();
    _timeoutSub = DownloadChannel.serviceTimeouts.listen((_) {
      _timedOut = true;
      _cancelledItemId = _activeItemId;
    });

    // Recupera itens interrompidos caso o app tenha sido fechado/deslizado
    // dos recentes: limpa arquivos `.part` e devolve para `queued`.
    await _cleanupOrphanTempFiles();
    await (_db.update(_db.downloadQueue)
          ..where((d) => d.status.equals(DownloadStatus.downloading)))
        .write(
      const DownloadQueueCompanion(
        status: Value(DownloadStatus.queued),
        progress: Value(0.0),
      ),
    );
  }

  /// Chamado pelo `AppShell` quando o app alterna entre primeiro/segundo plano.
  void setAppInForeground(bool inForeground) {
    _appInForeground = inForeground;
    if (inForeground) {
      unawaited(resumePendingIfAllowed());
    }
  }

  /// Stream reativo da fila de downloads (mais recentes primeiro).
  Stream<List<DownloadQueueItem>> watchQueue() {
    final q = _db.select(_db.downloadQueue)
      ..orderBy([(d) => OrderingTerm.desc(d.id)]);
    return q.watch().map((rows) => rows.map(_toItem).toList());
  }

  /// Adiciona uma faixa online à fila de downloads (evitando duplicata ativa).
  Future<void> enqueueTrack(domain.Track track) async {
    if (track.onlineId == null || track.onlineId!.isEmpty) return;
    final existing = await (_db.select(_db.downloadQueue)
          ..where((d) =>
              d.source.equals(track.source) &
              d.onlineId.equals(track.onlineId!) &
              d.status.isIn([
                DownloadStatus.queued,
                DownloadStatus.downloading,
                DownloadStatus.waitingWifi,
              ])))
        .getSingleOrNull();
    if (existing != null) {
      if (existing.status == DownloadStatus.waitingWifi) {
        await retryItem(existing.id);
      }
      return;
    }

    await _db.into(_db.downloadQueue).insert(
          DownloadQueueCompanion(
            source: Value(track.source),
            onlineId: Value(track.onlineId!),
            pageUrl: Value(track.pageUrl),
            title: Value(track.title),
            artist: Value(track.artist),
            thumbnailUrl: Value(track.thumbnailUrl),
            durationMs: Value(track.durationMs),
            status: const Value(DownloadStatus.queued),
            progress: const Value(0.0),
          ),
        );
    unawaited(_processQueue());
  }

  /// Resolve um link colado do YouTube ou SoundCloud e adiciona à fila.
  /// Retorna uma mensagem de erro amigável ou `null` se adicionou com sucesso.
  Future<String?> enqueueFromLink(String rawUrl) async {
    final parsed = DownloadUtils.parseOnlineLink(rawUrl);
    if (parsed == null) {
      return AppStrings.downloaderInvalidLink;
    }
    final net = await SystemChannel.getNetworkState();
    if (!net.hasInternet) {
      return AppStrings.exploreNoInternet;
    }
    try {
      final resolved = await _onlineMedia.resolveTrackFromLink(
        provider: parsed.provider,
        target: parsed.target,
      );
      if (resolved == null) {
        return AppStrings.downloaderNotAvailableForTrack;
      }
      await enqueueTrack(resolved.toTrack());
      return null;
    } on OnlineSourceException catch (e, st) {
      ProblemLogService.instance.record(
        source: 'download_link',
        error: e,
        stackTrace: st,
        context: 'Resolver link',
      );
      return e.userMessage;
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'download_link',
        error: e,
        stackTrace: st,
        context: 'Resolver link',
      );
      return parsed.provider == OnlineProvider.soundcloud
          ? AppStrings.exploreSoundCloudUnavailable
          : AppStrings.exploreYoutubeUnavailable;
    }
  }

  Future<void> cancelItem(int id) async {
    if (_activeItemId == id) {
      _cancelledItemId = id;
    }
    await (_db.update(_db.downloadQueue)..where((d) => d.id.equals(id))).write(
      const DownloadQueueCompanion(
        status: Value(DownloadStatus.cancelled),
        progress: Value(0.0),
        errorMessage: Value(null),
      ),
    );
  }

  Future<void> retryItem(int id) async {
    await (_db.update(_db.downloadQueue)..where((d) => d.id.equals(id))).write(
      const DownloadQueueCompanion(
        status: Value(DownloadStatus.queued),
        progress: Value(0.0),
        errorMessage: Value(null),
      ),
    );
    unawaited(_processQueue());
  }

  Future<void> clearCompleted() async {
    await (_db.delete(_db.downloadQueue)
          ..where((d) => d.status.isIn([
                DownloadStatus.completed,
                DownloadStatus.cancelled,
              ])))
        .go();
  }

  /// Retoma itens pendentes ou aguardando Wi-Fi quando o usuário abre o app.
  Future<void> resumePendingIfAllowed() async {
    if (_processing || !_appInForeground) return;
    final wifiOnly = _settingsRepo.loadPlayback().downloadWifiOnly;
    final net = await SystemChannel.getNetworkState();
    if (!net.hasInternet) return;
    if (wifiOnly && !net.isWifi) return;

    // Libera itens que estavam aguardando Wi-Fi agora que há Wi-Fi.
    await (_db.update(_db.downloadQueue)
          ..where((d) => d.status.equals(DownloadStatus.waitingWifi)))
        .write(
      const DownloadQueueCompanion(
        status: Value(DownloadStatus.queued),
        errorMessage: Value(null),
      ),
    );
    unawaited(_processQueue());
  }

  Future<void> _processQueue() async {
    if (_processing) return;
    // Nunca inicia serviço em primeiro plano quando o app já está em segundo plano.
    if (!_appInForeground) return;

    _processing = true;
    _timedOut = false;
    var foregroundStarted = false;

    try {
      while (true) {
        final next = await (_db.select(_db.downloadQueue)
              ..where((d) => d.status.equals(DownloadStatus.queued))
              ..orderBy([(d) => OrderingTerm.asc(d.id)])
              ..limit(1))
            .getSingleOrNull();
        if (next == null) break;

        // Verifica rede e regra "Baixar só no Wi-Fi".
        final wifiOnly = _settingsRepo.loadPlayback().downloadWifiOnly;
        final net = await SystemChannel.getNetworkState();
        if (!net.hasInternet) {
          await _markItem(
            next.id,
            status: DownloadStatus.failed,
            error: AppStrings.exploreNoInternet,
          );
          break;
        }
        if (wifiOnly && !net.isWifi) {
          await _markItem(
            next.id,
            status: DownloadStatus.waitingWifi,
            error: null,
          );
          // Aguarda usuário abrir o app com Wi-Fi ou tocar em "Tentar de novo".
          break;
        }

        if (!foregroundStarted) {
          foregroundStarted = await DownloadChannel.startOrUpdateForeground(
            title: next.title,
            progress: 0,
          );
        }

        _activeItemId = next.id;
        _cancelledItemId = null;
        await _downloadSingleItem(next, foregroundActive: foregroundStarted);
        _activeItemId = null;

        if (_timedOut) {
          break;
        }
      }
    } finally {
      _processing = false;
      _activeItemId = null;
      if (foregroundStarted) {
        await DownloadChannel.stopForeground();
      }
    }
  }

  Future<void> _downloadSingleItem(
    DownloadQueueData item, {
    required bool foregroundActive,
  }) async {
    final provider = OnlineProvider.fromSourceKey(item.source);
    if (provider == null) {
      await _markItem(
        item.id,
        status: DownloadStatus.failed,
        error: AppStrings.downloaderNotAvailableForTrack,
      );
      return;
    }

    await _markItem(item.id, status: DownloadStatus.downloading, progress: 0.0);
    if (foregroundActive) {
      unawaited(
        DownloadChannel.startOrUpdateForeground(title: item.title, progress: 0),
      );
    }

    File? partFile;
    File? taggedFile;
    try {
      final streamInfo = await _onlineMedia.resolveDownloadStream(
        provider: provider,
        onlineId: item.onlineId,
      );

      if (_cancelledItemId == item.id) {
        await _handleCancelledOrTimeout(item.id);
        return;
      }

      // Verifica espaço livre antes de iniciar a escrita.
      final freeBytes = await DownloadChannel.getAvailableBytes();
      final requiredBytes =
          (streamInfo.totalBytes ?? (15 * 1024 * 1024)) + _minFreeMarginBytes;
      if (freeBytes >= 0 && freeBytes < requiredBytes) {
        await _markItem(
          item.id,
          status: DownloadStatus.failed,
          error: AppStrings.downloaderInsufficientSpace,
        );
        return;
      }

      final tmpDir = await _ensureTempDir();
      partFile = File(p.join(tmpDir.path, 'dl_${item.id}.${streamInfo.extension}.part'));
      if (await partFile.exists()) {
        await partFile.delete();
      }

      // Download em streaming (direto ou montando segmentos HLS do SoundCloud).
      var received = 0;
      if (streamInfo.isHls) {
        final hlsBytes = await _downloadHlsToPartFile(
          item: item,
          streamInfo: streamInfo,
          partFile: partFile,
          provider: provider,
          foregroundActive: foregroundActive,
        );
        if (hlsBytes == null) {
          // Cancelado ou timeout tratado internamente.
          return;
        }
        received = hlsBytes;
      } else {
        final req = http.Request('GET', streamInfo.url);
        if (streamInfo.headers.isNotEmpty) {
          req.headers.addAll(streamInfo.headers);
        }
        final streamed =
            await _http.send(req).timeout(const Duration(seconds: 25));
        if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
          throw OnlineSourceException(
            provider: provider,
            userMessage: provider == OnlineProvider.soundcloud
                ? AppStrings.exploreSoundCloudUnavailable
                : AppStrings.exploreYoutubeUnavailable,
          );
        }

        final totalBytes = streamed.contentLength ?? streamInfo.totalBytes ?? 0;
        var lastNotifyMs = 0;
        final sink = partFile.openWrite();

        try {
          await for (final chunk in streamed.stream) {
            if (_cancelledItemId == item.id || _timedOut) {
              await sink.close();
              await _safeDelete(partFile);
              await _handleCancelledOrTimeout(item.id);
              return;
            }
            sink.add(chunk);
            received += chunk.length;

            final nowMs = DateTime.now().millisecondsSinceEpoch;
            if (nowMs - lastNotifyMs >= 350) {
              lastNotifyMs = nowMs;
              final frac = totalBytes > 0
                  ? (received / totalBytes).clamp(0.0, 0.96)
                  : 0.0;
              await _updateProgress(item.id, frac);
              if (foregroundActive) {
                unawaited(
                  DownloadChannel.startOrUpdateForeground(
                    title: item.title,
                    progress: totalBytes > 0 ? (frac * 100).round() : -1,
                  ),
                );
              }
            }
          }
          await sink.flush();
        } finally {
          await sink.close();
        }
      }

      if (received <= 1024) {
        await _safeDelete(partFile);
        await _markItem(
          item.id,
          status: DownloadStatus.failed,
          error: AppStrings.downloaderNotAvailableForTrack,
        );
        return;
      }

      // Baixa miniatura para gravar capa na tag e no cache permanente do app.
      final thumbBytes = await _onlineMedia.fetchThumbnailBytes(item.thumbnailUrl);
      String? localCoverPath;
      int? dominantColor;
      if (thumbBytes != null && thumbBytes.isNotEmpty) {
        final support = await getApplicationSupportDirectory();
        final coversDir = Directory(p.join(support.path, 'covers'));
        if (!await coversDir.exists()) {
          await coversDir.create(recursive: true);
        }
        final coverFile = File(
          p.join(coversDir.path, 'dl_${item.source}_${item.onlineId}.jpg'),
        );
        await coverFile.writeAsBytes(thumbBytes, flush: false);
        localCoverPath = coverFile.path;
        try {
          dominantColor = await extractDominantColor(thumbBytes);
        } catch (_) {}
      }

      // Lê metadados originais do arquivo baixado (para validar duração pós-tag).
      int measuredDurationMs = item.durationMs;
      int? bitrate;
      int? sampleRate;
      try {
        final origMeta = readMetadata(partFile, getImage: false);
        if (origMeta.duration != null && origMeta.duration!.inMilliseconds > 0) {
          measuredDurationMs = origMeta.duration!.inMilliseconds;
        }
        if (origMeta.bitrate != null && origMeta.bitrate! > 0) {
          bitrate = origMeta.bitrate! > 20000
              ? (origMeta.bitrate! / 1000).round()
              : origMeta.bitrate;
        }
        if (origMeta.sampleRate != null && origMeta.sampleRate! > 0) {
          sampleRate = origMeta.sampleRate;
        }
      } catch (_) {}

      // Tenta gravar tags (título, artista, álbum, capa) numa CÓPIA e valida
      // relendo o arquivo (Condição 2). Se falhar ou divergir, usa o original.
      var fileToSave = partFile;
      var tagsVerified = false;
      final albumName = 'Prumo Downloads';
      if (streamInfo.extension == 'm4a' || streamInfo.extension == 'mp3') {
        taggedFile = File(
          p.join(tmpDir.path, 'dl_${item.id}_tagged.${streamInfo.extension}'),
        );
        tagsVerified = await _tryWriteAndVerifyTags(
          original: partFile,
          taggedCopy: taggedFile,
          title: item.title,
          artist: item.artist,
          album: albumName,
          coverBytes: thumbBytes,
          expectedDurationMs: measuredDurationMs,
        );
        if (tagsVerified) {
          fileToSave = taggedFile;
        } else {
          await _safeDelete(taggedFile);
        }
      }

      // Grava na pasta pública Música/Prumo Downloads/<Artista>/ via MediaStore.
      final artistFolder = DownloadUtils.sanitizeFileName(item.artist, maxLen: 45);
      final fileName = DownloadUtils.buildDownloadFileName(
        artist: item.artist,
        title: item.title,
        extension: streamInfo.extension,
      );

      final saved = await DownloadChannel.saveToMusicDownloads(
        tempPath: fileToSave.path,
        artistFolder: artistFolder,
        fileName: fileName,
        mimeType: streamInfo.mimeType,
        title: item.title,
        artist: item.artist,
        album: albumName,
      );

      // Registra Música/Prumo Downloads nas pastas da Biblioteca e promove a faixa
      // sem duplicatas (mantendo favoritos, playlists e contagens).
      await _trackRepo.addMusicFolder(saved.rootFolder);
      final promoted = await _trackRepo.promoteDownloadedTrack(
        localPath: saved.savedPath,
        source: item.source,
        onlineId: item.onlineId,
        title: item.title,
        artist: item.artist,
        album: albumName,
        durationMs: measuredDurationMs,
        codec: streamInfo.codec,
        bitrate: bitrate,
        sampleRate: sampleRate,
        coverPath: localCoverPath,
        dominantColor: dominantColor,
        metadataEdited: !tagsVerified,
      );
      onTrackPromoted?.call(promoted);

      await _markItem(
        item.id,
        status: DownloadStatus.completed,
        progress: 1.0,
        localPath: saved.savedPath,
      );
    } on OnlineSourceException catch (e, st) {
      ProblemLogService.instance.record(
        source: 'download_${item.source}',
        error: e,
        stackTrace: st,
        context: 'Falha no download',
      );
      await _markItem(
        item.id,
        status: DownloadStatus.failed,
        error: e.userMessage,
      );
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'download_${item.source}',
        error: e,
        stackTrace: st,
        context: 'Falha no download',
      );
      await _markItem(
        item.id,
        status: DownloadStatus.failed,
        error: AppStrings.downloaderStatusFailed,
      );
    } finally {
      await _safeDelete(partFile);
      await _safeDelete(taggedFile);
    }
  }

  /// Grava título, artista, álbum e capa em [taggedCopy] e RELEIA para validar
  /// integridade e duração (tolerância <= 1500 ms). Nunca retorna true se houver
  /// qualquer divergência.
  Future<bool> _tryWriteAndVerifyTags({
    required File original,
    required File taggedCopy,
    required String title,
    required String artist,
    required String album,
    required Uint8List? coverBytes,
    required int expectedDurationMs,
  }) async {
    try {
      await original.copy(taggedCopy.path);
      updateMetadata(taggedCopy, (meta) {
        if (meta is Mp4Metadata) {
          meta.title = title;
          meta.artist = artist;
          meta.album = album;
          if (coverBytes != null && coverBytes.isNotEmpty) {
            meta.picture = Picture(coverBytes, 'image/jpeg', PictureType.coverFront);
          }
        } else if (meta is Mp3Metadata) {
          meta.songName = title;
          meta.bandOrOrchestra = artist;
          meta.album = album;
          if (coverBytes != null && coverBytes.isNotEmpty) {
            meta.pictures.clear();
            meta.pictures.add(
              Picture(coverBytes, 'image/jpeg', PictureType.coverFront),
            );
          }
        }
      });

      // Releitura obrigatória de validação.
      if (!await taggedCopy.exists() || await taggedCopy.length() <= 1024) {
        return false;
      }
      final verified = readMetadata(taggedCopy, getImage: false);
      if (verified.title?.trim() != title.trim()) return false;
      if (verified.artist?.trim() != artist.trim()) return false;
      if (expectedDurationMs > 0 && verified.duration != null) {
        final diff =
            (verified.duration!.inMilliseconds - expectedDurationMs).abs();
        if (diff > 1500) return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _handleCancelledOrTimeout(int id) async {
    if (_timedOut) {
      await _markItem(
        id,
        status: DownloadStatus.failed,
        progress: 0.0,
        error: AppStrings.downloaderTimeoutPaused,
      );
    } else {
      await _markItem(id, status: DownloadStatus.cancelled, progress: 0.0);
    }
  }

  Future<Directory> _ensureTempDir() async {
    final tmp = await getTemporaryDirectory();
    final dir = Directory(p.join(tmp.path, 'prumo_dl_tmp'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<void> _cleanupOrphanTempFiles() async {
    try {
      final tmp = await getTemporaryDirectory();
      final dir = Directory(p.join(tmp.path, 'prumo_dl_tmp'));
      if (await dir.exists()) {
        await for (final entity in dir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  Future<void> _safeDelete(File? f) async {
    if (f == null) return;
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// Baixa e concatena os segmentos de um manifesto HLS (`.m3u8`) do SoundCloud
  /// em [partFile], atualizando progresso e respeitando cancelamento/timeout.
  /// Retorna o total de bytes gravados ou `null` se cancelado/timeout.
  Future<int?> _downloadHlsToPartFile({
    required DownloadQueueData item,
    required DownloadStreamInfo streamInfo,
    required File partFile,
    required OnlineProvider provider,
    required bool foregroundActive,
  }) async {
    Future<({Uri uri, String body})> fetchPlaylist(Uri uri) async {
      final resp = await _http
          .get(uri, headers: streamInfo.headers)
          .timeout(const Duration(seconds: 20));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw OnlineSourceException(
          provider: provider,
          userMessage: AppStrings.exploreSoundCloudUnavailable,
        );
      }
      return (uri: uri, body: resp.body);
    }

    var pl = await fetchPlaylist(streamInfo.url);
    var lines = pl.body
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // Se for master playlist (`#EXT-X-STREAM-INF`), segue a primeira variante.
    if (lines.any((l) => l.startsWith('#EXT-X-STREAM-INF'))) {
      String? variantLine;
      for (final l in lines) {
        if (!l.startsWith('#')) {
          variantLine = l;
          break;
        }
      }
      if (variantLine == null) {
        throw const OnlineSourceException(
          provider: OnlineProvider.soundcloud,
          userMessage: AppStrings.downloaderNotAvailableForTrack,
          isUnavailableItem: true,
        );
      }
      pl = await fetchPlaylist(pl.uri.resolve(variantLine));
      lines = pl.body
          .split(RegExp(r'\r?\n'))
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
    }

    // Rejeita streams HLS criptografados (DRM / AES-128) com segurança.
    if (lines.any(
      (l) => l.startsWith('#EXT-X-KEY') && !l.contains('METHOD=NONE'),
    )) {
      throw const OnlineSourceException(
        provider: OnlineProvider.soundcloud,
        userMessage: AppStrings.downloaderNotAvailableForTrack,
        isUnavailableItem: true,
      );
    }

    final segmentUris = <Uri>[
      for (final l in lines)
        if (!l.startsWith('#')) pl.uri.resolve(l),
    ];
    if (segmentUris.isEmpty) {
      throw const OnlineSourceException(
        provider: OnlineProvider.soundcloud,
        userMessage: AppStrings.downloaderNotAvailableForTrack,
        isUnavailableItem: true,
      );
    }

    var received = 0;
    var lastNotifyMs = 0;
    final sink = partFile.openWrite();
    try {
      for (var i = 0; i < segmentUris.length; i++) {
        if (_cancelledItemId == item.id || _timedOut) {
          await sink.close();
          await _safeDelete(partFile);
          await _handleCancelledOrTimeout(item.id);
          return null;
        }
        final segResp = await _http
            .get(segmentUris[i], headers: streamInfo.headers)
            .timeout(const Duration(seconds: 20));
        if (segResp.statusCode < 200 || segResp.statusCode >= 300) {
          throw OnlineSourceException(
            provider: provider,
            userMessage: AppStrings.exploreSoundCloudUnavailable,
          );
        }
        sink.add(segResp.bodyBytes);
        received += segResp.bodyBytes.length;

        final nowMs = DateTime.now().millisecondsSinceEpoch;
        if (nowMs - lastNotifyMs >= 300 || i == segmentUris.length - 1) {
          lastNotifyMs = nowMs;
          final frac =
              ((i + 1) / segmentUris.length * 0.95).clamp(0.0, 0.96);
          await _updateProgress(item.id, frac);
          if (foregroundActive) {
            unawaited(
              DownloadChannel.startOrUpdateForeground(
                title: item.title,
                progress: (frac * 100).round(),
              ),
            );
          }
        }
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    return received;
  }

  Future<void> _updateProgress(int id, double progress) async {
    try {
      await (_db.update(_db.downloadQueue)..where((d) => d.id.equals(id)))
          .write(DownloadQueueCompanion(progress: Value(progress)));
    } catch (_) {}
  }

  Future<void> _markItem(
    int id, {
    required String status,
    double? progress,
    String? error,
    String? localPath,
  }) async {
    await (_db.update(_db.downloadQueue)..where((d) => d.id.equals(id))).write(
      DownloadQueueCompanion(
        status: Value(status),
        progress: progress != null ? Value(progress) : const Value.absent(),
        errorMessage: Value(error),
        localPath: localPath != null ? Value(localPath) : const Value.absent(),
      ),
    );
  }

  static DownloadQueueItem _toItem(DownloadQueueData r) => DownloadQueueItem(
        id: r.id,
        source: r.source,
        onlineId: r.onlineId,
        pageUrl: r.pageUrl,
        title: r.title,
        artist: r.artist,
        thumbnailUrl: r.thumbnailUrl,
        durationMs: r.durationMs,
        status: r.status,
        progress: r.progress,
        errorMessage: r.errorMessage,
        localPath: r.localPath,
      );

  Future<void> dispose() async {
    await _timeoutSub?.cancel();
    _http.close();
  }
}
