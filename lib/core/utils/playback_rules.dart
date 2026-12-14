import 'dart:math' as math;

import '../../domain/models/playback_settings.dart';
import '../../domain/models/track.dart';
import 'format.dart';

/// Funções puras de regras de reprodução (contagem de execução, aleatório
/// por faixa/álbum/artista e formatação dos chips de áudio).
abstract final class PlaybackRules {
  /// Calcula o tempo restante do timer para dormir a partir do horário
  /// absoluto [endsAt] e do instante atual [now]. Nunca retorna negativo.
  static Duration? computeSleepRemaining({
    required DateTime? endsAt,
    DateTime? now,
  }) {
    if (endsAt == null) return null;
    final diff = endsAt.difference(now ?? DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Calcula quantos milissegundos efetivos a faixa precisa tocar para contar
  /// como execução. No modo "Porcentagem da faixa", se a duração for
  /// desconhecida (`<= 0`), usa a regra por segundos como fallback.
  static int computePlayThresholdMs({
    required PlayCountMode mode,
    required int secondsValue,
    required int percentValue,
    required int trackDurationMs,
  }) {
    final safeSecondsMs = secondsValue.clamp(5, 600) * 1000;
    if (mode == PlayCountMode.seconds || trackDurationMs <= 0) {
      return safeSecondsMs;
    }
    final pct = percentValue.clamp(10, 100);
    return ((trackDurationMs * pct) / 100)
        .round()
        .clamp(1000, trackDurationMs);
  }

  /// Embaralha [tracks] de acordo com [scope]:
  /// - `track`: embaralha todas as faixas individualmente.
  /// - `album`: mantém cada álbum em ordem (disco, faixa, título) e sorteia a
  ///   ordem dos álbuns.
  /// - `artist`: mantém a discografia de cada artista em ordem (ano, álbum,
  ///   disco, faixa, título) e sorteia a ordem dos artistas.
  static List<Track> shuffleTracks(
    List<Track> tracks,
    ShuffleScope scope, {
    math.Random? random,
  }) {
    if (tracks.length <= 1) return List<Track>.of(tracks);
    final rng = random ?? math.Random();

    if (scope == ShuffleScope.track) {
      return List<Track>.of(tracks)..shuffle(rng);
    }

    if (scope == ShuffleScope.album) {
      final groups = <String, List<Track>>{};
      for (final t in tracks) {
        final key = '${_artistKey(t)}\u0000${normalizeForSearch(t.album)}';
        groups.putIfAbsent(key, () => []).add(t);
      }
      final albums = groups.values.toList()..shuffle(rng);
      final out = <Track>[];
      for (final albumTracks in albums) {
        albumTracks.sort(_compareTrackInAlbum);
        out.addAll(albumTracks);
      }
      return out;
    }

    // ShuffleScope.artist
    final byArtist = <String, List<Track>>{};
    for (final t in tracks) {
      byArtist.putIfAbsent(_artistKey(t), () => []).add(t);
    }
    final artists = byArtist.values.toList()..shuffle(rng);
    final out = <Track>[];
    for (final discography in artists) {
      discography.sort(_compareTrackInArtist);
      out.addAll(discography);
    }
    return out;
  }

  /// Formata o chip "Taxa de bits / amostragem", ex.:
  /// - `bitrate: 320, sampleRate: 44100` -> `"320 kbps · 44,1 kHz"`
  /// - `bitrate: 192, sampleRate: null`  -> `"192 kbps"`
  /// - `bitrate: null, sampleRate: 48000` -> `"48 kHz"`
  /// - ambos ausentes -> `null` (não exibir o chip).
  static String? formatBitrateSampleRate({int? bitrate, int? sampleRate}) {
    final parts = <String>[];
    if (bitrate != null && bitrate > 0) {
      parts.add('$bitrate kbps');
    }
    if (sampleRate != null && sampleRate > 0) {
      final khz = sampleRate / 1000.0;
      final rounded = (khz * 10).round() / 10;
      final text = rounded == rounded.roundToDouble()
          ? '${rounded.round()} kHz'
          : '${rounded.toStringAsFixed(1).replaceAll('.', ',')} kHz';
      parts.add(text);
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Formata um tamanho em bytes para exibição humana em pt-BR ("0 B", "1,4 MB").
  static String formatBytesPtBr(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      final kb = bytes / 1024;
      return '${kb.toStringAsFixed(1).replaceAll('.', ',')} KB';
    }
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
  }

  /// Calcula o ajuste seguro de ReplayGain (atenuação linear `0..1` e/ou
  /// reforço positivo em dB) respeitando o pico para evitar distorção.
  /// Sem tag correspondente ou em modo desligado, retorna `(1.0, 0.0, 0.0)`.
  static ({double volumeScale, double boostDb, double effectiveDb})
      computeReplayGainAdjustment({
    required ReplayGainMode mode,
    double? trackGainDb,
    double? trackPeak,
    double? albumGainDb,
    double? albumPeak,
    bool supportsPositiveBoost = true,
  }) {
    if (mode == ReplayGainMode.off) {
      return (volumeScale: 1.0, boostDb: 0.0, effectiveDb: 0.0);
    }

    final gainDb = mode == ReplayGainMode.album ? albumGainDb : trackGainDb;
    final peak = mode == ReplayGainMode.album ? albumPeak : trackPeak;
    if (gainDb == null || !gainDb.isFinite) {
      return (volumeScale: 1.0, boostDb: 0.0, effectiveDb: 0.0);
    }

    var linear = math.pow(10.0, gainDb / 20.0).toDouble();
    if (peak != null && peak.isFinite && peak > 0) {
      final maxLinear = 1.0 / peak;
      if (linear > maxLinear) {
        linear = maxLinear;
      }
    }

    final effectiveDb = 20.0 * math.log(linear.clamp(0.01, 10.0)) / math.ln10;
    if (linear <= 1.0) {
      return (
        volumeScale: linear.clamp(0.05, 1.0),
        boostDb: 0.0,
        effectiveDb: effectiveDb,
      );
    }

    if (supportsPositiveBoost) {
      final safeBoost = effectiveDb.clamp(0.0, 12.0);
      return (volumeScale: 1.0, boostDb: safeBoost, effectiveDb: safeBoost);
    }
    return (volumeScale: 1.0, boostDb: 0.0, effectiveDb: 0.0);
  }

  static String _artistKey(Track t) {
    final aa = t.albumArtist?.trim() ?? '';
    return normalizeForSearch(aa.isNotEmpty ? aa : t.artist.trim());
  }

  static int _compareTrackInAlbum(Track a, Track b) {
    final disc = (a.discNumber ?? 1).compareTo(b.discNumber ?? 1);
    if (disc != 0) return disc;
    final num = (a.trackNumber ?? 999999).compareTo(b.trackNumber ?? 999999);
    if (num != 0) return num;
    return normalizeForSearch(a.title).compareTo(normalizeForSearch(b.title));
  }

  static int _compareTrackInArtist(Track a, Track b) {
    final ya = a.year;
    final yb = b.year;
    if (ya != null && yb != null && ya != yb) return ya.compareTo(yb);
    if (ya != null && yb == null) return -1;
    if (ya == null && yb != null) return 1;
    final alb =
        normalizeForSearch(a.album).compareTo(normalizeForSearch(b.album));
    if (alb != 0) return alb;
    return _compareTrackInAlbum(a, b);
  }
}
