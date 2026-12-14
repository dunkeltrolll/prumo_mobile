import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:prumo_mobile/data/audio/player_service.dart';
import 'package:prumo_mobile/data/audio/prumo_audio_handler.dart';
import 'package:prumo_mobile/domain/models/track.dart';

Track _track(
  int id,
  String title, {
  String? coverPath,
  bool isFavorite = false,
}) =>
    Track(
      id: id,
      path: '/music/$id.mp3',
      title: title,
      artist: 'Artista $id',
      album: 'Álbum $id',
      durationMs: 210000,
      codec: 'MP3',
      coverPath: coverPath,
      isFavorite: isFavorite,
    );

class _FakeDelegate implements MediaSessionDelegate {
  _FakeDelegate({
    required QueueSnapshot initialQueue,
  }) : _queue = initialQueue;

  QueueSnapshot _queue;
  final _queueCtrl = StreamController<QueueSnapshot>.broadcast();
  final _eventCtrl = StreamController<PlaybackEvent>.broadcast();
  final _playingCtrl = StreamController<bool>.broadcast();
  final _durationCtrl = StreamController<Duration?>.broadcast();

  @override
  bool isPlaying = false;
  @override
  ProcessingState processingState = ProcessingState.ready;
  @override
  Duration position = Duration.zero;
  @override
  Duration bufferedPosition = const Duration(seconds: 30);
  @override
  double speed = 1.0;
  @override
  Duration? duration = const Duration(seconds: 210);
  @override
  final String? defaultArtPath = '/cache/default_cover.png';

  final List<String> calls = [];

  @override
  QueueSnapshot get queue => _queue;
  @override
  Stream<QueueSnapshot> get queueStream => _queueCtrl.stream;
  @override
  Stream<PlaybackEvent> get playbackEventStream => _eventCtrl.stream;
  @override
  Stream<bool> get playingStream => _playingCtrl.stream;
  @override
  Stream<Duration?> get durationStream => _durationCtrl.stream;

  void emitQueue(QueueSnapshot next) {
    _queue = next;
    _queueCtrl.add(next);
  }

  void emitPlaying(bool value) {
    isPlaying = value;
    _playingCtrl.add(value);
  }

  @override
  Future<void> playFromMediaSession() async {
    calls.add('play');
    emitPlaying(true);
  }

  @override
  Future<void> pauseFromMediaSession() async {
    calls.add('pause');
    emitPlaying(false);
  }

  @override
  Future<void> stopFromMediaSession() async {
    calls.add('stop');
    isPlaying = false;
  }

  @override
  Future<void> seek(Duration pos) async {
    calls.add('seek:${pos.inSeconds}');
    position = pos;
  }

  @override
  Future<void> skipToNext() async => calls.add('next');

  @override
  Future<void> skipToPrevious() async => calls.add('previous');

  @override
  Future<void> playFromQueueIndex(int index) async => calls.add('index:$index');

  @override
  Future<void> toggleShuffle() async {
    calls.add('toggleShuffle');
    emitQueue(_queue.copyWith(shuffle: !_queue.shuffle));
  }

  @override
  Future<void> toggleCurrentFavorite() async {
    calls.add('toggleFavorite');
    final cur = _queue.currentTrack;
    if (cur == null) return;
    final updated = List<Track>.of(_queue.tracks);
    updated[_queue.currentIndex] = cur.copyWith(isFavorite: !cur.isFavorite);
    emitQueue(_queue.copyWith(tracks: updated));
  }

  Future<void> dispose() async {
    await _queueCtrl.close();
    await _eventCtrl.close();
    await _playingCtrl.close();
    await _durationCtrl.close();
  }
}

void main() {
  group('MediaSessionMapper', () {
    test('monta os 5 botões na ordem do alvo (sem Parar) com ícones dinâmicos e velocidade correta', () {
      final now = DateTime(2026, 12, 11, 8, 30);
      final playingState = MediaSessionMapper.buildPlaybackState(
        playing: true,
        processingState: ProcessingState.ready,
        position: const Duration(seconds: 42),
        bufferedPosition: const Duration(seconds: 90),
        speed: 1.0,
        queueIndex: 0,
        shuffleEnabled: true,
        isFavorite: true,
        updateTime: now,
      );

      expect(playingState.playing, isTrue);
      expect(playingState.speed, 1.0);
      expect(playingState.updatePosition, const Duration(seconds: 42));
      expect(playingState.bufferedPosition, const Duration(seconds: 90));
      expect(playingState.updateTime, now);
      expect(playingState.systemActions, contains(MediaAction.seek));
      expect(playingState.controls.length, 5);
      expect(
        playingState.controls.any((c) => c.action == MediaAction.stop),
        isFalse,
      );
      expect(
        playingState.controls[0].customAction?.name,
        MediaSessionMapper.actionToggleShuffle,
      );
      expect(
        playingState.controls[0].androidIcon,
        MediaSessionMapper.iconShuffleOn,
      );
      expect(playingState.controls[1].action, MediaAction.skipToPrevious);
      expect(playingState.controls[2].action, MediaAction.pause);
      expect(playingState.controls[3].action, MediaAction.skipToNext);
      expect(
        playingState.controls[4].customAction?.name,
        MediaSessionMapper.actionToggleFavorite,
      );
      expect(
        playingState.controls[4].androidIcon,
        MediaSessionMapper.iconFavoriteOn,
      );
      expect(playingState.androidCompactActionIndices, [1, 2, 3]);

      // Pausado + aleatório desligado + não favoritada: speed=0.0 e ícones off
      final pausedState = MediaSessionMapper.buildPlaybackState(
        playing: false,
        processingState: ProcessingState.ready,
        position: const Duration(seconds: 42),
        bufferedPosition: const Duration(seconds: 90),
        speed: 1.0,
        queueIndex: 0,
        shuffleEnabled: false,
        isFavorite: false,
      );
      expect(pausedState.speed, 0.0);
      expect(pausedState.controls[0].androidIcon, MediaSessionMapper.iconShuffleOff);
      expect(pausedState.controls[2].action, MediaAction.play);
      expect(pausedState.controls[4].androidIcon, MediaSessionMapper.iconFavoriteOff);
    });

    test('buildMediaItem usa capa da faixa ou fallback 512px padrão', () {
      final tWithCover = _track(1, 'Faixa 1', coverPath: '/covers/a.jpg');
      final item1 = MediaSessionMapper.buildMediaItem(
        tWithCover,
        defaultArtPath: '/cache/default.png',
      );
      expect(item1.title, 'Faixa 1');
      expect(item1.artUri, Uri.file('/covers/a.jpg'));

      final tNoCover = _track(2, 'Faixa 2');
      final item2 = MediaSessionMapper.buildMediaItem(
        tNoCover,
        defaultArtPath: '/cache/default.png',
      );
      expect(item2.artUri, Uri.file('/cache/default.png'));
    });
  });

  group('PrumoAudioHandler', () {
    test('comandos e customActions sem delegate anexado são ignorados sem exceção', () async {
      final handler = PrumoAudioHandler();
      expect(handler.isAttached, isFalse);

      await handler.play();
      await handler.pause();
      await handler.stop();
      await handler.seek(const Duration(seconds: 15));
      await handler.skipToNext();
      await handler.skipToPrevious();
      await handler.skipToQueueItem(0);
      await handler.customAction(MediaSessionMapper.actionToggleShuffle);
      await handler.customAction(MediaSessionMapper.actionToggleFavorite);
      await handler.onTaskRemoved();
      await handler.onNotificationDeleted();
    });

    test('ações personalizadas atualizam ícones na hora e sincronizam troca automática, onTaskRemoved e re-attach', () async {
      final t1 = _track(1, 'Faixa Um', coverPath: '/covers/1.jpg');
      final t2 = _track(2, 'Faixa Dois', coverPath: '/covers/2.jpg', isFavorite: true);
      final d1 = _FakeDelegate(
        initialQueue: QueueSnapshot(tracks: [t1, t2], currentIndex: 0),
      );

      final handler = PrumoAudioHandler();
      handler.attach(d1);

      expect(
        handler.playbackState.value.controls[0].androidIcon,
        MediaSessionMapper.iconShuffleOff,
      );
      expect(
        handler.playbackState.value.controls[4].androidIcon,
        MediaSessionMapper.iconFavoriteOff,
      );

      // Tocar em Aleatório e Favoritar pelo cartão
      await handler.customAction(MediaSessionMapper.actionToggleShuffle);
      await handler.customAction(MediaSessionMapper.actionToggleFavorite);
      await Future<void>.delayed(Duration.zero);

      expect(d1.calls, containsAll(['toggleShuffle', 'toggleFavorite']));
      expect(
        handler.playbackState.value.controls[0].androidIcon,
        MediaSessionMapper.iconShuffleOn,
      );
      expect(
        handler.playbackState.value.controls[4].androidIcon,
        MediaSessionMapper.iconFavoriteOn,
      );

      // Troca automática de faixa atualiza título, capa e favorito imediatamente
      d1.emitQueue(QueueSnapshot(tracks: [t1, t2], currentIndex: 1, shuffle: true));
      await Future<void>.delayed(Duration.zero);
      expect(handler.mediaItem.value?.title, 'Faixa Dois');
      expect(handler.mediaItem.value?.artUri, Uri.file('/covers/2.jpg'));
      expect(
        handler.playbackState.value.controls[4].androidIcon,
        MediaSessionMapper.iconFavoriteOn,
      );

      // onTaskRemoved NÃO para a música
      await handler.play();
      await handler.onTaskRemoved();
      expect(d1.isPlaying, isTrue);

      // onNotificationDeleted (deslizar pausado) chama stop() e emite idle
      await handler.onNotificationDeleted();
      expect(d1.calls.last, 'stop');
      expect(
        handler.playbackState.value.processingState,
        AudioProcessingState.idle,
      );

      // Re-attach após Restaurar backup
      handler.detach();
      final t3 = _track(3, 'Faixa Restaurada', coverPath: '/covers/3.jpg');
      final d2 = _FakeDelegate(
        initialQueue: QueueSnapshot(tracks: [t3], currentIndex: 0),
      );
      handler.attach(d2);
      expect(handler.mediaItem.value?.title, 'Faixa Restaurada');

      handler.detach();
      await d1.dispose();
      await d2.dispose();
    });
  });
}
