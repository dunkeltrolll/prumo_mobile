import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path_pkg;

import '../../core/utils/lrc_parser.dart';
import '../../domain/models/lyrics.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';

/// Busca e faz cache local de letras na ordem de prioridade:
/// 1. Cache no banco (`lyrics`)
/// 2. Letra embutida na tag do arquivo (`audio_metadata_reader`)
/// 3. Arquivo `.lrc` com o mesmo nome ao lado da música (quando acessível)
/// 4. LRCLIB (`api/get` e fallback `api/search`), se [allowOnline] for true.
class LyricsRepository {
  LyricsRepository(this._db, {http.Client? client})
      : _client = client ?? http.Client();

  final AppDatabase _db;
  final http.Client _client;

  static const _userAgent = 'PrumoMobile/0.1';
  static const _timeout = Duration(seconds: 8);
  static const _notFoundTtl = Duration(days: 7);
  static const _durationToleranceSec = 3;

  Future<TrackLyrics> getLyricsForTrack(
    domain.Track track, {
    required bool allowOnline,
  }) async {
    // 1. Cache no banco
    final cached = await (_db.select(_db.lyrics)
          ..where((l) => l.trackId.equals(track.id)))
        .getSingleOrNull();

    if (cached != null) {
      final fromCache = _buildLyrics(
        syncedLrc: cached.syncedLrc,
        plainText: cached.plainText,
        source: cached.source,
      );
      if (!fromCache.isEmpty) return fromCache;

      // Respeita TTL de "não encontrada" (+7 dias).
      if (cached.notFoundUntil != null &&
          DateTime.now().isBefore(cached.notFoundUntil!)) {
        return const TrackLyrics.empty();
      }
    }

    // 2. Letra embutida na tag do arquivo (em isolate para não travar a UI).
    if (track.isLocal) {
      final tagLyrics = await _readEmbeddedLyrics(track.path);
      if (tagLyrics != null && tagLyrics.trim().isNotEmpty) {
        final isSynced = LrcParser.hasTimestamps(tagLyrics);
        await _saveCache(
          trackId: track.id,
          syncedLrc: isSynced ? tagLyrics : null,
          plainText: isSynced ? null : tagLyrics,
          source: 'tag',
        );
        return _buildLyrics(
          syncedLrc: isSynced ? tagLyrics : null,
          plainText: isSynced ? null : tagLyrics,
          source: 'tag',
        );
      }

      // 3. Arquivo .lrc ao lado da música (tentativa segura; pode ser bloqueado
      // pelo Scoped Storage no Android 13+).
      final lrcFileContent = await _readSidecarLrc(track.path);
      if (lrcFileContent != null && lrcFileContent.trim().isNotEmpty) {
        final isSynced = LrcParser.hasTimestamps(lrcFileContent);
        await _saveCache(
          trackId: track.id,
          syncedLrc: isSynced ? lrcFileContent : null,
          plainText: isSynced ? null : lrcFileContent,
          source: 'lrc_file',
        );
        return _buildLyrics(
          syncedLrc: isSynced ? lrcFileContent : null,
          plainText: isSynced ? null : lrcFileContent,
          source: 'lrc_file',
        );
      }
    }

    // 4. LRCLIB (online, se permitido nas configurações).
    if (!allowOnline) {
      return const TrackLyrics.empty();
    }

    final remote = await _fetchFromLrclib(track);
    if (remote == null) {
      // Erro de rede / timeout: não grava notFoundUntil para tentar depois.
      return const TrackLyrics.empty();
    }

    if (remote.isEmpty) {
      await _saveCache(
        trackId: track.id,
        source: 'lrclib',
        notFoundUntil: DateTime.now().add(_notFoundTtl),
      );
      return const TrackLyrics.empty();
    }

    await _saveCache(
      trackId: track.id,
      syncedLrc: remote.syncedLrc,
      plainText: remote.plainText,
      source: 'lrclib',
    );
    return _buildLyrics(
      syncedLrc: remote.syncedLrc,
      plainText: remote.plainText,
      source: 'lrclib',
    );
  }

  static Future<String?> _readEmbeddedLyrics(String filePath) async {
    try {
      return await Isolate.run(() {
        final file = File(filePath);
        if (!file.existsSync()) return null;
        final meta = readMetadata(file, getImage: false);
        return meta.lyrics;
      });
    } catch (_) {
      return null;
    }
  }

  static Future<String?> _readSidecarLrc(String audioPath) async {
    try {
      final dir = path_pkg.dirname(audioPath);
      final base = path_pkg.basenameWithoutExtension(audioPath);
      final lrcFile = File(path_pkg.join(dir, '$base.lrc'));
      if (await lrcFile.exists()) {
        return await lrcFile.readAsString();
      }
    } catch (_) {
      // Scoped Storage pode impedir leitura de arquivos .lrc no Android 13+.
    }
    return null;
  }

  /// Retorna `null` em erro de rede/timeout (para não marcar como "não encontrada"),
  /// ou `_RemoteLyrics` (possivelmente vazio quando o LRCLIB retorna 404/sem match).
  Future<_RemoteLyrics?> _fetchFromLrclib(domain.Track track) async {
    final durationSec = track.duration.inSeconds;
    final headers = const {'User-Agent': _userAgent};

    // Tentativa 1: /api/get com artista, título, álbum e duração.
    try {
      final getUri = Uri.https('lrclib.net', '/api/get', {
        'artist_name': track.artist,
        'track_name': track.title,
        'album_name': track.album,
        if (durationSec > 0) 'duration': '$durationSec',
      });
      final res = await _client.get(getUri, headers: headers).timeout(_timeout);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final parsed = _extractLrclibItem(data);
        if (!parsed.isEmpty) return parsed;
      } else if (res.statusCode != 404) {
        return null;
      }
    } catch (_) {
      return null;
    }

    // Tentativa 2 (fallback após 404): /api/search por track_name + artist_name.
    try {
      final searchUri = Uri.https('lrclib.net', '/api/search', {
        'track_name': track.title,
        'artist_name': track.artist,
      });
      final res =
          await _client.get(searchUri, headers: headers).timeout(_timeout);
      if (res.statusCode != 200) {
        return res.statusCode == 404 ? const _RemoteLyrics() : null;
      }
      final list = jsonDecode(res.body) as List<dynamic>;
      if (list.isEmpty) return const _RemoteLyrics();

      Map<String, dynamic>? best;
      double bestDiff = double.infinity;

      for (final rawItem in list) {
        if (rawItem is! Map<String, dynamic>) continue;
        final item = _extractLrclibItem(rawItem);
        if (item.isEmpty) continue;

        final itemDur = (rawItem['duration'] as num?)?.toDouble();
        if (durationSec > 0 && itemDur != null) {
          final diff = (itemDur - durationSec).abs();
          if (diff <= _durationToleranceSec && diff < bestDiff) {
            bestDiff = diff;
            best = rawItem;
          }
        } else {
          best ??= rawItem;
        }
      }

      return best != null ? _extractLrclibItem(best) : const _RemoteLyrics();
    } catch (_) {
      return null;
    }
  }

  static _RemoteLyrics _extractLrclibItem(Map<String, dynamic> map) {
    final synced = (map['syncedLyrics'] as String?)?.trim();
    final plain = (map['plainLyrics'] as String?)?.trim();
    return _RemoteLyrics(
      syncedLrc: (synced != null && synced.isNotEmpty) ? synced : null,
      plainText: (plain != null && plain.isNotEmpty) ? plain : null,
    );
  }

  Future<void> _saveCache({
    required int trackId,
    String? syncedLrc,
    String? plainText,
    required String source,
    DateTime? notFoundUntil,
  }) async {
    await _db.into(_db.lyrics).insertOnConflictUpdate(
          LyricsCompanion(
            trackId: Value(trackId),
            syncedLrc: Value(syncedLrc),
            plainText: Value(plainText),
            source: Value(source),
            fetchedAt: Value(DateTime.now()),
            notFoundUntil: Value(notFoundUntil),
          ),
        );
  }

  static TrackLyrics _buildLyrics({
    String? syncedLrc,
    String? plainText,
    required String source,
  }) {
    if (syncedLrc != null && syncedLrc.trim().isNotEmpty) {
      final lines = LrcParser.parse(syncedLrc);
      if (lines.isNotEmpty) {
        return TrackLyrics(
          syncedLines: lines,
          plainText: plainText,
          source: source,
        );
      }
    }
    if (plainText != null && plainText.trim().isNotEmpty) {
      return TrackLyrics(plainText: plainText.trim(), source: source);
    }
    return const TrackLyrics.empty();
  }
}

class _RemoteLyrics {
  const _RemoteLyrics({this.syncedLrc, this.plainText});

  final String? syncedLrc;
  final String? plainText;

  bool get isEmpty => syncedLrc == null && plainText == null;
}
