// Funções puras para limpeza de títulos online, escolha de artistas de
// recomendação e regra de rede ("Ouvir online só no Wi-Fi").

/// Resultado da verificação de permissão de rede para streaming online.
enum OnlineNetworkDecision {
  allowed,
  disabled,
  noInternet,
  wifiRequired,
}

abstract final class OnlineTitleCleaner {
  static final _noiseBrackets = RegExp(
    r'[\(\[\{]\s*(?:'
    r'official\s*(?:music\s*)?(?:video|audio|lyric(?:s)?(?:\s*video)?|visualizer|mv)|'
    r'lyric(?:s)?(?:\s*video)?|'
    r'audio(?:\s*only)?|'
    r'music\s*video|'
    r'full\s*(?:song|audio|hd)|'
    r'hd|hq|4k|uhd|mv|'
    r'remaster(?:ed)?(?:\s*\d{4})?|'
    r'explicit|clean\s*version|'
    r'visualizer|clipe\s*oficial|vídeo\s*oficial|áudio\s*oficial|letra'
    r')\s*[\)\]\}]',
    caseSensitive: false,
  );

  static final _trailingPipeNoise = RegExp(
    r'\s*\|\s*(?:official.*|lyric.*|audio.*|hd|4k|mv).*$',
    caseSensitive: false,
  );

  static final _authorNoise = RegExp(
    r'\s*(?:-\s*topic|vevo|official(?:\s*channel)?)\s*$',
    caseSensitive: false,
  );

  static final _multiSpace = RegExp(r'\s{2,}');

  /// Limpa título e artista vindos do YouTube/SoundCloud, removendo sufixos
  /// como `(Official Video)`, `[Lyrics]`, `- Topic` e separando `Artista - Título`.
  static ({String artist, String title}) clean({
    required String rawTitle,
    required String rawAuthor,
  }) {
    var author = rawAuthor
        .replaceAll(_authorNoise, '')
        .replaceAll(_multiSpace, ' ')
        .trim();
    if (author.isEmpty) author = rawAuthor.trim();

    var title = rawTitle
        .replaceAll(_noiseBrackets, '')
        .replaceAll(_trailingPipeNoise, '')
        .replaceAll(_multiSpace, ' ')
        .trim();

    // Remove separadores sobrando no fim (ex.: "Música - ").
    title = title.replaceAll(RegExp(r'[\s\-–—|]+$'), '').trim();

    // Se o título tiver "Artista - Música", separa de forma previsível.
    final dashMatch = RegExp(r'^(.+?)\s+[-–—]\s+(.+)$').firstMatch(title);
    if (dashMatch != null) {
      final left = dashMatch.group(1)!.trim();
      final right = dashMatch.group(2)!.trim();
      if (left.isNotEmpty && right.isNotEmpty && left.length <= 60) {
        author = left;
        title = right;
      }
    }

    if (title.isEmpty) title = rawTitle.trim();
    if (author.isEmpty) author = 'Artista desconhecido';
    return (artist: author, title: title);
  }

  /// Escolhe até [maxCount] artistas distintos para as seções "PORQUE VOCÊ OUVE",
  /// priorizando histórico dos últimos 30 dias, depois todo o período e por fim
  /// artistas com mais faixas locais.
  static List<String> pickRecommendationArtists({
    required List<String> recent30Days,
    required List<String> allTime,
    required List<String> mostTracks,
    int maxCount = 3,
  }) {
    final result = <String>[];
    final seen = <String>{};

    void addFrom(List<String> source) {
      for (final raw in source) {
        if (result.length >= maxCount) return;
        final name = raw.trim();
        if (name.isEmpty) continue;
        final lower = name.toLowerCase();
        if (lower == 'artista desconhecido' || lower == 'unknown artist') {
          continue;
        }
        if (seen.add(lower)) {
          result.add(name);
        }
      }
    }

    addFrom(recent30Days);
    addFrom(allTime);
    addFrom(mostTracks);
    return result;
  }

  /// Verifica se uma operação online pode prosseguir segundo as preferências
  /// do usuário e o estado atual da rede.
  static OnlineNetworkDecision evaluateNetwork({
    required bool onlineEnabled,
    required bool wifiOnly,
    required bool hasInternet,
    required bool isWifi,
  }) {
    if (!onlineEnabled) return OnlineNetworkDecision.disabled;
    if (!hasInternet) return OnlineNetworkDecision.noInternet;
    if (wifiOnly && !isWifi) return OnlineNetworkDecision.wifiRequired;
    return OnlineNetworkDecision.allowed;
  }
}
