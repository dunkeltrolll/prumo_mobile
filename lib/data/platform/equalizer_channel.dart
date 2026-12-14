import 'dart:io';

import 'package:flutter/services.dart';

import '../../domain/models/equalizer_settings.dart';

/// Status reportado pelo motor nativo de equalizador no Android.
class EqualizerEngineStatus {
  const EqualizerEngineStatus({
    this.engine = 'none',
    this.bandCount = 10,
    this.supportsPositiveBoost = true,
  });

  /// `'dynamics_processing'`, `'legacy_equalizer'`, `'unavailable'` ou `'none'`.
  final String engine;
  final int bandCount;
  final bool supportsPositiveBoost;

  bool get isFallbackLimited => engine == 'legacy_equalizer' && bandCount < 10;
  bool get isUnavailable => engine == 'unavailable';
}

/// Canal nativo para o equalizador de 10 bandas (`DynamicsProcessing` no
/// Android 9+ e fallback para `Equalizer` padrão em Android 7–8.1).
abstract final class EqualizerChannel {
  static const _channel = MethodChannel('com.prumo.prumo_mobile/equalizer');

  static Future<EqualizerEngineStatus> apply({
    required int sessionId,
    required EqualizerSettings settings,
    required double replayGainBoostDb,
    int slot = 0,
    List<double> mixOffsetsDb = const [],
  }) async {
    if (!Platform.isAndroid || sessionId <= 0) {
      return const EqualizerEngineStatus();
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('apply', {
        'sessionId': sessionId,
        'enabled': settings.enabled,
        'bandsDb': settings.bandsDb,
        'preAmpDb': settings.preAmpDb,
        'replayGainBoostDb': replayGainBoostDb,
        'volumeBoostDb': settings.volumeBoostDb,
        'slot': slot,
        if (mixOffsetsDb.isNotEmpty) 'mixOffsetsDb': mixOffsetsDb,
      });
      if (raw == null) return const EqualizerEngineStatus();
      return EqualizerEngineStatus(
        engine: (raw['engine'] as String?) ?? 'none',
        bandCount: (raw['bandCount'] as num?)?.toInt() ?? 0,
        supportsPositiveBoost: (raw['supportsPositiveBoost'] as bool?) ?? false,
      );
    } catch (_) {
      return const EqualizerEngineStatus(
        engine: 'unavailable',
        bandCount: 0,
        supportsPositiveBoost: false,
      );
    }
  }

  static Future<void> release({int? slot}) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>(
        'release',
        slot == null ? null : {'slot': slot},
      );
    } catch (_) {}
  }
}
