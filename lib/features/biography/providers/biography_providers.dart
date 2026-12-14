import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/biography_repository.dart';
import '../../../data/translation/translation_service.dart';
import '../../../domain/models/biography.dart';
import '../../../domain/models/lastfm_settings.dart';
import '../../now_playing/providers/player_providers.dart';
import '../../settings/providers/settings_providers.dart';

final biographyRepositoryProvider = Provider<BiographyRepository>(
  (ref) => BiographyRepository(ref.watch(appDatabaseProvider)),
);

final translationServiceProvider = Provider<TranslationService>(
  (ref) => TranslationService(),
);

/// Carrega a biografia de um artista (cache 30d + Last.fm/Wikipedia/Deezer).
final artistBioProvider =
    FutureProvider.family<ArtistBioData, String>((ref, artistName) {
  final allowOnline = ref.watch(
    playbackSettingsProvider.select((s) => s.fetchBioOnline),
  );
  final apiKey = ref.watch(lastfmSettingsProvider.select((s) => s.apiKey));
  return ref.watch(biographyRepositoryProvider).getArtistBio(
        artistName,
        allowOnline: allowOnline,
        lastFmApiKey: apiKey,
      );
});

/// Carrega informações de um álbum (independente do artista).
final albumInfoProvider = FutureProvider.family<AlbumInfoData,
    ({String artistName, String albumName})>((ref, key) {
  final allowOnline = ref.watch(
    playbackSettingsProvider.select((s) => s.fetchBioOnline),
  );
  final apiKey = ref.watch(lastfmSettingsProvider.select((s) => s.apiKey));
  return ref.watch(biographyRepositoryProvider).getAlbumInfo(
        key.artistName,
        key.albumName,
        allowOnline: allowOnline,
        lastFmApiKey: apiKey,
      );
});

/// Carregamento preguiçoso da foto de um artista em "PARECIDOS".
final similarArtistImageProvider =
    FutureProvider.family<String?, String>((ref, artistName) {
  final allowOnline =
      ref.watch(playbackSettingsProvider.select((s) => s.fetchBioOnline));
  return ref
      .watch(biographyRepositoryProvider)
      .getArtistImageLazy(artistName, allowOnline: allowOnline);
});

/// Plays ("suas vezes") do artista (respeita Contagem exibida: local ou importada).
final artistLocalPlaysProvider =
    FutureProvider.family<int, String>((ref, artistName) {
  final useImported = ref.watch(
    lastfmSettingsProvider
        .select((s) => s.countSource == PlayCountSource.imported),
  );
  return ref
      .watch(trackRepositoryProvider)
      .getArtistTotalPlays(artistName, useImported: useImported);
});

/// Plays ("suas vezes") do álbum (respeita Contagem exibida: local ou importada).
final albumLocalPlaysProvider = FutureProvider.family<int,
    ({String artistName, String albumName})>((ref, key) {
  final useImported = ref.watch(
    lastfmSettingsProvider
        .select((s) => s.countSource == PlayCountSource.imported),
  );
  return ref.watch(trackRepositoryProvider).getAlbumTotalPlays(
        key.artistName,
        key.albumName,
        useImported: useImported,
      );
});

/// Capa local de um álbum do artista (para fundo desfocado quando não vem de um álbum).
final artistFallbackCoverProvider = FutureProvider.family<
    ({String? coverPath, int? dominantColor}), String>((ref, artistName) {
  return ref.watch(trackRepositoryProvider).getArtistCoverAndColor(artistName);
});

/// Verifica se um artista parecido existe na biblioteca local.
final libraryArtistMatchProvider =
    FutureProvider.family<String?, String>((ref, candidateName) {
  return ref.watch(trackRepositoryProvider).findLibraryArtistName(candidateName);
});
