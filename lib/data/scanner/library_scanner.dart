import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../db/app_database.dart';
import '../repositories/track_repository.dart';
import 'cover_color_extractor.dart';
import 'dj_tag_reader.dart';
import 'replay_gain_reader.dart';

/// Progresso emitido durante o escaneamento de uma pasta.
class ScanProgress {
  const ScanProgress({
    required this.scanned,
    required this.total,
    this.currentFile,
    this.done = false,
  });

  final int scanned;
  final int total;
  final String? currentFile;
  final bool done;

  double? get fraction => total > 0 ? scanned / total : null;
}

/// Resultado de leitura de um único arquivo dentro do isolate.
class _ParsedFile {
  const _ParsedFile({
    required this.path,
    required this.title,
    required this.artist,
    required this.albumArtist,
    required this.album,
    required this.year,
    required this.trackNumber,
    required this.discNumber,
    required this.durationMs,
    required this.codec,
    required this.bitrate,
    required this.sampleRate,
    required this.rgTrackGainDb,
    required this.rgTrackPeak,
    required this.rgAlbumGainDb,
    required this.rgAlbumPeak,
    required this.bpm,
    required this.musicalKey,
    required this.coverPath,
    required this.dominantColor,
  });

  final String path;
  final String title;
  final String artist;
  final String? albumArtist;
  final String album;
  final int? year;
  final int? trackNumber;
  final int? discNumber;
  final int durationMs;
  final String codec;
  final int? bitrate;
  final int? sampleRate;
  final double? rgTrackGainDb;
  final double? rgTrackPeak;
  final double? rgAlbumGainDb;
  final double? rgAlbumPeak;
  final double? bpm;
  final String? musicalKey;
  final String? coverPath;
  final int? dominantColor;
}

/// Varre uma pasta recursivamente, lê tags, extrai capas e cores dominantes
/// e grava no banco SQLite.
class LibraryScanner {
  LibraryScanner(this._repo);

  final TrackRepository _repo;

  static const _supportedExtensions = {
    '.mp3',
    '.m4a',
    '.flac',
    '.ogg',
    '.wav',
    '.opus',
    '.aac',
  };

  static const _folderCoverNames = [
    'cover.jpg',
    'cover.jpeg',
    'cover.png',
    'folder.jpg',
    'folder.jpeg',
    'folder.png',
  ];

  /// Escaneia [directoryPath] recursivamente e emite eventos de progresso.
  Stream<ScanProgress> scanDirectory(String directoryPath) async* {
    yield const ScanProgress(scanned: 0, total: 0);

    final root = Directory(directoryPath);
    if (!await root.exists()) {
      yield const ScanProgress(scanned: 0, total: 0, done: true);
      return;
    }

    await _repo.addMusicFolder(directoryPath);

    final audioFiles = <String>[];
    final folderCovers = <String, String?>{};

    // Coleta arquivos de áudio recursivamente, ignorando subpastas inacessíveis.
    try {
      await for (final entity in root.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final ext = p.extension(entity.path).toLowerCase();
        if (_supportedExtensions.contains(ext)) {
          audioFiles.add(entity.path);
        }
      }
    } catch (_) {
      // Continua com os arquivos já coletados caso alguma subpasta falhe.
    }

    final total = audioFiles.length;
    if (total == 0) {
      yield const ScanProgress(scanned: 0, total: 0, done: true);
      return;
    }

    final supportDir = await getApplicationSupportDirectory();
    final coversDir = Directory(p.join(supportDir.path, 'covers'));
    if (!await coversDir.exists()) {
      await coversDir.create(recursive: true);
    }

    // Cache em memória da cor dominante por caminho de capa, evitando
    // recalcular a mesma capa para todas as faixas de um álbum.
    final colorCache = <String, int?>{};
    final batch = <TracksCompanion>[];
    var scanned = 0;

    for (final filePath in audioFiles) {
      final dirPath = p.dirname(filePath);
      final folderCover = folderCovers.putIfAbsent(
        dirPath,
        () => _findFolderCover(dirPath),
      );

      final parsed = await Isolate.run(
        () => _parseSingleFile(
          filePath: filePath,
          coversDirPath: coversDir.path,
          folderCoverPath: folderCover,
          unknownArtist: AppStrings.unknownArtist,
          unknownAlbum: AppStrings.unknownAlbum,
          knownColors: colorCache,
        ),
      );

      if (parsed.coverPath != null && !colorCache.containsKey(parsed.coverPath)) {
        colorCache[parsed.coverPath!] = parsed.dominantColor;
      }

      batch.add(
        TracksCompanion(
          path: Value(parsed.path),
          title: Value(parsed.title),
          artist: Value(parsed.artist),
          albumArtist: Value(parsed.albumArtist),
          album: Value(parsed.album),
          year: Value(parsed.year),
          trackNumber: Value(parsed.trackNumber),
          discNumber: Value(parsed.discNumber),
          durationMs: Value(parsed.durationMs),
          codec: Value(parsed.codec),
          bitrate: Value(parsed.bitrate),
          sampleRate: Value(parsed.sampleRate),
          rgTrackGainDb: Value(parsed.rgTrackGainDb),
          rgTrackPeak: Value(parsed.rgTrackPeak),
          rgAlbumGainDb: Value(parsed.rgAlbumGainDb),
          rgAlbumPeak: Value(parsed.rgAlbumPeak),
          bpm: parsed.bpm != null ? Value(parsed.bpm) : const Value.absent(),
          musicalKey: parsed.musicalKey != null
              ? Value(parsed.musicalKey)
              : const Value.absent(),
          coverPath: Value(parsed.coverPath),
          dominantColor: Value(parsed.dominantColor),
          source: const Value('local'),
        ),
      );

      scanned++;
      // Grava em lotes de 25 para a biblioteca ir aparecendo durante scans grandes.
      if (batch.length >= 25) {
        await _repo.upsertBatch(List.of(batch));
        batch.clear();
      }

      yield ScanProgress(
        scanned: scanned,
        total: total,
        currentFile: p.basename(filePath),
      );
    }

    if (batch.isNotEmpty) {
      await _repo.upsertBatch(batch);
    }

    yield ScanProgress(scanned: total, total: total, done: true);
  }

  /// Escaneamento incremental silencioso ao abrir o app: verifica as pastas
  /// cadastradas e indexa SOMENTE arquivos novos ainda não presentes no banco.
  Future<int> scanNewFilesQuietly() async {
    try {
      final folders = await _repo.getMusicFolders();
      if (folders.isEmpty) return 0;

      final existingTracks = await _repo.getAll(localOnly: true);
      final existingPaths = existingTracks.map((t) => t.path).toSet();

      final newFiles = <String>[];
      for (final folder in folders) {
        final dir = Directory(folder.path);
        if (!await dir.exists()) continue;
        try {
          await for (final entity in dir.list(
            recursive: true,
            followLinks: false,
          )) {
            if (entity is! File) continue;
            final ext = p.extension(entity.path).toLowerCase();
            if (!_supportedExtensions.contains(ext)) continue;
            if (!existingPaths.contains(entity.path)) {
              newFiles.add(entity.path);
            }
          }
        } catch (_) {}
      }

      if (newFiles.isEmpty) return 0;

      final supportDir = await getApplicationSupportDirectory();
      final coversDir = Directory(p.join(supportDir.path, 'covers'));
      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }
      final folderCoverCache = <String, String?>{};
      final colorCache = <String, int?>{};
      final batch = <TracksCompanion>[];

      for (final filePath in newFiles) {
        final parentDir = p.dirname(filePath);
        final folderCover = folderCoverCache.putIfAbsent(
          parentDir,
          () => _findFolderCover(parentDir),
        );
        final parsed = await Isolate.run(
          () => _parseSingleFile(
            filePath: filePath,
            coversDirPath: coversDir.path,
            folderCoverPath: folderCover,
            unknownArtist: AppStrings.unknownArtist,
            unknownAlbum: AppStrings.unknownAlbum,
            knownColors: colorCache,
          ),
        );
        if (parsed.coverPath != null &&
            !colorCache.containsKey(parsed.coverPath)) {
          colorCache[parsed.coverPath!] = parsed.dominantColor;
        }
        batch.add(
          TracksCompanion(
            path: Value(parsed.path),
            title: Value(parsed.title),
            artist: Value(parsed.artist),
            albumArtist: Value(parsed.albumArtist),
            album: Value(parsed.album),
            year: Value(parsed.year),
            trackNumber: Value(parsed.trackNumber),
            discNumber: Value(parsed.discNumber),
            durationMs: Value(parsed.durationMs),
            codec: Value(parsed.codec),
            bitrate: Value(parsed.bitrate),
            sampleRate: Value(parsed.sampleRate),
            rgTrackGainDb: Value(parsed.rgTrackGainDb),
            rgTrackPeak: Value(parsed.rgTrackPeak),
            rgAlbumGainDb: Value(parsed.rgAlbumGainDb),
            rgAlbumPeak: Value(parsed.rgAlbumPeak),
            bpm: parsed.bpm != null ? Value(parsed.bpm) : const Value.absent(),
            musicalKey: parsed.musicalKey != null
                ? Value(parsed.musicalKey)
                : const Value.absent(),
            coverPath: Value(parsed.coverPath),
            dominantColor: Value(parsed.dominantColor),
            source: const Value('local'),
          ),
        );
        if (batch.length >= 20) {
          await _repo.upsertBatch(List.of(batch));
          batch.clear();
        }
      }
      if (batch.isNotEmpty) {
        await _repo.upsertBatch(batch);
      }
      return newFiles.length;
    } catch (_) {
      return 0;
    }
  }

  /// Procura `cover.jpg`/`folder.jpg` (e variações) na pasta do arquivo.
  static String? _findFolderCover(String dirPath) {
    try {
      final dir = Directory(dirPath);
      final entries = dir.listSync(followLinks: false);
      final byLower = <String, String>{};
      for (final e in entries) {
        if (e is File) {
          byLower[p.basename(e.path).toLowerCase()] = e.path;
        }
      }
      for (final name in _folderCoverNames) {
        final match = byLower[name];
        if (match != null) return match;
      }
    } catch (_) {}
    return null;
  }

  /// Executa dentro de um isolate para manter a UI fluida.
  static Future<_ParsedFile> _parseSingleFile({
    required String filePath,
    required String coversDirPath,
    required String? folderCoverPath,
    required String unknownArtist,
    required String unknownAlbum,
    required Map<String, int?> knownColors,
  }) async {
    final ext = p.extension(filePath).toLowerCase();
    final codec = _codecFromExtension(ext);
    final fallbackTitle = p.basenameWithoutExtension(filePath);

    String title = fallbackTitle;
    String artist = unknownArtist;
    String? albumArtist;
    String album = unknownAlbum;
    int? year;
    int? trackNumber;
    int? discNumber;
    int durationMs = 0;
    int? bitrate;
    int? sampleRate;
    Uint8List? embeddedCover;

    try {
      final meta = readMetadata(File(filePath), getImage: true);
      if (meta.title != null && meta.title!.trim().isNotEmpty) {
        title = meta.title!.trim();
      }
      if (meta.artist != null && meta.artist!.trim().isNotEmpty) {
        artist = meta.artist!.trim();
      }
      if (meta.albumArtist != null && meta.albumArtist!.trim().isNotEmpty) {
        albumArtist = meta.albumArtist!.trim();
      }
      if (meta.album != null && meta.album!.trim().isNotEmpty) {
        album = meta.album!.trim();
      }
      year = meta.year?.year;
      trackNumber = meta.trackNumber;
      discNumber = meta.discNumber;
      if (meta.duration != null && meta.duration!.inMilliseconds > 0) {
        durationMs = meta.duration!.inMilliseconds;
      }
      if (meta.bitrate != null && meta.bitrate! > 0) {
        // Normaliza para kbps caso o parser retorne em bps.
        bitrate = meta.bitrate! > 20000 ? (meta.bitrate! / 1000).round() : meta.bitrate;
      }
      if (meta.sampleRate != null && meta.sampleRate! > 0) {
        sampleRate = meta.sampleRate;
      }
      if (meta.pictures.isNotEmpty) {
        // Prefere coverFront se houver várias imagens.
        final front = meta.pictures.where(
          (pic) => pic.pictureType == PictureType.coverFront,
        );
        final pic = front.isNotEmpty ? front.first : meta.pictures.first;
        if (pic.bytes.isNotEmpty) {
          embeddedCover = pic.bytes;
        }
      }
    } catch (_) {
      // Mantém os valores de fallback derivados do nome do arquivo.
    }

    String? coverPath;
    int? dominantColor;

    if (embeddedCover != null) {
      final hash = _fastHash(embeddedCover);
      final target = p.join(coversDirPath, '$hash.img');
      final file = File(target);
      if (!await file.exists()) {
        await file.writeAsBytes(embeddedCover, flush: false);
      }
      coverPath = target;
      dominantColor = knownColors.containsKey(target)
          ? knownColors[target]
          : await extractDominantColor(embeddedCover);
    } else if (folderCoverPath != null) {
      coverPath = folderCoverPath;
      if (knownColors.containsKey(folderCoverPath)) {
        dominantColor = knownColors[folderCoverPath];
      } else {
        try {
          final bytes = await File(folderCoverPath).readAsBytes();
          dominantColor = await extractDominantColor(bytes);
        } catch (_) {}
      }
    }

    final rg = ReplayGainTagReader.readFile(File(filePath));
    final dj = DjTagReader.readFile(File(filePath));

    return _ParsedFile(
      path: filePath,
      title: title,
      artist: artist,
      albumArtist: albumArtist,
      album: album,
      year: year,
      trackNumber: trackNumber,
      discNumber: discNumber,
      durationMs: durationMs,
      codec: codec,
      bitrate: bitrate,
      sampleRate: sampleRate,
      rgTrackGainDb: rg.trackGainDb,
      rgTrackPeak: rg.trackPeak,
      rgAlbumGainDb: rg.albumGainDb,
      rgAlbumPeak: rg.albumPeak,
      bpm: dj.bpm,
      musicalKey: dj.musicalKey,
      coverPath: coverPath,
      dominantColor: dominantColor,
    );
  }

  static String _codecFromExtension(String ext) => switch (ext) {
        '.m4a' || '.aac' => 'AAC',
        '.mp3' => 'MP3',
        '.flac' => 'FLAC',
        '.ogg' => 'OGG',
        '.opus' => 'OPUS',
        '.wav' => 'WAV',
        _ => ext.replaceFirst('.', '').toUpperCase(),
      };

  /// Hash FNV-1a 64-bit simples (com amostragem para capas grandes) para
  /// deduplicar capas idênticas no cache.
  static String _fastHash(Uint8List bytes) {
    var hash = 0x811c9dc5;
    final step = bytes.length > 4096 ? bytes.length ~/ 4096 : 1;
    for (var i = 0; i < bytes.length; i += step) {
      hash ^= bytes[i];
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    hash ^= bytes.length;
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
