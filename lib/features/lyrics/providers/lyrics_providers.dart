import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/lyrics_repository.dart';
import '../../../domain/models/lyrics.dart';
import '../../../domain/models/track.dart';
import '../../now_playing/providers/player_providers.dart';
import '../../settings/providers/settings_providers.dart';

final lyricsRepositoryProvider = Provider<LyricsRepository>(
  (ref) => LyricsRepository(ref.watch(appDatabaseProvider)),
);

/// Carrega a letra da [track] seguindo a ordem de prioridade do repositório.
/// Só é observado pela `LyricsPage` quando a aba Letras está ativa.
final trackLyricsProvider =
    FutureProvider.family<TrackLyrics, Track>((ref, track) {
  final allowOnline = ref.watch(
    playbackSettingsProvider.select((s) => s.fetchLyricsOnline),
  );
  return ref
      .watch(lyricsRepositoryProvider)
      .getLyricsForTrack(track, allowOnline: allowOnline);
});
