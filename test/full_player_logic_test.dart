import 'package:flutter_test/flutter_test.dart';
import 'package:prumo_mobile/core/l10n/app_strings.dart';
import 'package:prumo_mobile/domain/models/lyrics.dart';
import 'package:prumo_mobile/domain/models/playback_context.dart';
import 'package:prumo_mobile/domain/models/track.dart';

Track _makeTrack({
  String path = '/storage/emulated/0/Music/Banda/01_faixa.mp3',
  String title = 'Luuber Framtid',
  String artist = 'Lifelover',
  String source = 'local',
  String? pageUrl,
}) {
  return Track(
    id: 1,
    path: path,
    title: title,
    artist: artist,
    album: 'Dekadens',
    durationMs: 186000,
    codec: 'MP3',
    source: source,
    pageUrl: pageUrl,
  );
}

void main() {
  group('PlaybackContext', () {
    test('gera cabeçalhos corretos para todos os tipos e omite segunda linha vazia', () {
      const album = PlaybackContext.album('Dekadens');
      expect(album.headerLabel, AppStrings.playingFromAlbum);
      expect(album.subtitle, 'Dekadens');

      const playlist = PlaybackContext.playlist('Euphoric Bad Trip');
      expect(playlist.headerLabel, AppStrings.playingFromPlaylist);
      expect(playlist.subtitle, 'Euphoric Bad Trip');

      const emptyAlbum = PlaybackContext(
        type: PlaybackContextType.album,
        name: '   ',
      );
      expect(emptyAlbum.headerLabel, AppStrings.playingFromAlbum);
      expect(emptyAlbum.subtitle, isNull);

      const fav = PlaybackContext.favorites();
      expect(fav.headerLabel, AppStrings.playingFromFavorites);
      expect(fav.subtitle, isNull);

      const lib = PlaybackContext.library();
      expect(lib.headerLabel, AppStrings.playingFromLibrary);
      expect(lib.subtitle, isNull);
    });

    test('filas salvas antigas (sem contexto ou tipo desconhecido) carregam como Biblioteca', () {
      expect(
        PlaybackContext.fromStored(null, null),
        const PlaybackContext.library(),
      );
      expect(
        PlaybackContext.fromStored('', ''),
        const PlaybackContext.library(),
      );
      expect(
        PlaybackContext.fromStored('tipo_futuro_invalido', 'X'),
        const PlaybackContext(type: PlaybackContextType.library, name: 'X'),
      );
      expect(
        PlaybackContext.fromStored('playlist', 'Favoritas 2026'),
        const PlaybackContext.playlist('Favoritas 2026'),
      );
    });
  });

  group('FullPlayerRules.shouldShowPlaySpinner (Parte 0)', () {
    test('faixas LOCAIS nunca mostram spinner', () {
      expect(
        FullPlayerRules.shouldShowPlaySpinner(
          isOnlineTrack: false,
          isResolvingOnline: true,
          isBuffering: true,
          isPlaying: false,
        ),
        isFalse,
      );
      expect(
        FullPlayerRules.shouldShowPlaySpinner(
          isOnlineTrack: false,
          isResolvingOnline: false,
          isBuffering: true,
          isPlaying: true,
        ),
        isFalse,
      );
    });

    test('faixas ONLINE mostram spinner ao resolver ou fazer buffer e somem ao tocar', () {
      expect(
        FullPlayerRules.shouldShowPlaySpinner(
          isOnlineTrack: true,
          isResolvingOnline: true,
          isBuffering: false,
          isPlaying: false,
        ),
        isTrue,
      );
      expect(
        FullPlayerRules.shouldShowPlaySpinner(
          isOnlineTrack: true,
          isResolvingOnline: false,
          isBuffering: true,
          isPlaying: false,
        ),
        isTrue,
      );
      expect(
        FullPlayerRules.shouldShowPlaySpinner(
          isOnlineTrack: true,
          isResolvingOnline: false,
          isBuffering: false,
          isPlaying: true,
        ),
        isFalse,
      );
    });
  });

  group('FullPlayerRules.buildShareText', () {
    test('local envia apenas Título - Artista e nunca o caminho do arquivo', () {
      final track = _makeTrack(
        path: '/storage/emulated/0/Music/secreto.mp3',
        title: 'Deathminded',
        artist: 'Armagedda',
        source: 'local',
      );
      final text = FullPlayerRules.buildShareText(track);
      expect(text, 'Deathminded - Armagedda');
      expect(text, isNot(contains('/storage')));
      expect(text, isNot(contains('.mp3')));
    });

    test('online inclui URL https da página quando disponível', () {
      final track = _makeTrack(
        title: 'Deathminded',
        artist: 'Armagedda',
        source: 'youtube',
        pageUrl: 'https://www.youtube.com/watch?v=abc123',
      );
      expect(
        FullPlayerRules.buildShareText(track),
        'Deathminded - Armagedda\nhttps://www.youtube.com/watch?v=abc123',
      );
    });
  });

  group('FullPlayerRules.buildLyricPreview', () {
    test('recorta 4 linhas ao redor da linha ativa em letra sincronizada', () {
      final synced = [
        const LrcLine(timestamp: Duration(seconds: 1), text: 'Linha 1'),
        const LrcLine(timestamp: Duration(seconds: 5), text: 'Linha 2'),
        const LrcLine(timestamp: Duration(seconds: 10), text: 'Linha 3'),
        const LrcLine(timestamp: Duration(seconds: 15), text: 'Linha 4'),
        const LrcLine(timestamp: Duration(seconds: 20), text: 'Linha 5'),
        const LrcLine(timestamp: Duration(seconds: 25), text: 'Linha 6'),
      ];
      final res = FullPlayerRules.buildLyricPreview(
        syncedLines: synced,
        plainText: null,
        activeSyncedIndex: 2,
      );
      expect(res.lines, ['Linha 2', 'Linha 3', 'Linha 4', 'Linha 5']);
      expect(res.activeLocalIndex, 1);
    });

    test('usa primeiras 4 linhas em letra sem sincronização e vazio quando sem letra', () {
      final plain = FullPlayerRules.buildLyricPreview(
        syncedLines: const [],
        plainText: 'A\n\nB\nC\nD\nE',
        activeSyncedIndex: -1,
      );
      expect(plain.lines, ['A', 'B', 'C', 'D']);
      expect(plain.activeLocalIndex, -1);

      final empty = FullPlayerRules.buildLyricPreview(
        syncedLines: const [],
        plainText: '   ',
        activeSyncedIndex: -1,
      );
      expect(empty.lines, isEmpty);
    });
  });
}
