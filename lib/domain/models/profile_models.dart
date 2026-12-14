import 'library_models.dart';
import 'track.dart';

/// Períodos do seletor "Seus favoritos" na aba Perfil.
enum ProfilePeriod { week, month, year, allTime }

/// Calcula a data de corte (inclusive) para [period] a partir de [now].
/// Retorna `null` para [ProfilePeriod.allTime].
DateTime? profilePeriodCutoff(ProfilePeriod period, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  return switch (period) {
    ProfilePeriod.week => ref.subtract(const Duration(days: 7)),
    ProfilePeriod.month => ref.subtract(const Duration(days: 30)),
    ProfilePeriod.year => ref.subtract(const Duration(days: 365)),
    ProfilePeriod.allTime => null,
  };
}

/// Resumo geral do cabeçalho do Perfil (100% local).
class ProfileSummary {
  const ProfileSummary({
    this.totalPlays = 0,
    this.distinctArtists = 0,
    this.distinctAlbums = 0,
    this.distinctTracks = 0,
    this.likesCount = 0,
    this.firstPlayedAt,
    this.avgPerDay = 0,
  });

  final int totalPlays;
  final int distinctArtists;
  final int distinctAlbums;
  final int distinctTracks;
  final int likesCount;
  final DateTime? firstPlayedAt;
  final int avgPerDay;

  bool get hasPlays => totalPlays > 0 && firstPlayedAt != null;
}

/// Uma barra do gráfico "Sua escuta · últimos 12 meses".
class MonthlyPlays {
  const MonthlyPlays({
    required this.year,
    required this.month,
    required this.count,
    required this.isCurrentMonth,
  });

  final int year;
  final int month;
  final int count;
  final bool isCurrentMonth;
}

/// Item de Top Artistas no Perfil.
class TopArtistItem {
  const TopArtistItem({
    required this.name,
    required this.playCount,
    this.imageUrl,
  });

  final String name;
  final int playCount;
  final String? imageUrl;
}

/// Item de Top Álbuns no Perfil.
class TopAlbumItem {
  const TopAlbumItem({
    required this.albumSummary,
    required this.playCount,
  });

  final AlbumSummary albumSummary;
  final int playCount;
}

/// Item de Top Faixas no Perfil.
class TopTrackItem {
  const TopTrackItem({
    required this.track,
    required this.playCount,
  });

  final Track track;
  final int playCount;
}

/// Conjuntos Top 10 de um período.
class PeriodFavorites {
  const PeriodFavorites({
    this.artists = const [],
    this.albums = const [],
    this.tracks = const [],
  });

  final List<TopArtistItem> artists;
  final List<TopAlbumItem> albums;
  final List<TopTrackItem> tracks;

  bool get isEmpty => artists.isEmpty && albums.isEmpty && tracks.isEmpty;
}

/// Uma execução recente exibida em "Últimas faixas".
class RecentPlayItem {
  const RecentPlayItem({
    required this.eventId,
    required this.track,
    required this.playedAt,
  });

  final int eventId;
  final Track track;
  final DateTime playedAt;
}
