// Modelos de domínio da tela Biografia (artista e álbum).

class ArtistBioData {
  const ArtistBioData({
    required this.artistName,
    this.bioText,
    this.translatedPt,
    this.tags = const [],
    this.listeners,
    this.playcount,
    this.similar = const [],
    this.imageUrl,
    this.source,
    this.sourceUrl,
  });

  final String artistName;
  final String? bioText;
  final String? translatedPt;
  final List<String> tags;
  final int? listeners;
  final int? playcount;

  /// Nomes de artistas parecidos (máximo 6).
  final List<String> similar;
  final String? imageUrl;

  /// Nome da fonte ("Last.fm" ou "Wikipedia").
  final String? source;

  /// URL da página de origem.
  final String? sourceUrl;

  bool get hasBio => bioText != null && bioText!.trim().isNotEmpty;
  bool get hasTranslation =>
      translatedPt != null && translatedPt!.trim().isNotEmpty;
}

class AlbumInfoData {
  const AlbumInfoData({
    required this.artistName,
    required this.albumName,
    this.summary,
    this.translatedPt,
    this.tags = const [],
    this.listeners,
    this.playcount,
    this.source,
    this.sourceUrl,
  });

  final String artistName;
  final String albumName;
  final String? summary;
  final String? translatedPt;
  final List<String> tags;
  final int? listeners;
  final int? playcount;
  final String? source;
  final String? sourceUrl;

  bool get hasSummary => summary != null && summary!.trim().isNotEmpty;
  bool get hasTranslation =>
      translatedPt != null && translatedPt!.trim().isNotEmpty;
}
