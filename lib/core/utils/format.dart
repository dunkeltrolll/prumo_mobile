// Funções de formatação de tempo, contagens e normalização para busca/ordenação.

/// Formata uma duração como `m:ss` (ou `h:mm:ss` se >= 1 hora).
String formatDuration(Duration d) {
  final totalSeconds = d.inSeconds.clamp(0, 86400 * 10);
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  final ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    final mm = minutes.toString().padLeft(2, '0');
    return '$hours:$mm:$ss';
  }
  return '$minutes:$ss';
}

/// Rótulo do chip de execuções ("0 plays", "1 play", "2 plays").
String formatPlayCount(int count) => count == 1 ? '1 play' : '$count plays';

/// Rótulo de contagem de faixas ("1 faixa", "14 faixas").
String formatTrackCount(int count) => count == 1 ? '1 faixa' : '$count faixas';

/// Rótulo de contagem de artistas ("1 artista", "89 artistas").
String formatArtistCount(int count) =>
    count == 1 ? '1 artista' : '$count artistas';

/// Subtítulo de um álbum na lista de artistas: `ano · N faixas`
/// (omite o ano quando nulo; usa singular "1 faixa").
String formatAlbumSubtitle(int? year, int trackCount) {
  final tracksLabel = formatTrackCount(trackCount);
  if (year != null && year > 0) {
    return '$year · $tracksLabel';
  }
  return tracksLabel;
}

/// Formata um inteiro com separador de milhar em pt-BR (ex.: 4274 -> "4.274").
String formatIntPtBr(int value) {
  final neg = value < 0;
  final digits = value.abs().toString();
  final sb = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) sb.write('.');
    sb.write(digits[i]);
  }
  return neg ? '-$sb' : '$sb';
}

/// Rótulo de curtidas com singular/plural ("1 curtida", "2 curtidas").
String formatLikeCount(int count) =>
    count == 1 ? '1 curtida' : '${formatIntPtBr(count)} curtidas';

/// Formata tempo relativo em pt-BR ("agora", "há 5 min", "há 2 h", "ontem", "há 3 dias").
String formatRelativeTimePtBr(DateTime date, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final diff = ref.difference(date);
  if (diff.inSeconds < 60) return 'agora';
  if (diff.inMinutes < 60) return 'há ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'há ${diff.inHours} h';
  if (diff.inDays == 1) return 'ontem';
  if (diff.inDays < 30) return 'há ${diff.inDays} dias';
  final months = (diff.inDays / 30).floor();
  if (months == 1) return 'há 1 mês';
  if (months < 12) return 'há $months meses';
  final years = (diff.inDays / 365).floor();
  return years == 1 ? 'há 1 ano' : 'há $years anos';
}

/// Nome do mês em pt-BR (1..12) em minúsculas ("janeiro", "outubro"...).
String monthNamePtBr(int month) {
  const names = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];
  return names[(month - 1).clamp(0, 11)];
}

/// Abreviação do mês em pt-BR (1..12) em minúsculas ("jan", "fev"...).
String monthShortPtBr(int month) {
  const names = [
    'jan',
    'fev',
    'mar',
    'abr',
    'mai',
    'jun',
    'jul',
    'ago',
    'set',
    'out',
    'nov',
    'dez',
  ];
  return names[(month - 1).clamp(0, 11)];
}

/// Separa o aviso legal CC BY-SA do Last.fm (quando presente no fim do texto)
/// e retorna os parágrafos do corpo + flag indicando se o aviso existia.
({List<String> paragraphs, bool hasCcNotice}) splitBioParagraphsAndCc(
  String rawText,
) {
  final ccPattern = RegExp(
    r'User-contributed text is available under the Creative Commons By-SA License[^.\n]*\.?',
    caseSensitive: false,
  );
  final hasCc = ccPattern.hasMatch(rawText);
  final withoutCc = rawText.replaceAll(ccPattern, '').trim();
  final paragraphs = withoutCc
      .split(RegExp(r'\n+'))
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  return (paragraphs: paragraphs, hasCcNotice: hasCc);
}

/// Formata números grandes em pt-BR como nas capturas da Biografia:
/// ex.: 265 -> "265", 11400 -> "11 mil", 848200 -> "848 mil", 5430000 -> "5,4 mi".
String formatCompactPtBr(int? value) {
  if (value == null) return '—';
  if (value >= 1000000000) {
    return '${_oneDecimal(value / 1000000000)} bi';
  }
  if (value >= 1000000) {
    return '${_oneDecimal(value / 1000000)} mi';
  }
  if (value >= 10000) {
    return '${(value / 1000).round()} mil';
  }
  if (value >= 1000) {
    return '${_oneDecimal(value / 1000)} mil';
  }
  return '$value';
}

String _oneDecimal(double v) {
  final rounded = (v * 10).round() / 10;
  if (rounded == rounded.roundToDouble()) {
    return '${rounded.round()}';
  }
  return rounded.toStringAsFixed(1).replaceAll('.', ',');
}

/// Limpa HTML e o rodapé padrão "Read more on Last.fm" de textos vindos do Last.fm.
String cleanLastFmText(String raw) {
  var text = raw;
  // Remove link/trecho final "Read more on Last.fm" (em inglês ou português).
  text = text.replaceAll(
    RegExp(
      r'<a\s+href="[^"]*last\.fm[^"]*">.*?</a>\.?',
      caseSensitive: false,
      dotAll: true,
    ),
    '',
  );
  text = text.replaceAll(
    RegExp(
      r'(Read more on Last\.fm|Leia mais no Last\.fm).*$',
      caseSensitive: false,
      dotAll: true,
    ),
    '',
  );
  // Converte quebras HTML em quebras de linha e remove demais tags.
  text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  text = text.replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n');
  text = text.replaceAll(RegExp(r'<[^>]+>'), '');
  text = text
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&nbsp;', ' ');
  // Remove excesso de linhas em branco.
  text = text.replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return text;
}

/// Normaliza texto para ordenação e busca sem diferenciar maiúsculas nem acentos.
String normalizeForSearch(String input) {
  final lower = input.toLowerCase();
  final sb = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    sb.write(_diacriticsMap[ch] ?? ch);
  }
  return sb.toString();
}

const _diacriticsMap = <String, String>{
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', 'ā': 'a',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i',
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', 'ō': 'o',
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u',
  'ç': 'c', 'ñ': 'n', 'ý': 'y', 'ÿ': 'y', 'ß': 'ss', 'æ': 'ae', 'œ': 'oe',
};
