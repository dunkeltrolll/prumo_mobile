// Divisão pura de textos longos em blocos para tradução no aparelho.

/// Divide [text] em blocos de no máximo [maxChars] caracteres, preservando
/// parágrafos (`\n\n`). Se um parágrafo individual ultrapassar [maxChars],
/// quebra em fronteiras de frase (`. `, `! `, `? `) ou espaços.
///
/// Retorna lista vazia se o texto estiver em branco.
List<String> splitTextIntoChunks(String text, {int maxChars = 900}) {
  final cleaned = text.replaceAll('\r\n', '\n').trim();
  if (cleaned.isEmpty) return const [];

  final paragraphs = cleaned
      .split(RegExp(r'\n+'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();

  final chunks = <String>[];
  final current = StringBuffer();

  void flushCurrent() {
    final s = current.toString().trim();
    if (s.isNotEmpty) chunks.add(s);
    current.clear();
  }

  for (final para in paragraphs) {
    if (para.length > maxChars) {
      flushCurrent();
      chunks.addAll(_splitLongParagraph(para, maxChars));
      continue;
    }

    final separatorLen = current.isEmpty ? 0 : 2; // '\n\n'
    if (current.length + separatorLen + para.length > maxChars) {
      flushCurrent();
    }
    if (current.isNotEmpty) current.write('\n\n');
    current.write(para);
  }

  flushCurrent();
  return chunks;
}

List<String> _splitLongParagraph(String paragraph, int maxChars) {
  final sentences = paragraph.split(RegExp(r'(?<=[.!?])\s+'));
  final result = <String>[];
  final buf = StringBuffer();

  void flush() {
    final s = buf.toString().trim();
    if (s.isNotEmpty) result.add(s);
    buf.clear();
  }

  for (final sentence in sentences) {
    if (sentence.length > maxChars) {
      flush();
      result.addAll(_splitByWords(sentence, maxChars));
      continue;
    }
    final sep = buf.isEmpty ? 0 : 1;
    if (buf.length + sep + sentence.length > maxChars) {
      flush();
    }
    if (buf.isNotEmpty) buf.write(' ');
    buf.write(sentence);
  }
  flush();
  return result;
}

List<String> _splitByWords(String text, int maxChars) {
  final words = text.split(RegExp(r'\s+'));
  final result = <String>[];
  final buf = StringBuffer();

  for (final word in words) {
    if (word.length > maxChars) {
      if (buf.isNotEmpty) {
        result.add(buf.toString().trim());
        buf.clear();
      }
      for (var i = 0; i < word.length; i += maxChars) {
        final end = (i + maxChars).clamp(0, word.length);
        result.add(word.substring(i, end));
      }
      continue;
    }
    final sep = buf.isEmpty ? 0 : 1;
    if (buf.length + sep + word.length > maxChars) {
      result.add(buf.toString().trim());
      buf.clear();
    }
    if (buf.isNotEmpty) buf.write(' ');
    buf.write(word);
  }
  if (buf.isNotEmpty) result.add(buf.toString().trim());
  return result;
}
