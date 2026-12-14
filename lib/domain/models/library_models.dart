import 'track.dart';

/// Resumo de um artista na lista principal da Biblioteca.
class ArtistSummary {
  const ArtistSummary({
    required this.name,
    required this.trackCount,
  });

  final String name;
  final int trackCount;
}

/// Resumo de um álbum sob um artista.
class AlbumSummary {
  const AlbumSummary({
    required this.artistGroup,
    required this.album,
    required this.trackCount,
    this.year,
    this.coverPath,
    this.dominantColor,
    required this.codec,
  });

  final String artistGroup;
  final String album;
  final int trackCount;
  final int? year;
  final String? coverPath;
  final int? dominantColor;
  final String codec;

  @override
  bool operator ==(Object other) =>
      other is AlbumSummary &&
      other.artistGroup == artistGroup &&
      other.album == album &&
      other.trackCount == trackCount &&
      other.year == year &&
      other.coverPath == coverPath &&
      other.dominantColor == dominantColor &&
      other.codec == codec;

  @override
  int get hashCode => Object.hash(
        artistGroup,
        album,
        trackCount,
        year,
        coverPath,
        dominantColor,
        codec,
      );
}

/// Totais exibidos no topo da lista de artistas ("89 artistas" / "1595 faixas").
class LibraryStats {
  const LibraryStats({
    this.artistCount = 0,
    this.trackCount = 0,
  });

  final int artistCount;
  final int trackCount;
}

/// Resultado da busca na Biblioteca, separado em seções.
class LibrarySearchResults {
  const LibrarySearchResults({
    this.artists = const [],
    this.albums = const [],
    this.tracks = const [],
  });

  final List<ArtistSummary> artists;
  final List<AlbumSummary> albums;
  final List<Track> tracks;

  bool get isEmpty => artists.isEmpty && albums.isEmpty && tracks.isEmpty;
}

/// Resumo de uma playlist do usuário.
class PlaylistSummary {
  const PlaylistSummary({
    required this.id,
    required this.name,
    required this.trackCount,
    this.description,
    this.coverPath,
  });

  final int id;
  final String name;
  final int trackCount;
  final String? description;
  final String? coverPath;

  PlaylistSummary copyWith({
    int? id,
    String? name,
    int? trackCount,
    String? description,
    bool clearDescription = false,
    String? coverPath,
    bool clearCoverPath = false,
  }) =>
      PlaylistSummary(
        id: id ?? this.id,
        name: name ?? this.name,
        trackCount: trackCount ?? this.trackCount,
        description:
            clearDescription ? null : (description ?? this.description),
        coverPath: clearCoverPath ? null : (coverPath ?? this.coverPath),
      );
}

/// Tipos de playlists automáticas (10-playlists.png).
enum AutoPlaylistKind {
  mostPlayed,
  mostPlayedMonth,
  recentlyPlayed,
  recentlyAdded,
  neverPlayed,
  favorites,
}

/// Pasta de música cadastrada em Configurações > Biblioteca.
class MusicFolderEntry {
  const MusicFolderEntry({
    required this.id,
    required this.path,
  });

  final int id;
  final String path;
}
