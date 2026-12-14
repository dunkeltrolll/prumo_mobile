import '../../domain/models/lyrics.dart';

/// Parser de letras no formato LRC.
///
/// Suporta:
/// - `[mm:ss.xx]`, `[mm:ss.xxx]`, `[mm:ss:xx]` e `[mm:ss]`.
/// - Múltiplos timestamps na mesma linha (ex.: `[00:12.00][01:05.50]Refrão`).
/// - Tag `[offset:+/-ms]` (em milissegundos; positivo adianta a letra).
/// - Linhas vazias após timestamp preservadas como pausa instrumental.
/// - Ignora tags de metadados (`[ar:...]`, `[ti:...]`, `[al:...]`, etc.).
abstract final class LrcParser {
  static final _timeTagRegex = RegExp(r'\[(\d{1,3}):(\d{2})(?:[.:](\d{1,3}))?\]');
  static final _offsetRegex = RegExp(r'^\[offset:\s*([+-]?\d+)\s*\]$', caseSensitive: false);

  /// Retorna `true` se o texto contiver ao menos uma marca de tempo LRC válida.
  static bool hasTimestamps(String raw) => _timeTagRegex.hasMatch(raw);

  /// Faz o parsing de uma string LRC em uma lista ordenada de [LrcLine].
  static List<LrcLine> parse(String raw) {
    if (raw.trim().isEmpty) return const [];

    var offsetMs = 0;
    final rawLines = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');

    // Primeira passagem rápida para capturar [offset:...] se existir.
    for (final line in rawLines) {
      final m = _offsetRegex.firstMatch(line.trim());
      if (m != null) {
        offsetMs = int.tryParse(m.group(1) ?? '') ?? 0;
        break;
      }
    }

    final parsed = <LrcLine>[];
    for (final line in rawLines) {
      final matches = _timeTagRegex.allMatches(line).toList();
      if (matches.isEmpty) continue;

      final text = line.replaceAll(_timeTagRegex, '').trim();
      for (final match in matches) {
        final minutes = int.parse(match.group(1)!);
        final seconds = int.parse(match.group(2)!);
        final fracRaw = match.group(3);
        var millis = 0;
        if (fracRaw != null) {
          if (fracRaw.length == 1) {
            millis = int.parse(fracRaw) * 100;
          } else if (fracRaw.length == 2) {
            millis = int.parse(fracRaw) * 10;
          } else {
            millis = int.parse(fracRaw.substring(0, 3));
          }
        }

        // Em LRC, offset positivo adianta a exibição da linha (subtrai do timestamp).
        final totalMs =
            ((minutes * 60 + seconds) * 1000 + millis - offsetMs).clamp(0, 1 << 30);
        parsed.add(
          LrcLine(
            timestamp: Duration(milliseconds: totalMs),
            text: text,
          ),
        );
      }
    }

    parsed.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return parsed;
  }

  /// Busca binária do índice da linha ativa para [position].
  /// Retorna `-1` se a posição ainda for anterior à primeira linha.
  static int activeLineIndex(List<LrcLine> lines, Duration position) {
    if (lines.isEmpty) return -1;
    if (position < lines.first.timestamp) return -1;

    var low = 0;
    var high = lines.length - 1;
    var result = 0;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (lines[mid].timestamp <= position) {
        result = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return result;
  }
}
