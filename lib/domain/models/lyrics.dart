// Modelos de domínio de letras (sincronizadas em LRC ou texto simples).

/// Uma linha de letra sincronizada (LRC).
/// Quando [text] está vazio, representa uma pausa instrumental.
class LrcLine {
  const LrcLine({
    required this.timestamp,
    required this.text,
  });

  final Duration timestamp;
  final String text;

  bool get isInstrumentalPause => text.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is LrcLine && other.timestamp == timestamp && other.text == text;

  @override
  int get hashCode => Object.hash(timestamp, text);
}

/// Resultado da busca de letra para uma faixa.
class TrackLyrics {
  const TrackLyrics({
    this.syncedLines = const [],
    this.plainText,
    this.source = 'none',
  });

  const TrackLyrics.empty()
      : syncedLines = const [],
        plainText = null,
        source = 'none';

  final List<LrcLine> syncedLines;
  final String? plainText;
  final String source;

  bool get hasSynced => syncedLines.isNotEmpty;
  bool get hasPlain => plainText != null && plainText!.trim().isNotEmpty;
  bool get isEmpty => !hasSynced && !hasPlain;
}
