import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/camelot_wheel.dart';

/// Resultado da análise offline de uma faixa local (forma de onda + BPM + tom).
class AudioAnalysisResult {
  const AudioAnalysisResult({
    required this.peaks,
    required this.durationMs,
    this.bpm,
    this.camelotKey,
  });

  final List<double> peaks;
  final int durationMs;
  final double? bpm;
  final String? camelotKey;
}

/// Canal nativo para o analisador offline (`PrumoAudioAnalyzer.kt`) com cache leve
/// em disco para as formas de onda já calculadas.
abstract final class AudioAnalyzerChannel {
  static const _channel = MethodChannel('com.prumo.prumo_mobile/analyzer');

  /// Analisa [filePath] via `MediaExtractor` + `MediaCodec` (em thread de fundo).
  /// Usa cache em disco para evitar re-decodificar a mesma faixa no editor.
  static Future<AudioAnalysisResult?> analyzeTrack({
    required int trackId,
    required String filePath,
    int buckets = 200,
    bool forceReanalyze = false,
  }) async {
    if (!Platform.isAndroid || filePath.isEmpty) return null;
    if (!File(filePath).existsSync()) return null;

    if (!forceReanalyze && trackId > 0) {
      final cached = await _readCache(trackId);
      if (cached != null) return cached;
    }

    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('analyze', {
        'path': filePath,
        'buckets': buckets.clamp(64, 400),
      });
      if (raw == null || raw['error'] != null) return null;

      final rawPeaks = (raw['peaks'] as List?) ?? const [];
      final peaks = rawPeaks
          .map((e) => (e as num).toDouble().clamp(0.0, 1.0))
          .toList(growable: false);
      if (peaks.isEmpty) return null;

      final durMs = (raw['durationMs'] as num?)?.toInt() ?? 0;
      final bpmRaw = (raw['bpm'] as num?)?.toDouble();
      final bpm = (bpmRaw != null && bpmRaw >= 40.0 && bpmRaw <= 240.0)
          ? double.parse(bpmRaw.toStringAsFixed(1))
          : null;
      final keyRaw = raw['key'] as String?;
      final camelot = CamelotWheel.toCamelot(keyRaw);

      final result = AudioAnalysisResult(
        peaks: peaks,
        durationMs: durMs,
        bpm: bpm,
        camelotKey: camelot,
      );
      if (trackId > 0) {
        await _writeCache(trackId, result);
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  static Future<File?> _cacheFile(int trackId) async {
    try {
      final dir = await getApplicationSupportDirectory();
      final folder = Directory(p.join(dir.path, 'waveforms'));
      if (!await folder.exists()) {
        await folder.create(recursive: true);
      }
      return File(p.join(folder.path, 'wf2_$trackId.json'));
    } catch (_) {
      return null;
    }
  }

  static Future<AudioAnalysisResult?> _readCache(int trackId) async {
    try {
      final f = await _cacheFile(trackId);
      if (f == null || !await f.exists()) return null;
      final map = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      final peaks = ((map['peaks'] as List?) ?? const [])
          .map((e) => (e as num).toDouble().clamp(0.0, 1.0))
          .toList(growable: false);
      if (peaks.isEmpty) return null;
      return AudioAnalysisResult(
        peaks: peaks,
        durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
        bpm: (map['bpm'] as num?)?.toDouble(),
        camelotKey: map['camelotKey'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> _writeCache(
    int trackId,
    AudioAnalysisResult result,
  ) async {
    try {
      final f = await _cacheFile(trackId);
      if (f == null) return;
      await f.writeAsString(
        jsonEncode({
          'peaks': result.peaks
              .map((v) => double.parse(v.toStringAsFixed(3)))
              .toList(growable: false),
          'durationMs': result.durationMs,
          'bpm': result.bpm,
          'camelotKey': result.camelotKey,
        }),
        flush: false,
      );
    } catch (_) {}
  }
}
