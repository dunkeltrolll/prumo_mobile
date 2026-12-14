import 'dart:math' as math;

import 'track.dart';

/// Modo de operação do Mix em uma playlist.
enum MixMode {
  /// Escolhe automaticamente preset, duração e curva conforme BPM e tom.
  auto,

  /// Permite personalizar cada transição individualmente entre faixas.
  custom;

  static MixMode fromString(String? raw) =>
      raw == 'custom' ? MixMode.custom : MixMode.auto;
}

/// Presets de transição inspirados no Mix de playlist do Spotify.
enum MixPreset {
  fade,
  rise,
  blend,
  overlap,
  wave,
  slam;

  static MixPreset fromString(String? raw) {
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return MixPreset.blend;
  }

  MixVolumeCurve get defaultCurve => switch (this) {
        MixPreset.fade => MixVolumeCurve.linear,
        MixPreset.rise => MixVolumeCurve.exponential,
        MixPreset.blend => MixVolumeCurve.equalPower,
        MixPreset.overlap => MixVolumeCurve.overlap,
        MixPreset.wave => MixVolumeCurve.sCurve,
        MixPreset.slam => MixVolumeCurve.slam,
      };

  MixEqMode get defaultEq => switch (this) {
        MixPreset.blend || MixPreset.overlap => MixEqMode.bassSwap,
        MixPreset.wave => MixEqMode.midSwap,
        _ => MixEqMode.none,
      };

  MixFilterMode get defaultFilter => switch (this) {
        MixPreset.rise => MixFilterMode.highPassOut,
        MixPreset.wave => MixFilterMode.lowPassOut,
        _ => MixFilterMode.none,
      };

  int get defaultDurationMs => switch (this) {
        MixPreset.slam => 2000,
        MixPreset.fade => 5000,
        MixPreset.rise => 6000,
        MixPreset.blend => 8000,
        MixPreset.overlap => 10000,
        MixPreset.wave => 8000,
      };
}

/// Curva de volume aplicada entre o deck de saída (A) e o de entrada (B).
enum MixVolumeCurve {
  linear,
  equalPower,
  exponential,
  overlap,
  sCurve,
  slam;

  static MixVolumeCurve fromString(String? raw) {
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return MixVolumeCurve.equalPower;
  }
}

/// Modo de equalização durante a transição (aplicado na Parte 3 via DynamicsProcessing).
enum MixEqMode {
  none,
  bassSwap,
  midSwap,
  fullSwap;

  static MixEqMode fromString(String? raw) {
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return MixEqMode.none;
  }
}

/// Efeito de filtro durante a transição (aplicado na Parte 3 via sweep de bandas).
enum MixFilterMode {
  none,
  lowPassOut,
  highPassOut,
  lowPassIn,
  highPassIn;

  static MixFilterMode fromString(String? raw) {
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return MixFilterMode.none;
  }
}

/// Configuração geral do Mix para uma playlist específica.
class PlaylistMixConfig {
  const PlaylistMixConfig({
    required this.playlistId,
    this.enabled = false,
    this.mode = MixMode.auto,
    this.defaultPreset = MixPreset.blend,
    this.defaultDurationMs = 6000,
  });

  final int playlistId;
  final bool enabled;
  final MixMode mode;
  final MixPreset defaultPreset;
  final int defaultDurationMs;

  PlaylistMixConfig copyWith({
    int? playlistId,
    bool? enabled,
    MixMode? mode,
    MixPreset? defaultPreset,
    int? defaultDurationMs,
  }) =>
      PlaylistMixConfig(
        playlistId: playlistId ?? this.playlistId,
        enabled: enabled ?? this.enabled,
        mode: mode ?? this.mode,
        defaultPreset: defaultPreset ?? this.defaultPreset,
        defaultDurationMs: defaultDurationMs ?? this.defaultDurationMs,
      );
}

/// Configuração de transição entre duas faixas adjacentes (`fromTrackId` -> `toTrackId`).
class PlaylistTransition {
  const PlaylistTransition({
    required this.playlistId,
    required this.fromTrackId,
    required this.toTrackId,
    this.preset = MixPreset.blend,
    this.volumeCurve = MixVolumeCurve.equalPower,
    this.eqMode = MixEqMode.bassSwap,
    this.filterMode = MixFilterMode.none,
    this.durationMs = 6000,
    this.bars,
    this.cueOutMs,
    this.cueInMs = 0,
    this.tempoMatch = true,
  });

  final int playlistId;
  final int fromTrackId;
  final int toTrackId;
  final MixPreset preset;
  final MixVolumeCurve volumeCurve;
  final MixEqMode eqMode;
  final MixFilterMode filterMode;
  final int durationMs;
  final int? bars;

  /// Ponto (em ms) na faixa de saída onde a transição começa.
  /// Se `null`, começa em `duraçãoDaFaixa - durationMs`.
  final int? cueOutMs;

  /// Ponto (em ms) na faixa de entrada onde ela começa a tocar.
  final int cueInMs;

  /// Se `true`, alinha suavemente o BPM (até ±6%) na janela de transição.
  final bool tempoMatch;

  factory PlaylistTransition.fromPreset({
    required int playlistId,
    required int fromTrackId,
    required int toTrackId,
    required MixPreset preset,
    int? durationMs,
    int? bars,
    int? cueOutMs,
    int cueInMs = 0,
    bool tempoMatch = true,
  }) {
    return PlaylistTransition(
      playlistId: playlistId,
      fromTrackId: fromTrackId,
      toTrackId: toTrackId,
      preset: preset,
      volumeCurve: preset.defaultCurve,
      eqMode: preset.defaultEq,
      filterMode: preset.defaultFilter,
      durationMs: (durationMs ?? preset.defaultDurationMs).clamp(1000, 20000),
      bars: bars,
      cueOutMs: cueOutMs,
      cueInMs: cueInMs < 0 ? 0 : cueInMs,
      tempoMatch: tempoMatch,
    );
  }

  PlaylistTransition copyWith({
    int? playlistId,
    int? fromTrackId,
    int? toTrackId,
    MixPreset? preset,
    MixVolumeCurve? volumeCurve,
    MixEqMode? eqMode,
    MixFilterMode? filterMode,
    int? durationMs,
    int? bars,
    bool clearBars = false,
    int? cueOutMs,
    bool clearCueOut = false,
    int? cueInMs,
    bool? tempoMatch,
  }) =>
      PlaylistTransition(
        playlistId: playlistId ?? this.playlistId,
        fromTrackId: fromTrackId ?? this.fromTrackId,
        toTrackId: toTrackId ?? this.toTrackId,
        preset: preset ?? this.preset,
        volumeCurve: volumeCurve ?? this.volumeCurve,
        eqMode: eqMode ?? this.eqMode,
        filterMode: filterMode ?? this.filterMode,
        durationMs: (durationMs ?? this.durationMs).clamp(1000, 20000),
        bars: clearBars ? null : (bars ?? this.bars),
        cueOutMs: clearCueOut ? null : (cueOutMs ?? this.cueOutMs),
        cueInMs: (cueInMs ?? this.cueInMs) < 0 ? 0 : (cueInMs ?? this.cueInMs),
        tempoMatch: tempoMatch ?? this.tempoMatch,
      );
}

/// Sessão de Mix ativa carregada no `PlayerService` ao tocar uma playlist mixada.
class ActiveMixSession {
  const ActiveMixSession({
    required this.config,
    this.transitions = const {},
  });

  final PlaylistMixConfig config;

  /// Mapa indexado por `"$fromTrackId:$toTrackId"` para busca O(1).
  final Map<String, PlaylistTransition> transitions;

  static String pairKey(int fromTrackId, int toTrackId) =>
      '$fromTrackId:$toTrackId';

  /// Resolve a transição efetiva entre [from] e [to].
  PlaylistTransition resolveTransition(Track from, Track to) {
    if (config.mode == MixMode.custom) {
      final custom = transitions[pairKey(from.id, to.id)];
      if (custom != null) return custom;
    }
    return MixCurveMath.resolveAutoTransition(
      playlistId: config.playlistId,
      from: from,
      to: to,
      fallbackPreset: config.defaultPreset,
      fallbackDurationMs: config.defaultDurationMs,
    );
  }
}

/// Matemática pura das curvas de volume e seleção automática de transições.
abstract final class MixCurveMath {
  /// Calcula o ganho `(outGain, inGain)` no intervalo `[0.0, 1.0]` para o progresso `t` ∈ `[0.0, 1.0]`.
  static (double outGain, double inGain) evaluateVolumes({
    required MixVolumeCurve curve,
    required double t,
  }) {
    final x = t.clamp(0.0, 1.0);
    return switch (curve) {
      MixVolumeCurve.linear => (1.0 - x, x),
      MixVolumeCurve.equalPower => (
          math.cos(x * math.pi * 0.5).clamp(0.0, 1.0),
          math.sin(x * math.pi * 0.5).clamp(0.0, 1.0),
        ),
      MixVolumeCurve.exponential => (
          math.pow(1.0 - x, 1.8).toDouble().clamp(0.0, 1.0),
          math.pow(x, 0.65).toDouble().clamp(0.0, 1.0),
        ),
      MixVolumeCurve.overlap => (
          x < 0.55 ? 1.0 : (1.0 - ((x - 0.55) / 0.45)).clamp(0.0, 1.0),
          x > 0.45 ? 1.0 : (x / 0.45).clamp(0.0, 1.0),
        ),
      MixVolumeCurve.sCurve => _evalSCurve(x),
      MixVolumeCurve.slam => (
          x < 0.82 ? 1.0 : (1.0 - ((x - 0.82) / 0.18)).clamp(0.0, 1.0),
          x < 0.78 ? 0.0 : ((x - 0.78) / 0.22).clamp(0.0, 1.0),
        ),
    };
  }

  static (double, double) _evalSCurve(double x) {
    final s = x * x * (3.0 - 2.0 * x);
    return ((1.0 - s).clamp(0.0, 1.0), s.clamp(0.0, 1.0));
  }

  /// Calcula duração de [bars] compassos (4/4) para um dado [bpm].
  static int barsToMs({required int bars, required double bpm}) {
    if (bpm <= 0 || bars <= 0) return 6000;
    final msPerBeat = 60000.0 / bpm;
    return (bars * 4 * msPerBeat).round().clamp(1500, 20000);
  }

  /// Seleciona automaticamente preset e duração com base nos metadados DJ das duas faixas.
  static PlaylistTransition resolveAutoTransition({
    required int playlistId,
    required Track from,
    required Track to,
    MixPreset fallbackPreset = MixPreset.blend,
    int fallbackDurationMs = 6000,
  }) {
    final bpmA = from.bpm;
    final bpmB = to.bpm;

    if (bpmA != null && bpmB != null && bpmA > 0 && bpmB > 0) {
      final diffRatio = (bpmA - bpmB).abs() / math.max(bpmA, bpmB);
      if (diffRatio <= 0.04) {
        // BPMs muito próximos: mistura longa em 8 compassos.
        return PlaylistTransition.fromPreset(
          playlistId: playlistId,
          fromTrackId: from.id,
          toTrackId: to.id,
          preset: MixPreset.blend,
          durationMs: barsToMs(bars: 4, bpm: (bpmA + bpmB) / 2.0),
          bars: 4,
        );
      }
      if (diffRatio <= 0.10) {
        // Diferença moderada: Rise suave de 2 compassos.
        return PlaylistTransition.fromPreset(
          playlistId: playlistId,
          fromTrackId: from.id,
          toTrackId: to.id,
          preset: MixPreset.rise,
          durationMs: barsToMs(bars: 2, bpm: bpmB),
          bars: 2,
        );
      }
      // Diferença grande de BPM: Fade mais curto para não embolar a batida.
      return PlaylistTransition.fromPreset(
        playlistId: playlistId,
        fromTrackId: from.id,
        toTrackId: to.id,
        preset: MixPreset.fade,
        durationMs: 4000,
        tempoMatch: false,
      );
    }

    return PlaylistTransition.fromPreset(
      playlistId: playlistId,
      fromTrackId: from.id,
      toTrackId: to.id,
      preset: fallbackPreset,
      durationMs: fallbackDurationMs,
    );
  }

  /// Calcula o instante seguro (em ms) de início do crossfade na faixa de saída,
  /// respeitando `cueOutMs` e impedindo cortes em faixas muito curtas.
  static int computeTriggerPositionMs({
    required int trackDurationMs,
    required int transitionDurationMs,
    int? cueOutMs,
  }) {
    if (trackDurationMs <= 2500) return -1;
    final safeDur = transitionDurationMs.clamp(
      1000,
      math.max(1000, (trackDurationMs * 0.45).round()),
    );
    if (cueOutMs != null && cueOutMs >= 1000 && cueOutMs < trackDurationMs - 500) {
      return cueOutMs;
    }
    return (trackDurationMs - safeDur)
        .clamp(1000, trackDurationMs - 500)
        .toInt();
  }

  /// Calcula offsets de 10 bandas (em dB, de -28 a 0) para o deck de saída e o
  /// deck de entrada durante a transição (Bass Swap / Mid Swap / Full Swap +
  /// sweep de filtro Passa-Baixa / Passa-Alta via DynamicsProcessing).
  ///
  /// Bandas: 0..2 = graves (31, 63, 125 Hz), 3..6 = médios (250..2k Hz),
  /// 7..9 = agudos (4k, 8k, 16k Hz).
  static (List<double> outOffsetsDb, List<double> inOffsetsDb)
      evaluateEqAndFilterOffsets({
    required MixEqMode eqMode,
    required MixFilterMode filterMode,
    required double t,
  }) {
    final x = t.clamp(0.0, 1.0);
    final out = List<double>.filled(10, 0.0);
    final inp = List<double>.filled(10, 0.0);

    // 1) EQ de transição (troca de faixas de frequência entre os decks).
    switch (eqMode) {
      case MixEqMode.none:
        break;
      case MixEqMode.bassSwap:
        // Graves da saída caem na primeira metade; graves da entrada entram na segunda.
        final outCut = (x / 0.55).clamp(0.0, 1.0) * -22.0;
        final inCut = (1.0 - ((x - 0.40) / 0.50).clamp(0.0, 1.0)) * -22.0;
        for (var i = 0; i <= 2; i++) {
          out[i] += outCut;
          inp[i] += inCut;
        }
      case MixEqMode.midSwap:
        final outCut = (x / 0.60).clamp(0.0, 1.0) * -18.0;
        final inCut = (1.0 - ((x - 0.35) / 0.55).clamp(0.0, 1.0)) * -18.0;
        for (var i = 3; i <= 6; i++) {
          out[i] += outCut;
          inp[i] += inCut;
        }
      case MixEqMode.fullSwap:
        final outLow = (x / 0.50).clamp(0.0, 1.0) * -22.0;
        final outHigh = ((x - 0.30) / 0.70).clamp(0.0, 1.0) * -14.0;
        final inLow = (1.0 - ((x - 0.45) / 0.50).clamp(0.0, 1.0)) * -22.0;
        for (var i = 0; i <= 2; i++) {
          out[i] += outLow;
          inp[i] += inLow;
        }
        for (var i = 7; i <= 9; i++) {
          out[i] += outHigh;
        }
    }

    // 2) Sweep aproximado de filtro Passa-Baixa / Passa-Alta por bandas.
    switch (filterMode) {
      case MixFilterMode.none:
        break;
      case MixFilterMode.lowPassOut:
        // Corta progressivamente de 16 kHz descendo até ~250 Hz na saída.
        final cutoffIdx = 9.0 - x * 6.5;
        for (var i = 0; i < 10; i++) {
          if (i > cutoffIdx) {
            out[i] += -((i - cutoffIdx) * 8.0).clamp(0.0, 26.0);
          }
        }
      case MixFilterMode.highPassOut:
        // Corta progressivamente de 31 Hz subindo até ~2 kHz na saída.
        final cutoffIdx = x * 6.0;
        for (var i = 0; i < 10; i++) {
          if (i < cutoffIdx) {
            out[i] += -((cutoffIdx - i) * 8.0).clamp(0.0, 26.0);
          }
        }
      case MixFilterMode.lowPassIn:
        // Entrada começa abafada (só graves) e abre até 16 kHz.
        final cutoffIdx = 2.5 + x * 7.5;
        for (var i = 0; i < 10; i++) {
          if (i > cutoffIdx) {
            inp[i] += -((i - cutoffIdx) * 8.0).clamp(0.0, 26.0);
          }
        }
      case MixFilterMode.highPassIn:
        // Entrada começa fina (só agudos) e abre os graves até 31 Hz.
        final cutoffIdx = (1.0 - x) * 6.0;
        for (var i = 0; i < 10; i++) {
          if (i < cutoffIdx) {
            inp[i] += -((cutoffIdx - i) * 8.0).clamp(0.0, 26.0);
          }
        }
    }

    for (var i = 0; i < 10; i++) {
      out[i] = out[i].clamp(-30.0, 0.0);
      inp[i] = inp[i].clamp(-30.0, 0.0);
    }
    return (out, inp);
  }

  /// Calcula velocidades `(outSpeed, inSpeed)` com preservação de pitch (±6% máx.)
  /// para sincronizar BPM suavemente durante a transição e retornar a 1.0x no final.
  static (double outSpeed, double inSpeed) evaluateTempoMatchSpeeds({
    required double? fromBpm,
    required double? toBpm,
    required bool tempoMatch,
    required double t,
  }) {
    if (!tempoMatch ||
        fromBpm == null ||
        toBpm == null ||
        fromBpm <= 0 ||
        toBpm <= 0) {
      return (1.0, 1.0);
    }
    final ratio = toBpm / fromBpm;
    // Só aplica beatmatch se a diferença for até 8% (acima disso distorceria).
    if (ratio < 0.92 || ratio > 1.08) return (1.0, 1.0);

    final x = t.clamp(0.0, 1.0);
    final outTarget = ratio.clamp(0.94, 1.06);
    final inStart = (1.0 / ratio).clamp(0.94, 1.06);

    // Saída acelera/desacelera suavemente rumo ao BPM da entrada;
    // entrada começa alinhada ao BPM da saída e volta suavemente para 1.0x.
    final outSpeed = (1.0 + (outTarget - 1.0) * x).clamp(0.94, 1.06);
    final inSpeed = (inStart + (1.0 - inStart) * x).clamp(0.94, 1.06);
    return (outSpeed, inSpeed);
  }
}
