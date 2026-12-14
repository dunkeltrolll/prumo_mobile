import '../../domain/models/track.dart';

/// Grau de compatibilidade harmônica na Roda de Camelot.
enum CamelotCompatibility {
  /// Mesmo tom (ex.: 8A -> 8A).
  perfect,

  /// Adjacente na roda (±1 número ou relativa A <-> B; ex.: 8A -> 9A, 7A, 8B).
  harmonic,

  /// Salto de energia (+2 na roda; ex.: 8A -> 10A).
  energyBoost,

  /// Tons distantes ou desconhecidos.
  neutral,
}

/// Utilitário da Roda de Camelot (1A–12B) e ordenação harmônica para Mix de playlist.
abstract final class CamelotWheel {
  static final _camelotRegex = RegExp(r'^(1[0-2]|[1-9])([AB])$');
  static final _openKeyRegex = RegExp(r'^(1[0-2]|[1-9])([MD])$');

  /// Mapa de notação musical padrão (minúsculas sem espaços) para Camelot.
  static const Map<String, String> _keyToCamelot = {
    // Menores (A)
    'abm': '1A', 'g#m': '1A', 'abmin': '1A', 'g#min': '1A', 'abminor': '1A', 'g#minor': '1A',
    'ebm': '2A', 'd#m': '2A', 'ebmin': '2A', 'd#min': '2A', 'ebminor': '2A', 'd#minor': '2A',
    'bbm': '3A', 'a#m': '3A', 'bbmin': '3A', 'a#min': '3A', 'bbminor': '3A', 'a#minor': '3A',
    'fm': '4A', 'fmin': '4A', 'fminor': '4A',
    'cm': '5A', 'cmin': '5A', 'cminor': '5A',
    'gm': '6A', 'gmin': '6A', 'gminor': '6A',
    'dm': '7A', 'dmin': '7A', 'dminor': '7A',
    'am': '8A', 'amin': '8A', 'aminor': '8A',
    'em': '9A', 'emin': '9A', 'eminor': '9A',
    'bm': '10A', 'bmin': '10A', 'bminor': '10A',
    'f#m': '11A', 'gbm': '11A', 'f#min': '11A', 'gbmin': '11A', 'f#minor': '11A', 'gbminor': '11A',
    'c#m': '12A', 'dbm': '12A', 'c#min': '12A', 'dbmin': '12A', 'c#minor': '12A', 'dbminor': '12A',

    // Maiores (B)
    'b': '1B', 'bmaj': '1B', 'bmajor': '1B', 'cb': '1B',
    'f#': '2B', 'gb': '2B', 'f#maj': '2B', 'gbmaj': '2B', 'f#major': '2B', 'gbmajor': '2B',
    'db': '3B', 'c#': '3B', 'dbmaj': '3B', 'c#maj': '3B', 'dbmajor': '3B', 'c#major': '3B',
    'ab': '4B', 'g#': '4B', 'abmaj': '4B', 'g#maj': '4B', 'abmajor': '4B', 'g#major': '4B',
    'eb': '5B', 'd#': '5B', 'ebmaj': '5B', 'd#maj': '5B', 'ebmajor': '5B', 'd#major': '5B',
    'bb': '6B', 'a#': '6B', 'bbmaj': '6B', 'a#maj': '6B', 'bbmajor': '6B', 'a#major': '6B',
    'f': '7B', 'fmaj': '7B', 'fmajor': '7B',
    'c': '8B', 'cmaj': '8B', 'cmajor': '8B',
    'g': '9B', 'gmaj': '9B', 'gmajor': '9B',
    'd': '10B', 'dmaj': '10B', 'dmajor': '10B',
    'a': '11B', 'amaj': '11B', 'amajor': '11B',
    'e': '12B', 'emaj': '12B', 'emajor': '12B',
  };

  /// Converte qualquer representação comum de tom (ex.: `Am`, `F# minor`, `8A`, `1m`)
  /// para a notação canônica Camelot (`1A`..`12B`). Retorna `null` se inválido.
  static String? toCamelot(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final upper = trimmed.toUpperCase().replaceAll(RegExp(r'\s+'), '');
    // Já está em Camelot (ex.: 08A -> 8A).
    final strippedZero = upper.startsWith('0') && upper.length == 3
        ? upper.substring(1)
        : upper;
    if (_camelotRegex.hasMatch(strippedZero)) {
      return strippedZero;
    }

    // Open Key (ex.: 1m = 8A, 1d = 8B; deslocamento +7 mod 12).
    final openMatch = _openKeyRegex.firstMatch(strippedZero);
    if (openMatch != null) {
      final numVal = int.parse(openMatch.group(1)!);
      final letter = openMatch.group(2)! == 'M' ? 'A' : 'B';
      final camNum = ((numVal + 6) % 12) + 1;
      return '$camNum$letter';
    }

    // Notação musical padrão (com ♯/♭ convertidos para #/b).
    final normalized = trimmed
        .replaceAll('♯', '#')
        .replaceAll('♭', 'b')
        .replaceAll(RegExp(r'\s+'), '')
        .toLowerCase();
    return _keyToCamelot[normalized];
  }

  /// Extrai `(número 1..12, letra 'A'|'B')` de um código Camelot válido.
  static (int, String)? parseCamelot(String? key) {
    final cam = toCamelot(key);
    if (cam == null) return null;
    final match = _camelotRegex.firstMatch(cam);
    if (match == null) return null;
    return (int.parse(match.group(1)!), match.group(2)!);
  }

  /// Avalia compatibilidade harmônica entre dois tons.
  static CamelotCompatibility compatibility(String? keyA, String? keyB) {
    final a = parseCamelot(keyA);
    final b = parseCamelot(keyB);
    if (a == null || b == null) return CamelotCompatibility.neutral;

    final (numA, letA) = a;
    final (numB, letB) = b;

    if (numA == numB && letA == letB) return CamelotCompatibility.perfect;
    if (numA == numB && letA != letB) return CamelotCompatibility.harmonic;

    final dist = _circularDistance(numA, numB);
    if (letA == letB && dist == 1) return CamelotCompatibility.harmonic;
    if (letA == letB && dist == 2) return CamelotCompatibility.energyBoost;
    return CamelotCompatibility.neutral;
  }

  /// Pontuação combinada (0..100) de quão bem [from] mistura com [to].
  static int mixScore(Track from, Track to) {
    var score = 40;

    // Pontuação de BPM (até +40, decaimento suave por proximidade + meio-tempo / dobro).
    final bpmA = from.bpm;
    final bpmB = to.bpm;
    if (bpmA != null && bpmB != null && bpmA > 0 && bpmB > 0) {
      final ratioDirect = (bpmA - bpmB).abs() / bpmA;
      final ratioDouble = (bpmA * 2 - bpmB).abs() / (bpmA * 2);
      final ratioHalf = (bpmA / 2 - bpmB).abs() / (bpmA / 2);
      final bestRatio = [ratioDirect, ratioDouble, ratioHalf]
          .reduce((a, b) => a < b ? a : b);
      final bpmPoints = (40.0 * (1.0 - (bestRatio / 0.45))).round().clamp(-15, 40);
      score += bpmPoints;
    }

    // Pontuação harmônica Camelot (até +20).
    switch (compatibility(from.musicalKey, to.musicalKey)) {
      case CamelotCompatibility.perfect:
        score += 20;
      case CamelotCompatibility.harmonic:
        score += 16;
      case CamelotCompatibility.energyBoost:
        score += 8;
      case CamelotCompatibility.neutral:
        break;
    }

    return score.clamp(0, 100);
  }

  /// Reordena uma lista de faixas buscando transições suaves de BPM e Camelot.
  /// Mantém a primeira faixa como âncora quando ela tem BPM ou tom; caso contrário,
  /// começa pela faixa de menor BPM disponível para criar uma progressão natural.
  static List<Track> sortForMix(List<Track> tracks) {
    if (tracks.length <= 2) return List<Track>.of(tracks);

    final remaining = List<Track>.of(tracks);
    // Escolhe ponto inicial: menor BPM entre as faixas com BPM, ou índice 0.
    var startIdx = 0;
    double? lowestBpm;
    for (var i = 0; i < remaining.length; i++) {
      final b = remaining[i].bpm;
      if (b != null && b > 0 && (lowestBpm == null || b < lowestBpm)) {
        lowestBpm = b;
        startIdx = i;
      }
    }

    final ordered = <Track>[remaining.removeAt(startIdx)];
    while (remaining.isNotEmpty) {
      final current = ordered.last;
      var bestIdx = 0;
      var bestScore = -1;
      for (var i = 0; i < remaining.length; i++) {
        final s = mixScore(current, remaining[i]);
        if (s > bestScore) {
          bestScore = s;
          bestIdx = i;
        }
      }
      ordered.add(remaining.removeAt(bestIdx));
    }
    return ordered;
  }

  static int _circularDistance(int a, int b) {
    final diff = (a - b).abs();
    return diff <= 6 ? diff : 12 - diff;
  }
}
