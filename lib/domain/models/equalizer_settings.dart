import 'dart:math' as math;

/// Preset do equalizador de 10 bandas.
class EqualizerPreset {
  const EqualizerPreset({
    required this.id,
    required this.label,
    required this.bandsDb,
  });

  final String id;
  final String label;
  final List<double> bandsDb;
}

/// Configurações do equalizador de 10 bandas (±12 dB) com pré-amp automático.
class EqualizerSettings {
  const EqualizerSettings({
    this.enabled = false,
    this.presetId = presetFlatId,
    this.bandsDb = flatBands,
    this.volumeBoostDb = 0.0,
  });

  static const presetFlatId = 'flat';
  static const presetCustomId = 'custom';
  static const double minDb = -12.0;
  static const double maxDb = 12.0;
  static const double maxBoostDb = 12.0;

  static const List<int> frequenciesHz = [
    31,
    63,
    125,
    250,
    500,
    1000,
    2000,
    4000,
    8000,
    16000,
  ];

  static const List<String> frequencyLabels = [
    '31',
    '63',
    '125',
    '250',
    '500',
    '1k',
    '2k',
    '4k',
    '8k',
    '16k',
  ];

  static const List<double> flatBands = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];

  static const List<EqualizerPreset> presets = [
    EqualizerPreset(
      id: presetFlatId,
      label: 'Flat',
      bandsDb: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    ),
    EqualizerPreset(
      id: 'bass_boost',
      label: 'Reforço de graves',
      bandsDb: [6, 5, 4, 2, 0, 0, 0, 0, 0, 0],
    ),
    EqualizerPreset(
      id: 'treble_boost',
      label: 'Reforço de agudos',
      bandsDb: [0, 0, 0, 0, 0, 1, 2, 4, 5, 6],
    ),
    EqualizerPreset(
      id: 'rock',
      label: 'Rock',
      bandsDb: [4, 3, 2, 0, -1, -1, 1, 3, 4, 4],
    ),
    EqualizerPreset(
      id: 'metal',
      label: 'Metal',
      bandsDb: [5, 4, 2, -1, -2, 0, 2, 4, 5, 4],
    ),
    EqualizerPreset(
      id: 'pop',
      label: 'Pop',
      bandsDb: [-1, 1, 3, 4, 2, 0, -1, 1, 2, 3],
    ),
    EqualizerPreset(
      id: 'jazz',
      label: 'Jazz',
      bandsDb: [3, 2, 1, 2, -1, -1, 0, 1, 2, 3],
    ),
    EqualizerPreset(
      id: 'classical',
      label: 'Clássica',
      bandsDb: [4, 3, 2, 1, -1, -1, 0, 2, 3, 4],
    ),
    EqualizerPreset(
      id: 'vocal',
      label: 'Vocal',
      bandsDb: [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1],
    ),
    EqualizerPreset(
      id: 'electronic',
      label: 'Eletrônica',
      bandsDb: [5, 4, 1, 0, -2, 1, 2, 3, 4, 5],
    ),
  ];

  final bool enabled;
  final String presetId;
  final List<double> bandsDb;

  /// Boost extra de volume (0.0 a 12.0 dB, exibido como 0% a +100%).
  final double volumeBoostDb;

  int get volumeBoostPercent =>
      ((volumeBoostDb / maxBoostDb) * 100).round().clamp(0, 100);

  /// Pré-amp automático (sempre <= 0 dB) que compensa o maior reforço
  /// positivo das bandas para evitar distorção/clipping.
  double get preAmpDb => computePreAmpDb(bandsDb);

  static double computePreAmpDb(List<double> bands) {
    var maxPositive = 0.0;
    for (final b in bands) {
      if (b > maxPositive) maxPositive = b;
    }
    return maxPositive <= 0 ? 0.0 : -maxPositive.clamp(0.0, maxDb);
  }

  /// Normaliza uma lista qualquer para exatamente 10 bandas em [-12, +12].
  static List<double> normalizeBands(List<double> input) {
    return List<double>.generate(
      10,
      (i) => i < input.length
          ? input[i].clamp(minDb, maxDb).toDouble()
          : 0.0,
      growable: false,
    );
  }

  /// Fator linear de atenuação (0..1) equivalente ao pré-amp, usado no
  /// fallback de aparelhos sem pré-amp nativo.
  double get preAmpLinear =>
      preAmpDb >= 0 ? 1.0 : math.pow(10.0, preAmpDb / 20.0).toDouble();

  EqualizerSettings copyWith({
    bool? enabled,
    String? presetId,
    List<double>? bandsDb,
    double? volumeBoostDb,
  }) =>
      EqualizerSettings(
        enabled: enabled ?? this.enabled,
        presetId: presetId ?? this.presetId,
        bandsDb: bandsDb != null ? normalizeBands(bandsDb) : this.bandsDb,
        volumeBoostDb: (volumeBoostDb ?? this.volumeBoostDb)
            .clamp(0.0, maxBoostDb)
            .toDouble(),
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EqualizerSettings ||
        other.enabled != enabled ||
        other.presetId != presetId ||
        (other.volumeBoostDb - volumeBoostDb).abs() > 0.01 ||
        other.bandsDb.length != bandsDb.length) {
      return false;
    }
    for (var i = 0; i < bandsDb.length; i++) {
      if (other.bandsDb[i] != bandsDb[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        enabled,
        presetId,
        volumeBoostDb.round(),
        Object.hashAll(bandsDb),
      );
}
