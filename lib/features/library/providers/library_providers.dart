import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/mix_repository.dart';
import '../../../data/repositories/playlist_repository.dart';
import '../../../domain/models/library_models.dart';
import '../../../domain/models/playlist_mix.dart';
import '../../../domain/models/track.dart';
import '../../now_playing/providers/player_providers.dart';
import '../../settings/providers/settings_providers.dart';

final playlistRepositoryProvider = Provider<PlaylistRepository>(
  (ref) => PlaylistRepository(ref.watch(appDatabaseProvider)),
);

final mixRepositoryProvider = Provider<MixRepository>(
  (ref) => MixRepository(ref.watch(appDatabaseProvider)),
);

/// Configuração de Mix de uma playlist do usuário.
final playlistMixConfigProvider =
    StreamProvider.family<PlaylistMixConfig, int>((ref, playlistId) {
  return ref.watch(mixRepositoryProvider).watchConfig(playlistId);
});

/// Transições personalizadas de uma playlist do usuário.
final playlistTransitionsProvider =
    StreamProvider.family<Map<String, PlaylistTransition>, int>(
  (ref, playlistId) {
    return ref.watch(mixRepositoryProvider).watchTransitions(playlistId);
  },
);

/// Playlists criadas pelo usuário com contagem de faixas.
final userPlaylistsProvider = StreamProvider<List<PlaylistSummary>>((ref) {
  return ref.watch(playlistRepositoryProvider).watchUserPlaylists();
});

/// Faixas de uma playlist do usuário.
final userPlaylistTracksProvider =
    StreamProvider.family<List<Track>, int>((ref, playlistId) {
  return ref.watch(playlistRepositoryProvider).watchPlaylistTracks(playlistId);
});

/// Faixas de uma playlist automática.
final autoPlaylistTracksProvider =
    StreamProvider.family<List<Track>, AutoPlaylistKind>((ref, kind) {
  return ref.watch(playlistRepositoryProvider).watchAutoPlaylistTracks(kind);
});

/// Pastas de música adicionadas (Configurações > Biblioteca).
final musicFoldersProvider = StreamProvider<List<MusicFolderEntry>>((ref) {
  return ref.watch(trackRepositoryProvider).watchMusicFolders();
});

/// Filtro "Tudo" (`false`) vs "Só no aparelho" (`true`).
class LibraryLocalOnlyNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setLocalOnly(bool value) => state = value;
}

final libraryLocalOnlyProvider =
    NotifierProvider<LibraryLocalOnlyNotifier, bool>(
  LibraryLocalOnlyNotifier.new,
);

/// Efetivamente "só no aparelho" quando o filtro está ligado OU quando
/// "Ouvir online (aba Explorar)" está desligado nas configurações.
final effectiveLocalOnlyProvider = Provider<bool>((ref) {
  final onlineEnabled = ref.watch(
    playbackSettingsProvider.select((s) => s.onlineListeningEnabled),
  );
  if (!onlineEnabled) return true;
  return ref.watch(libraryLocalOnlyProvider);
});

/// Chaves (`youtube:<id>`, `soundcloud:<id>`) das faixas online favoritadas.
final favoriteOnlineKeysProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(trackRepositoryProvider).watchFavoriteOnlineKeys();
});

/// Contagens totais ("N artistas", "N faixas").
final libraryStatsProvider = StreamProvider<LibraryStats>((ref) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref
      .watch(trackRepositoryProvider)
      .watchLibraryStats(localOnly: localOnly);
});

/// Lista de artistas agrupados por `albumArtist` (com fallback) e contagem.
final artistsProvider = StreamProvider<List<ArtistSummary>>((ref) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref.watch(trackRepositoryProvider).watchArtists(localOnly: localOnly);
});

/// Álbuns de um artista específico — carregados sob demanda ao expandir.
final albumsByArtistProvider =
    StreamProvider.family<List<AlbumSummary>, String>((ref, artistGroup) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref
      .watch(trackRepositoryProvider)
      .watchAlbumsByArtist(artistGroup, localOnly: localOnly);
});

/// Faixas de um álbum específico.
final albumTracksProvider = StreamProvider.family<List<Track>,
    ({String artistGroup, String album})>((ref, key) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref.watch(trackRepositoryProvider).watchAlbumTracks(
        key.artistGroup,
        key.album,
        localOnly: localOnly,
      );
});

/// Faixas marcadas como favoritas.
final favoritesProvider = StreamProvider<List<Track>>((ref) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref
      .watch(trackRepositoryProvider)
      .watchFavorites(localOnly: localOnly);
});

/// Resultados da busca em seções (Artistas, Álbuns, Faixas).
final librarySearchProvider =
    FutureProvider.family<LibrarySearchResults, String>((ref, query) {
  final localOnly = ref.watch(effectiveLocalOnlyProvider);
  return ref
      .watch(trackRepositoryProvider)
      .searchLibrary(query, localOnly: localOnly);
});
