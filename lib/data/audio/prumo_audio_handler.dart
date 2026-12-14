import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/models/track.dart';
import 'player_service.dart';

/// Contrato fino que o `PlayerService` expõe para o [PrumoAudioHandler].
/// Mantém o `PlayerService` como único dono do `AudioPlayer`, fila e lógica.
abstract interface class MediaSessionDelegate {
  QueueSnapshot get queue;
  Stream<QueueSnapshot> get queueStream;
  Stream<PlaybackEvent> get playbackEventStream;
  Stream<bool> get playingStream;
  Stream<Duration?> get durationStream;

  bool get isPlaying;
  ProcessingState get processingState;
  Duration get position;
  Duration get bufferedPosition;
  double get speed;
  Duration? get duration;
  String? get defaultArtPath;

  Future<void> playFromMediaSession();
  Future<void> pauseFromMediaSession();
  Future<void> stopFromMediaSession();
  Future<void> seek(Duration position);
  Future<void> skipToNext();
  Future<void> skipToPrevious();
  Future<void> playFromQueueIndex(int index);
  Future<void> toggleShuffle();
  Future<void> toggleCurrentFavorite();
}

/// Funções puras de mapeamento para a sessão de mídia (100% testáveis).
abstract final class MediaSessionMapper {
  static const String actionToggleShuffle = 'prumo_toggle_shuffle';
  static const String actionToggleFavorite = 'prumo_toggle_favorite';

  static const String iconShuffleOff = 'drawable/ic_media_shuffle_off';
  static const String iconShuffleOn = 'drawable/ic_media_shuffle_on';
  static const String iconFavoriteOff = 'drawable/ic_media_favorite_off';
  static const String iconFavoriteOn = 'drawable/ic_media_favorite_on';

  static AudioProcessingState mapProcessingState(ProcessingState state) =>
      switch (state) {
        ProcessingState.idle => AudioProcessingState.idle,
        ProcessingState.loading => AudioProcessingState.loading,
        ProcessingState.buffering => AudioProcessingState.buffering,
        ProcessingState.ready => AudioProcessingState.ready,
        ProcessingState.completed => AudioProcessingState.completed,
      };

  static AudioServiceRepeatMode mapRepeatMode(PrumoRepeatMode mode) =>
      switch (mode) {
        PrumoRepeatMode.off => AudioServiceRepeatMode.none,
        PrumoRepeatMode.all => AudioServiceRepeatMode.all,
        PrumoRepeatMode.one => AudioServiceRepeatMode.one,
      };

  static MediaItem buildMediaItem(
    Track track, {
    String? defaultArtPath,
    Duration? overrideDuration,
  }) {
    final artPath = track.coverPath ?? defaultArtPath;
    final dur = (overrideDuration != null && overrideDuration > Duration.zero)
        ? overrideDuration
        : (track.durationMs > 0 ? track.duration : null);

    return MediaItem(
      id: '${track.id}_${track.path}',
      title: track.title,
      artist: track.artist,
      album: track.album,
      duration: dur,
      artUri: (artPath != null && artPath.isNotEmpty) ? Uri.file(artPath) : null,
    );
  }

  /// Monta o `PlaybackState` da Parte 3 com os 5 botões na ordem do alvo:
  /// `[Aleatório, Anterior, Play/Pausa, Próximo, Favoritar]` (sem botão Parar).
  ///
  /// - No Android 13–16 (SystemUI / One UI), `CustomAction[0]` ocupa o slot 1
  ///   (extrema esquerda), `Prev`/`Play-Pause`/`Next` ocupam os slots 2–4, e
  ///   `CustomAction[1]` ocupa o slot 5 (extrema direita).
  /// - No Android 12 e abaixo, `androidCompactActionIndices: [1, 2, 3]` destaca
  ///   `Anterior`, `Play/Pausa` e `Próximo`.
  /// - Informa `speed` (> 0 tocando, 0.0 pausado), posição, buffer, `updateTime`
  ///   e `MediaAction.seek` para a barra de progresso do sistema funcionar.
  static PlaybackState buildPlaybackState({
    required bool playing,
    required ProcessingState processingState,
    required Duration position,
    required Duration bufferedPosition,
    required double speed,
    required int? queueIndex,
    required bool shuffleEnabled,
    required bool isFavorite,
    PrumoRepeatMode repeatMode = PrumoRepeatMode.off,
    DateTime? updateTime,
  }) {
    final shuffleControl = MediaControl.custom(
      androidIcon: shuffleEnabled ? iconShuffleOn : iconShuffleOff,
      label: shuffleEnabled ? 'Desativar aleatório' : 'Ativar aleatório',
      name: actionToggleShuffle,
    );
    final favoriteControl = MediaControl.custom(
      androidIcon: isFavorite ? iconFavoriteOn : iconFavoriteOff,
      label: isFavorite ? 'Remover dos favoritos' : 'Favoritar',
      name: actionToggleFavorite,
    );

    final controls = <MediaControl>[
      shuffleControl,
      MediaControl.skipToPrevious,
      if (playing) MediaControl.pause else MediaControl.play,
      MediaControl.skipToNext,
      favoriteControl,
    ];

    final effectiveSpeed = playing ? (speed > 0 ? speed : 1.0) : 0.0;

    return PlaybackState(
      controls: controls,
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [1, 2, 3],
      processingState: mapProcessingState(processingState),
      playing: playing,
      updatePosition: position,
      bufferedPosition: bufferedPosition,
      speed: effectiveSpeed,
      queueIndex: queueIndex,
      shuffleMode: shuffleEnabled
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: mapRepeatMode(repeatMode),
      updateTime: updateTime ?? DateTime.now(),
    );
  }
}

/// Camada fina entre o `audio_service` (sessão de mídia / notificação Android)
/// e o `PlayerService`.
///
/// - Não possui estado próprio de reprodução nem `AudioPlayer`.
/// - Pode ser anexada/desanexada (`attach`/`detach`) com segurança durante
///   recarregamentos do app (como após "Restaurar backup").
/// - Comandos recebidos enquanto desanexada são ignorados sem exceção.
/// - Como não há botão "Parar", ao pausar o cartão fica dispensável deslizando
///   (`androidStopForegroundOnPause: true`); deslizar dispara `onNotificationDeleted`
///   -> `stop()`. Deslizar o app dos recentes tocando (`onTaskRemoved`) mantém
///   a música tocando normalmente.
class PrumoAudioHandler extends BaseAudioHandler {
  MediaSessionDelegate? _delegate;
  final List<StreamSubscription<dynamic>> _subs = [];
  MediaItem? _lastEmittedItem;
  bool _stoppedByUser = false;

  bool get isAttached => _delegate != null;

  /// Anexa um [MediaSessionDelegate] (`PlayerService`) e sincroniza
  /// imediatamente `queue`, `mediaItem` e `playbackState`.
  void attach(MediaSessionDelegate delegate) {
    detach();
    _delegate = delegate;
    _stoppedByUser = false;

    _subs.add(
      delegate.queueStream.listen((_) {
        _syncQueueAndMediaItem();
        _syncPlaybackState();
      }),
    );
    _subs.add(
      delegate.playbackEventStream.listen((_) {
        _stoppedByUser = false;
        _syncMediaItemDurationIfNeeded();
        _syncPlaybackState();
      }),
    );
    _subs.add(
      delegate.playingStream.listen((isPlaying) {
        if (isPlaying) _stoppedByUser = false;
        _syncPlaybackState();
      }),
    );
    _subs.add(
      delegate.durationStream.listen((_) {
        _syncMediaItemDurationIfNeeded();
      }),
    );

    _syncQueueAndMediaItem();
    _syncPlaybackState();
  }

  /// Desanexa o delegate atual (ex.: durante fechamento para restaurar backup).
  void detach() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    _subs.clear();
    _delegate = null;
  }

  void _syncQueueAndMediaItem() {
    final d = _delegate;
    if (d == null) return;

    final snapshot = d.queue;
    final items = <MediaItem>[
      for (var i = 0; i < snapshot.tracks.length; i++)
        MediaSessionMapper.buildMediaItem(
          snapshot.tracks[i],
          defaultArtPath: d.defaultArtPath,
          overrideDuration: i == snapshot.currentIndex ? d.duration : null,
        ),
    ];
    queue.add(items);

    final current = snapshot.currentTrack;
    if (current == null) {
      _lastEmittedItem = null;
      mediaItem.add(null);
      return;
    }

    final nextItem = items[snapshot.currentIndex];
    if (_lastEmittedItem != nextItem) {
      _lastEmittedItem = nextItem;
      mediaItem.add(nextItem);
    }
  }

  void _syncMediaItemDurationIfNeeded() {
    final d = _delegate;
    if (d == null) return;
    final current = d.queue.currentTrack;
    if (current == null) return;

    final nextItem = MediaSessionMapper.buildMediaItem(
      current,
      defaultArtPath: d.defaultArtPath,
      overrideDuration: d.duration,
    );
    if (_lastEmittedItem != nextItem) {
      _lastEmittedItem = nextItem;
      mediaItem.add(nextItem);
    }
  }

  void _syncPlaybackState() {
    final d = _delegate;
    if (d == null) return;

    final snapshot = d.queue;
    final current = snapshot.currentTrack;
    final playing = d.isPlaying;
    final procState = _stoppedByUser && !playing
        ? ProcessingState.idle
        : d.processingState;

    playbackState.add(
      MediaSessionMapper.buildPlaybackState(
        playing: playing,
        processingState: procState,
        position: d.position,
        bufferedPosition: d.bufferedPosition,
        speed: d.speed,
        queueIndex: current != null ? snapshot.currentIndex : null,
        shuffleEnabled: snapshot.shuffle,
        isFavorite: current?.isFavorite ?? false,
        repeatMode: snapshot.repeatMode,
      ),
    );
  }

  // --- Delegação de comandos (seguros quando desanexado) ---

  @override
  Future<void> play() async {
    final d = _delegate;
    if (d == null) return;
    _stoppedByUser = false;
    try {
      await d.playFromMediaSession();
    } catch (_) {}
  }

  @override
  Future<void> pause() async {
    final d = _delegate;
    if (d == null) return;
    try {
      await d.pauseFromMediaSession();
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    final d = _delegate;
    _stoppedByUser = true;
    if (d != null) {
      try {
        await d.stopFromMediaSession();
      } catch (_) {}
    }
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.idle,
        speed: 0.0,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    final d = _delegate;
    if (d == null) return;
    try {
      await d.seek(position);
    } catch (_) {}
  }

  @override
  Future<void> skipToNext() async {
    final d = _delegate;
    if (d == null) return;
    _stoppedByUser = false;
    try {
      await d.skipToNext();
    } catch (_) {}
  }

  @override
  Future<void> skipToPrevious() async {
    final d = _delegate;
    if (d == null) return;
    _stoppedByUser = false;
    try {
      await d.skipToPrevious();
    } catch (_) {}
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    final d = _delegate;
    if (d == null) return;
    _stoppedByUser = false;
    try {
      await d.playFromQueueIndex(index);
    } catch (_) {}
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final d = _delegate;
    if (d == null) return;
    final wantShuffle = shuffleMode != AudioServiceShuffleMode.none;
    if (d.queue.shuffle != wantShuffle) {
      try {
        await d.toggleShuffle();
      } catch (_) {}
    }
  }

  @override
  Future<dynamic> customAction(
    String name, [
    Map<String, dynamic>? extras,
  ]) async {
    final d = _delegate;
    if (d == null) return null;
    try {
      switch (name) {
        case MediaSessionMapper.actionToggleShuffle:
          await d.toggleShuffle();
        case MediaSessionMapper.actionToggleFavorite:
          await d.toggleCurrentFavorite();
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<void> fastForward() async {
    final d = _delegate;
    if (d == null) return;
    final dur = d.duration;
    var target = d.position + const Duration(seconds: 10);
    if (dur != null && target > dur) target = dur;
    await seek(target);
  }

  @override
  Future<void> rewind() async {
    final d = _delegate;
    if (d == null) return;
    var target = d.position - const Duration(seconds: 10);
    if (target < Duration.zero) target = Duration.zero;
    await seek(target);
  }

  /// Deslizar o app dos recentes tocando NÃO para a música.
  @override
  Future<void> onTaskRemoved() async {}

  /// Dispensar o cartão/notificação enquanto pausado chama `stop()`.
  @override
  Future<void> onNotificationDeleted() => stop();
}
