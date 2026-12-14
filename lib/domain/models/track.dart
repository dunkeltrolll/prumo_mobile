// Modelos de domínio do player e da biblioteca.

/// Modo de repetição da fila.
enum PrumoRepeatMode { off, all, one }

/// Faixa indexada na biblioteca.
class Track {
  const Track({
    required this.id,
    required this.path,
    required this.title,
    required this.artist,
    this.albumArtist,
    required this.album,
    this.year,
    this.trackNumber,
    this.discNumber,
    required this.durationMs,
    required this.codec,
    this.bitrate,
    this.sampleRate,
    this.rgTrackGainDb,
    this.rgTrackPeak,
    this.rgAlbumGainDb,
    this.rgAlbumPeak,
    this.bpm,
    this.musicalKey,
    this.coverPath,
    this.dominantColor,
    this.playCount = 0,
    this.lastfmPlayCount = 0,
    this.isFavorite = false,
    this.source = 'local',
    this.onlineId,
    this.pageUrl,
    this.thumbnailUrl,
    this.metadataEdited = false,
    this.addedAt,
  });

  final int id;
  final String path;
  final String title;
  final String artist;
  final String? albumArtist;
  final String album;
  final int? year;
  final int? trackNumber;
  final int? discNumber;
  final int durationMs;
  final String codec;

  /// Taxa de bits em kbps (quando disponível na tag).
  final int? bitrate;

  /// Taxa de amostragem em Hz (ex.: 44100, 48000), quando disponível na tag.
  final int? sampleRate;

  /// Tags ReplayGain lidas do arquivo (somente leitura; nulas se ausentes).
  final double? rgTrackGainDb;
  final double? rgTrackPeak;
  final double? rgAlbumGainDb;
  final double? rgAlbumPeak;

  /// Batidas por minuto (lido da tag `TBPM`/`BPM` ou editado/estimado para Mix).
  final double? bpm;

  /// Tom musical normalizado (ex.: `"8A"`, `"9B"` na roda de Camelot ou notação padrão).
  final String? musicalKey;
  final String? coverPath;

  /// Cor dominante da capa (ARGB 32-bit), extraída durante o escaneamento.
  final int? dominantColor;
  final int playCount;

  /// Contagem importada do Last.fm (nunca sobrescreve `playCount` local).
  final int lastfmPlayCount;
  final bool isFavorite;

  /// Origem da faixa: `'local'`, `'youtube'` ou `'soundcloud'`.
  final String source;

  /// Identificador na fonte online (ex.: videoId do YouTube ou trackId do SoundCloud).
  final String? onlineId;

  /// Endereço da página original da faixa online.
  final String? pageUrl;

  /// URL da miniatura/capa online.
  final String? thumbnailUrl;

  /// Verdadeiro quando o usuário editou as propriedades da faixa no app
  /// (impede que reescaneamentos sobrescrevam a edição).
  final bool metadataEdited;
  final DateTime? addedAt;

  Duration get duration => Duration(milliseconds: durationMs);
  bool get isLocal => source == 'local';
  bool get isOnline => !isLocal;

  /// Chave única para deduplicar faixas online (`youtube:<id>` / `soundcloud:<id>`).
  String? get onlineKey =>
      isOnline && onlineId != null && onlineId!.isNotEmpty
          ? '$source:$onlineId'
          : null;

  Track copyWith({
    int? id,
    String? path,
    String? title,
    String? artist,
    String? albumArtist,
    String? album,
    int? year,
    int? trackNumber,
    int? discNumber,
    int? durationMs,
    String? codec,
    int? bitrate,
    int? sampleRate,
    double? rgTrackGainDb,
    double? rgTrackPeak,
    double? rgAlbumGainDb,
    double? rgAlbumPeak,
    double? bpm,
    String? musicalKey,
    String? coverPath,
    int? dominantColor,
    int? playCount,
    int? lastfmPlayCount,
    bool? isFavorite,
    String? source,
    String? onlineId,
    String? pageUrl,
    String? thumbnailUrl,
    bool? metadataEdited,
    DateTime? addedAt,
  }) =>
      Track(
        id: id ?? this.id,
        path: path ?? this.path,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        albumArtist: albumArtist ?? this.albumArtist,
        album: album ?? this.album,
        year: year ?? this.year,
        trackNumber: trackNumber ?? this.trackNumber,
        discNumber: discNumber ?? this.discNumber,
        durationMs: durationMs ?? this.durationMs,
        codec: codec ?? this.codec,
        bitrate: bitrate ?? this.bitrate,
        sampleRate: sampleRate ?? this.sampleRate,
        rgTrackGainDb: rgTrackGainDb ?? this.rgTrackGainDb,
        rgTrackPeak: rgTrackPeak ?? this.rgTrackPeak,
        rgAlbumGainDb: rgAlbumGainDb ?? this.rgAlbumGainDb,
        rgAlbumPeak: rgAlbumPeak ?? this.rgAlbumPeak,
        bpm: bpm ?? this.bpm,
        musicalKey: musicalKey ?? this.musicalKey,
        coverPath: coverPath ?? this.coverPath,
        dominantColor: dominantColor ?? this.dominantColor,
        playCount: playCount ?? this.playCount,
        lastfmPlayCount: lastfmPlayCount ?? this.lastfmPlayCount,
        isFavorite: isFavorite ?? this.isFavorite,
        source: source ?? this.source,
        onlineId: onlineId ?? this.onlineId,
        pageUrl: pageUrl ?? this.pageUrl,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        metadataEdited: metadataEdited ?? this.metadataEdited,
        addedAt: addedAt ?? this.addedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is Track &&
      other.id == id &&
      other.path == path &&
      other.title == title &&
      other.artist == artist &&
      other.albumArtist == albumArtist &&
      other.album == album &&
      other.year == year &&
      other.trackNumber == trackNumber &&
      other.discNumber == discNumber &&
      other.durationMs == durationMs &&
      other.codec == codec &&
      other.bitrate == bitrate &&
      other.sampleRate == sampleRate &&
      other.rgTrackGainDb == rgTrackGainDb &&
      other.rgTrackPeak == rgTrackPeak &&
      other.rgAlbumGainDb == rgAlbumGainDb &&
      other.rgAlbumPeak == rgAlbumPeak &&
      other.coverPath == coverPath &&
      other.dominantColor == dominantColor &&
      other.playCount == playCount &&
      other.lastfmPlayCount == lastfmPlayCount &&
      other.isFavorite == isFavorite &&
      other.source == source &&
      other.onlineId == onlineId &&
      other.pageUrl == pageUrl &&
      other.thumbnailUrl == thumbnailUrl &&
      other.metadataEdited == metadataEdited;

  @override
  int get hashCode => Object.hash(
        id,
        path,
        title,
        artist,
        albumArtist,
        album,
        year,
        trackNumber,
        discNumber,
        durationMs,
        codec,
        bitrate,
        sampleRate,
        coverPath,
        dominantColor,
        playCount,
        lastfmPlayCount,
        isFavorite,
        source,
        metadataEdited,
      );
}
