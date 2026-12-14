import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/logging/problem_log_service.dart';
import '../../core/utils/camelot_wheel.dart';
import '../../core/utils/playback_rules.dart';
import '../../domain/models/equalizer_settings.dart';
import '../../domain/models/playback_context.dart';
import '../../domain/models/playback_settings.dart';
import '../../domain/models/playlist_mix.dart';
import '../../domain/models/track.dart';
import '../lastfm/lastfm_service.dart';
import '../online/online_media_service.dart';
import '../online/online_source.dart';
import '../platform/audio_analyzer_channel.dart';
import '../platform/equalizer_channel.dart';
import '../platform/system_channel.dart';
import '../repositories/settings_repository.dart';
import '../repositories/track_repository.dart';
import 'media_artwork_helper.dart';
import 'prumo_audio_handler.dart';

/// Estado imutável do timer para dormir.
class SleepTimerState {
  const SleepTimerState({
    this.endsAt,
    this.endOfTrack = false,
    this.selectedMinutes,
    this.fadingOut = false,
    this.remaining,
  });

  /// Horário absoluto em que a reprodução será pausada (modo por minutos).
  final DateTime? endsAt;

  /// Se `true`, pausa ao terminar a faixa atual sem avançar.
  final bool endOfTrack;

  /// Opção de minutos escolhida (15/30/45/60) para destacar o chip ativo.
  final int? selectedMinutes;

  /// `true` durante a redução gradual de volume nos segundos finais.
  final bool fadingOut;

  /// Tempo restante calculado no instante da emissão (fonte única de verdade
  /// para o Menu e para a pílula da tela Tocando).
  final Duration? remaining;

  bool get isActive => endsAt != null || endOfTrack;

  int? get remainingSeconds =>
      remaining == null ? null : (remaining!.inMilliseconds / 1000).ceil();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SleepTimerState &&
          endsAt == other.endsAt &&
          endOfTrack == other.endOfTrack &&
          selectedMinutes == other.selectedMinutes &&
          fadingOut == other.fadingOut &&
          remainingSeconds == other.remainingSeconds;

  @override
  int get hashCode => Object.hash(
        endsAt,
        endOfTrack,
        selectedMinutes,
        fadingOut,
        remainingSeconds,
      );
}

/// Estado imutável da fila de reprodução.
class QueueSnapshot {
  const QueueSnapshot({
    this.tracks = const [],
    this.currentIndex = -1,
    this.shuffle = false,
    this.repeatMode = PrumoRepeatMode.off,
    this.context = const PlaybackContext.library(),
  });

  final List<Track> tracks;
  final int currentIndex;
  final bool shuffle;
  final PrumoRepeatMode repeatMode;
  final PlaybackContext context;

  Track? get currentTrack =>
      currentIndex >= 0 && currentIndex < tracks.length
          ? tracks[currentIndex]
          : null;

  /// Faixas que vêm depois da faixa atual na fila.
  List<Track> get upNext =>
      currentIndex >= 0 && currentIndex + 1 < tracks.length
          ? tracks.sublist(currentIndex + 1)
          : const [];

  bool get isEmpty => tracks.isEmpty;

  QueueSnapshot copyWith({
    List<Track>? tracks,
    int? currentIndex,
    bool? shuffle,
    PrumoRepeatMode? repeatMode,
    PlaybackContext? context,
  }) =>
      QueueSnapshot(
        tracks: tracks ?? this.tracks,
        currentIndex: currentIndex ?? this.currentIndex,
        shuffle: shuffle ?? this.shuffle,
        repeatMode: repeatMode ?? this.repeatMode,
        context: context ?? this.context,
      );
}

/// Serviço central de reprodução de áudio.
///
/// Responsabilidades:
/// - Reprodução via `just_audio` e sessão de mídia via `PrumoAudioHandler` (`audio_service`).
/// - Foco de áudio e pausa ao desconectar fones (`audio_session`).
/// - Contagem de plays após 60 segundos efetivos de reprodução na mesma faixa.
/// - Persistência da fila, faixa atual e posição em `SharedPreferences`.
class PlayerService implements MediaSessionDelegate {
  PlayerService({
    required this._trackRepo,
    required this._prefs,
    SettingsRepository? settingsRepo,
    this._lastfm,
    this._onlineMedia,
  }) : _settingsRepo = settingsRepo ?? SettingsRepository(_prefs);

  final TrackRepository _trackRepo;
  final SharedPreferences _prefs;
  final SettingsRepository _settingsRepo;
  final LastfmService? _lastfm;
  final OnlineMediaService? _onlineMedia;
  final AudioPlayer _deckA = AudioPlayer(
    handleInterruptions: false,
    handleAudioSessionActivation: true,
  );
  AudioPlayer? _deckB;
  bool _usingDeckB = false;

  AudioPlayer get _player => (_usingDeckB && _deckB != null) ? _deckB! : _deckA;

  AudioPlayer _ensureDeckB() {
    return _deckB ??= AudioPlayer(
      handleInterruptions: false,
      handleAudioSessionActivation: false,
    );
  }

  AudioPlayer get _standbyPlayer => _usingDeckB ? _deckA : _ensureDeckB();

  // Relays transparentes do deck ativo (mantêm UI e PrumoAudioHandler sempre sincronizados).
  final _playingRelay = StreamController<bool>.broadcast();
  final _positionRelay = StreamController<Duration>.broadcast();
  final _durationRelay = StreamController<Duration?>.broadcast();
  final _playbackEventRelay = StreamController<PlaybackEvent>.broadcast();
  final _processingStateRelay = StreamController<ProcessingState>.broadcast();
  final List<StreamSubscription<dynamic>> _activeDeckSubs = [];

  // Estado do motor Dual-Deck de Mix de Playlist.
  ActiveMixSession? _mixSession;
  final _mixActiveController = StreamController<bool>.broadcast();
  final _crossfadingController = StreamController<bool>.broadcast();
  bool _isCrossfading = false;
  Timer? _mixWatchTimer;
  Timer? _crossfadeTimer;
  int? _mixPreloadedIndex;
  bool _mixPreloading = false;
  int _mixPreloadEpoch = 0;
  double _mixOutGain = 1.0;
  double _mixInGain = 0.0;
  DateTime? _crossfadeStartedAt;
  Duration _crossfadePausedElapsed = Duration.zero;
  PlaylistTransition? _activeTransition;
  int? _crossfadeTargetIndex;

  // Estado de foco de áudio, equalizador, ReplayGain, online e capa padrão.
  bool _pausedByFocusLoss = false;
  bool _isDucked = false;
  double _fadeMultiplier = 1.0;
  double _rgVolumeScale = 1.0;
  bool _gaplessMuted = false;
  Timer? _gaplessTimer;
  int? _audioSessionId;
  EqualizerSettings _eqSettingsCache = const EqualizerSettings();
  EqualizerEngineStatus _eqStatus = const EqualizerEngineStatus();
  final _eqStatusController =
      StreamController<EqualizerEngineStatus>.broadcast();
  String? _defaultArtPath;

  // Modo fila mista/online (resolve URLs sob demanda sem quebrar fila local).
  bool _singleTrackMode = false;
  bool _needsOnlineResolveOnPlay = false;
  bool _isResolvingOnline = false;
  bool _onlineRetryUsed = false;
  int _consecutiveOnlineFailures = 0;
  Duration _pendingRestorePosition = Duration.zero;
  int _loadEpoch = 0;

  /// Limite máximo de pulos automáticos seguidos quando faixas online falham.
  static const int maxConsecutiveOnlineSkips = 3;

  /// Regra pura para decidir se o player deve pular automaticamente após falha online.
  static bool shouldAutoSkipAfterOnlineError({
    required int consecutiveFailures,
    required bool hasNextTrack,
    required bool isRetry,
  }) {
    if (isRetry || !hasNextTrack) return false;
    return consecutiveFailures < maxConsecutiveOnlineSkips;
  }
  final _resolvingOnlineController = StreamController<bool>.broadcast();
  final _messageController = StreamController<String>.broadcast();

  final _queueController = StreamController<QueueSnapshot>.broadcast();
  QueueSnapshot _queue = const QueueSnapshot();

  // Timer para dormir.
  final _sleepTimerController = StreamController<SleepTimerState>.broadcast();
  final _sleepTimerFinishedController = StreamController<void>.broadcast();
  SleepTimerState _sleepTimer = const SleepTimerState();
  Timer? _fadeTimer;
  bool _userInitiatedNav = false;
  int _lastObservedPosMs = 0;

  // Controle de contagem de plays (configurável em segundos ou porcentagem).
  Timer? _playClock;
  int _activeTrackId = -1;
  int _playedMsForTrack = 0;
  bool _playCountedForTrack = false;
  bool _nowPlayingSentForTrack = false;
  DateTime _trackStartedAt = DateTime.now();
  int _ticksSincePersist = 0;

  static const _fadeOutDuration = Duration(seconds: 8);
  static const _kQueueIds = 'player.queue_ids';
  static const _kQueueOnlineMap = 'player.queue_online_map';
  static const _kIndex = 'player.index';
  static const _kPositionMs = 'player.position_ms';
  static const _kShuffle = 'player.shuffle';
  static const _kRepeat = 'player.repeat';
  static const _kContextType = 'player.context_type';
  static const _kContextName = 'player.context_name';

  final List<StreamSubscription<dynamic>> _subs = [];
  bool _initialized = false;

  @override
  QueueSnapshot get queue => _queue;
  @override
  Stream<QueueSnapshot> get queueStream => _queueController.stream;

  SleepTimerState get sleepTimer => _sleepTimer;
  Stream<SleepTimerState> get sleepTimerStream => _sleepTimerController.stream;
  Stream<void> get sleepTimerFinishedStream =>
      _sleepTimerFinishedController.stream;

  EqualizerEngineStatus get equalizerStatus => _eqStatus;
  Stream<EqualizerEngineStatus> get equalizerStatusStream =>
      _eqStatusController.stream;

  bool get isResolvingOnline => _isResolvingOnline;
  Stream<bool> get resolvingOnlineStream => _resolvingOnlineController.stream;
  Stream<String> get messageStream => _messageController.stream;

  ActiveMixSession? get activeMixSession => _mixSession;
  bool get isMixActive => _mixSession != null && _mixSession!.config.enabled;
  bool get _isAutoMixEverywhere =>
      !isMixActive && _settingsRepo.loadPlayback().autoMixEverywhere;
  bool get _isDualDeckActive =>
      isMixActive ||
      _settingsRepo.loadPlayback().autoMixEverywhere ||
      _settingsRepo.loadPlayback().crossfadeSeconds > 0;
  int get _activeEqSlot => _usingDeckB ? 1 : 0;
  int get _standbyEqSlot => _usingDeckB ? 0 : 1;
  int _dspTickCounter = 0;
  Track? _crossfadeFromTrack;
  Track? _crossfadeToTrack;
  Stream<bool> get mixActiveStream => _mixActiveController.stream;
  bool get isCrossfading => _isCrossfading;
  Stream<bool> get isCrossfadingStream => _crossfadingController.stream;

  @override
  Stream<bool> get playingStream => _playingRelay.stream;
  @override
  bool get isPlaying => _player.playing;

  bool get isBuffering =>
      _player.processingState == ProcessingState.loading ||
      _player.processingState == ProcessingState.buffering;
  Stream<bool> get bufferingStream => _processingStateRelay.stream
      .map(
        (s) => s == ProcessingState.loading || s == ProcessingState.buffering,
      )
      .distinct();

  Stream<Duration> get positionStream => _positionRelay.stream;
  @override
  Duration get position => _player.position;

  @override
  Stream<Duration?> get durationStream => _durationRelay.stream;
  @override
  Duration? get duration => _player.duration;

  @override
  Stream<PlaybackEvent> get playbackEventStream => _playbackEventRelay.stream;
  @override
  ProcessingState get processingState => _player.processingState;
  @override
  Duration get bufferedPosition => _player.bufferedPosition;
  double _playbackSpeed = 1.0;
  double get playbackSpeed => _playbackSpeed;

  /// Altera a velocidade de reprodução (0.5x a 2.0x) preservando o tom.
  Future<void> setPlaybackSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0).toDouble();
    _playbackSpeed = clamped;
    try {
      await _player.setSpeed(clamped);
    } catch (_) {}
  }

  @override
  double get speed => _player.speed;
  @override
  String? get defaultArtPath => _defaultArtPath;

  @override
  Future<void> playFromMediaSession() async {
    if (!isPlaying) {
      await togglePlayPause();
    }
  }

  @override
  Future<void> pauseFromMediaSession() async {
    if (isPlaying) {
      await togglePlayPause();
    }
  }

  @override
  Future<void> stopFromMediaSession() async {
    _pausedByFocusLoss = false;
    _cancelNonGaplessGap();
    await _cancelActiveCrossfade();
    try {
      await _player.pause();
    } catch (_) {}
    unawaited(_persistState());
  }

  @override
  Future<void> playFromQueueIndex(int index) => skipToIndex(index);

  @override
  Future<void> toggleCurrentFavorite() async {
    final current = _queue.currentTrack;
    if (current == null) return;
    await toggleFavorite(current);
  }

  /// Configura sessão de áudio, listeners e restaura a última fila pausada.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await _configureAudioSession();
    _defaultArtPath = await MediaArtworkHelper.ensureDefaultArtworkPath();

    _bindActiveDeckStreams();

    // Relógio de 1 segundo para timer para dormir, contagem de plays e persistência.
    _playClock = Timer.periodic(const Duration(seconds: 1), (_) {
      _tickSleepTimer();

      if (!_player.playing) return;
      final track = _queue.currentTrack;
      if (track == null) return;

      // Caso "Repetir 1" + "Fim da música": detecta reinício automático da faixa.
      final posMs = _player.position.inMilliseconds;
      if (_sleepTimer.endOfTrack &&
          _queue.repeatMode == PrumoRepeatMode.one &&
          !_userInitiatedNav &&
          _lastObservedPosMs > 5000 &&
          posMs < 2000) {
        _lastObservedPosMs = posMs;
        unawaited(_finishSleepTimerEndOfTrack());
        return;
      }
      _lastObservedPosMs = posMs;

      if (track.id != _activeTrackId) {
        _resetPlayCounter(track.id);
      }
      if (!_nowPlayingSentForTrack) {
        _nowPlayingSentForTrack = true;
        _trackStartedAt = DateTime.now();
        unawaited(_lastfm?.updateNowPlaying(track));
      }
      if (!_playCountedForTrack) {
        _playedMsForTrack += 1000;
        final playback = _settingsRepo.loadPlayback();
        final effectiveDurationMs = (_player.duration?.inMilliseconds ?? 0) > 0
            ? _player.duration!.inMilliseconds
            : track.durationMs;
        final thresholdMs = PlaybackRules.computePlayThresholdMs(
          mode: playback.playCountMode,
          secondsValue: playback.playCountSeconds,
          percentValue: playback.playCountPercent,
          trackDurationMs: effectiveDurationMs,
        );
        if (_playedMsForTrack >= thresholdMs) {
          _playCountedForTrack = true;
          // Faixas online só criam eventos no Perfil se estiverem na Biblioteca (id > 0).
          if (track.id > 0) {
            unawaited(_trackRepo.incrementPlayCount(track.id));
          }
          unawaited(_lastfm?.scrobbleTrack(track, _trackStartedAt));
        }
      }

      _ticksSincePersist++;
      if (_ticksSincePersist >= 5) {
        _ticksSincePersist = 0;
        unawaited(_persistState());
      }
    });

    if (_settingsRepo.loadPlayback().restoreLastSession) {
      await _restoreState();
    }
  }

  Future<void> _configureAudioSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      // Pausa imediatamente ao desconectar fones de ouvido ou Bluetooth.
      _subs.add(
        session.becomingNoisyEventStream.listen((_) {
          _pausedByFocusLoss = false;
          unawaited(_cancelActiveCrossfade());
          if (_player.playing) {
            unawaited(_player.pause());
          }
        }),
      );
      // Foco de áudio (notificações, ligações, outros apps de mídia).
      _subs.add(
        session.interruptionEventStream.listen((event) {
          if (event.begin) {
            switch (event.type) {
              case AudioInterruptionType.duck:
                if (!_sleepTimer.fadingOut && _player.playing) {
                  _isDucked = true;
                  unawaited(_applyEffectiveVolume());
                }
              case AudioInterruptionType.pause:
                if (_player.playing) {
                  _pausedByFocusLoss = true;
                  unawaited(_cancelActiveCrossfade());
                  unawaited(_player.pause());
                }
              case AudioInterruptionType.unknown:
                // Perda permanente de foco (ex.: outro player de música).
                _pausedByFocusLoss = false;
                unawaited(_cancelActiveCrossfade());
                if (_player.playing) {
                  unawaited(_player.pause());
                }
            }
          } else {
            switch (event.type) {
              case AudioInterruptionType.duck:
                if (_isDucked) {
                  _isDucked = false;
                  unawaited(_applyEffectiveVolume());
                }
              case AudioInterruptionType.pause:
                if (_pausedByFocusLoss) {
                  _pausedByFocusLoss = false;
                  unawaited(_player.play());
                }
              case AudioInterruptionType.unknown:
                _pausedByFocusLoss = false;
            }
          }
        }),
      );
    } catch (_) {
      // Ignora em ambientes sem plataforma de áudio (ex.: testes).
    }
  }

  /// Define o timer para dormir por quantidade de minutos (ex.: 15, 30, 45, 60).
  void setSleepTimerMinutes(int minutes) {
    _cancelFadeAndRestoreVolume();
    final safeMin = minutes.clamp(1, 240);
    final endsAt = DateTime.now().add(Duration(minutes: safeMin));
    _setSleepTimer(
      SleepTimerState(
        endsAt: endsAt,
        selectedMinutes: safeMin,
        remaining: PlaybackRules.computeSleepRemaining(endsAt: endsAt),
      ),
    );
  }

  /// Define o timer para pausar ao terminar a faixa atual sem avançar.
  void setSleepTimerEndOfTrack() {
    _cancelFadeAndRestoreVolume();
    _setSleepTimer(const SleepTimerState(endOfTrack: true));
  }

  /// Cancela o timer para dormir ativo e restaura o volume se estava em fade.
  void cancelSleepTimer() {
    _cancelFadeAndRestoreVolume();
    if (_sleepTimer.isActive) {
      _setSleepTimer(const SleepTimerState());
    }
  }

  /// Recalcula imediatamente o tempo restante a partir do horário real
  /// (chamado ao voltar do segundo plano).
  void refreshSleepTimer() {
    _tickSleepTimer();
  }

  void _tickSleepTimer() {
    final endsAt = _sleepTimer.endsAt;
    if (endsAt == null) return;

    final rem =
        PlaybackRules.computeSleepRemaining(endsAt: endsAt) ?? Duration.zero;
    final updated = SleepTimerState(
      endsAt: endsAt,
      selectedMinutes: _sleepTimer.selectedMinutes,
      fadingOut: _sleepTimer.fadingOut,
      remaining: rem,
    );
    _setSleepTimer(updated);

    if (!_sleepTimer.fadingOut && rem <= _fadeOutDuration) {
      _startSleepFadeOut(rem);
    }
  }

  void _startSleepFadeOut(Duration remaining) {
    _fadeTimer?.cancel();
    _setSleepTimer(
      SleepTimerState(
        endsAt: _sleepTimer.endsAt,
        selectedMinutes: _sleepTimer.selectedMinutes,
        fadingOut: true,
        remaining: remaining,
      ),
    );

    if (!_player.playing) {
      unawaited(_completeSleepTimer());
      return;
    }

    final totalMs = remaining.inMilliseconds.clamp(500, _fadeOutDuration.inMilliseconds);
    const stepMs = 250;
    final totalSteps = (totalMs / stepMs).ceil().clamp(1, 40);
    var step = 0;

    _fadeTimer = Timer.periodic(const Duration(milliseconds: stepMs), (timer) {
      step++;
      _fadeMultiplier = (1.0 - (step / totalSteps)).clamp(0.0, 1.0);
      unawaited(_applyEffectiveVolume());
      if (step >= totalSteps) {
        timer.cancel();
        _fadeTimer = null;
        unawaited(_completeSleepTimer());
      }
    });
  }

  Future<void> _completeSleepTimer() async {
    await _cancelActiveCrossfade();
    try {
      await _player.pause();
      _fadeMultiplier = 1.0;
      await _applyEffectiveVolume();
    } catch (_) {}
    _setSleepTimer(const SleepTimerState());
    if (!_sleepTimerFinishedController.isClosed) {
      _sleepTimerFinishedController.add(null);
    }
  }

  Future<void> _finishSleepTimerEndOfTrack() async {
    _cancelFadeAndRestoreVolume();
    await _cancelActiveCrossfade();
    try {
      await _player.pause();
    } catch (_) {}
    _setSleepTimer(const SleepTimerState());
    if (!_sleepTimerFinishedController.isClosed) {
      _sleepTimerFinishedController.add(null);
    }
  }

  void _cancelFadeAndRestoreVolume() {
    if (_fadeTimer != null || _fadeMultiplier != 1.0) {
      _fadeTimer?.cancel();
      _fadeTimer = null;
      _fadeMultiplier = 1.0;
      unawaited(_applyEffectiveVolume());
    }
  }

  /// Reaplica equalizador de 10 bandas e ReplayGain para a faixa e sessão atuais.
  Future<void> refreshAudioEffects() async {
    final eq = _settingsRepo.loadEqualizer();
    _eqSettingsCache = eq;
    final track = _queue.currentTrack;
    // ReplayGain não se aplica a faixas online; equalizador continua ativo.
    final rgMode = (track?.isOnline ?? false)
        ? ReplayGainMode.off
        : _settingsRepo.loadPlayback().replayGainMode;

    final sessionId = _audioSessionId ?? _player.androidAudioSessionId;
    if (sessionId != null && sessionId > 0) {
      _audioSessionId = sessionId;
    }

    final supportsBoost = _eqStatus.engine == 'none'
        ? true
        : _eqStatus.supportsPositiveBoost;

    final rg = PlaybackRules.computeReplayGainAdjustment(
      mode: rgMode,
      trackGainDb: track?.rgTrackGainDb,
      trackPeak: track?.rgTrackPeak,
      albumGainDb: track?.rgAlbumGainDb,
      albumPeak: track?.rgAlbumPeak,
      supportsPositiveBoost: supportsBoost,
    );
    _rgVolumeScale = rg.volumeScale;

    if (_audioSessionId != null && _audioSessionId! > 0) {
      final status = await EqualizerChannel.apply(
        sessionId: _audioSessionId!,
        settings: eq,
        replayGainBoostDb: rg.boostDb,
        slot: _activeEqSlot,
      );
      if (status.engine != _eqStatus.engine ||
          status.bandCount != _eqStatus.bandCount ||
          status.supportsPositiveBoost != _eqStatus.supportsPositiveBoost) {
        _eqStatus = status;
        if (!_eqStatusController.isClosed) {
          _eqStatusController.add(status);
        }
      }
    }

    await _applyEffectiveVolume();
  }

  void _triggerNonGaplessGap() {
    _gaplessTimer?.cancel();
    _gaplessMuted = true;
    unawaited(_applyEffectiveVolume());

    _gaplessTimer = Timer(const Duration(milliseconds: 350), () {
      _gaplessTimer = null;
      _gaplessMuted = false;
      if (!_player.playing) {
        unawaited(_applyEffectiveVolume());
        return;
      }
      unawaited(_restartTrackAfterGap());
    });
  }

  Future<void> _restartTrackAfterGap() async {
    _userInitiatedNav = true;
    try {
      await _player.seek(Duration.zero);
      _lastObservedPosMs = 0;
    } catch (_) {
    } finally {
      _userInitiatedNav = false;
      await _applyEffectiveVolume();
    }
  }

  void _cancelNonGaplessGap() {
    if (_gaplessTimer != null || _gaplessMuted) {
      _gaplessTimer?.cancel();
      _gaplessTimer = null;
      _gaplessMuted = false;
      unawaited(_applyEffectiveVolume());
    }
  }

  Future<void> _applyEffectiveVolume() async {
    final duck = _isDucked ? 0.25 : 1.0;
    final gapless = _gaplessMuted ? 0.0 : 1.0;
    final legacyPreAmp =
        (_eqStatus.engine == 'legacy_equalizer' && _eqSettingsCache.enabled)
            ? _eqSettingsCache.preAmpLinear
            : 1.0;
    final vol = (_rgVolumeScale *
            legacyPreAmp *
            duck *
            _fadeMultiplier *
            gapless *
            _mixOutGain)
        .clamp(0.0, 1.0);
    try {
      await _player.setVolume(vol);
    } catch (_) {}
    if (_isCrossfading && _deckB != null) {
      final inVol = (legacyPreAmp * duck * _fadeMultiplier * _mixInGain)
          .clamp(0.0, 1.0);
      try {
        await _standbyPlayer.setVolume(inVol);
      } catch (_) {}
    }
  }

  void _setSleepTimer(SleepTimerState next) {
    _sleepTimer = next;
    if (!_sleepTimerController.isClosed) {
      _sleepTimerController.add(next);
    }
  }

  /// Inicia reprodução de uma nova fila em ordem aleatória conforme o modo
  /// escolhido em Configurações > Reprodução (por faixa, álbum ou artista).
  Future<void> playShuffled(
    List<Track> tracks, {
    PlaybackContext? context,
  }) async {
    if (tracks.isEmpty) return;
    final scope = _settingsRepo.loadPlayback().shuffleScope;
    final shuffled = PlaybackRules.shuffleTracks(tracks, scope);
    if (!_queue.shuffle) {
      _setQueue(_queue.copyWith(shuffle: true));
    }
    await playQueue(shuffled, startIndex: 0, context: context);
  }

  /// Inicia reprodução de uma nova fila a partir de [startIndex].
  /// Quando [mixSession] estiver habilitada, ativa o motor Dual-Deck de transições.
  Future<void> playQueue(
    List<Track> tracks, {
    int startIndex = 0,
    PlaybackContext? context,
    ActiveMixSession? mixSession,
  }) async {
    if (tracks.isEmpty) return;
    final safeIndex = startIndex.clamp(0, tracks.length - 1);
    var list = List<Track>.of(tracks);
    var effectiveStartIndex = safeIndex;
    final enableMix = mixSession != null && mixSession.config.enabled;
    final playbackPrefs = _settingsRepo.loadPlayback();
    final autoMixOutside = !enableMix && playbackPrefs.autoMixEverywhere;

    // Mix automático fora de playlists: mantém a faixa escolhida primeiro e
    // ordena as seguintes por proximidade de BPM/harmonia automaticamente.
    if (autoMixOutside && list.length >= 3) {
      final chosen = list[safeIndex];
      final rest = <Track>[
        for (var i = 0; i < list.length; i++)
          if (i != safeIndex) list[i],
      ];
      list = [chosen, ...CamelotWheel.sortForMix(rest)];
      effectiveStartIndex = 0;
    }

    final hasOnline = list.any((t) => t.isOnline);
    final enableDual =
        enableMix || autoMixOutside || playbackPrefs.crossfadeSeconds > 0;

    await _cancelActiveCrossfade();
    _setMixSessionInternal(enableMix ? mixSession : null);

    // Invalida qualquer resolução online anterior pendente para o spinner nunca ficar preso.
    ++_loadEpoch;
    _setResolvingOnline(false);
    _consecutiveOnlineFailures = 0;

    _singleTrackMode = hasOnline || enableDual;
    _needsOnlineResolveOnPlay = false;
    _onlineRetryUsed = false;
    if (enableDual) {
      _ensureDeckB();
      _startMixWatchTimer();
    } else {
      _stopMixWatchTimer();
    }
    // Se a nova faixa for online, pausa imediatamente o áudio anterior antes
    // de trocar o estado visual, para nunca deixar a faixa antiga tocando.
    if (list[effectiveStartIndex].isOnline) {
      try {
        await _player.pause();
      } catch (_) {}
    }
    _setQueue(
      _queue.copyWith(
        tracks: list,
        currentIndex: effectiveStartIndex,
        context: context ?? const PlaybackContext.library(),
      ),
    );
    _resetPlayCounter(list[effectiveStartIndex].id);
    _lastObservedPosMs = 0;
    _pausedByFocusLoss = false;
    _cancelNonGaplessGap();

    if (autoMixOutside) {
      unawaited(_analyzeUpcomingForAutoMix(effectiveStartIndex));
    }

    if (_singleTrackMode) {
      await _loadSingleTrackAt(effectiveStartIndex, autoPlay: true);
      return;
    }

    _userInitiatedNav = true;
    try {
      final scope = _settingsRepo.loadPlayback().shuffleScope;
      final useNativeShuffle = _queue.shuffle && scope == ShuffleScope.track;
      await _player.setAudioSources(
        list.map(_toAudioSource).toList(),
        initialIndex: safeIndex,
        initialPosition: Duration.zero,
      );
      await _player.setShuffleModeEnabled(useNativeShuffle);
      await _player.setLoopMode(_toLoopMode(_queue.repeatMode));
      unawaited(refreshAudioEffects());
      unawaited(_persistState());
      await _player.play();
    } catch (_) {
      // Arquivo pode ter sido movido ou removido; mantém o app estável.
    } finally {
      _userInitiatedNav = false;
    }
  }

  /// Carrega uma única faixa no modo fila mista/online, resolvendo o link de
  /// áudio sob demanda apenas na hora de tocar.
  Future<void> _loadSingleTrackAt(
    int index, {
    required bool autoPlay,
    Duration initialPosition = Duration.zero,
    bool isRetry = false,
  }) async {
    if (index < 0 || index >= _queue.tracks.length) return;
    final epoch = ++_loadEpoch;
    var track = _queue.tracks[index];

    _setQueue(_queue.copyWith(currentIndex: index));
    _resetPlayCounter(track.id);
    _lastObservedPosMs = initialPosition.inMilliseconds;
    _pendingRestorePosition = initialPosition;
    if (!isRetry) _onlineRetryUsed = false;
    unawaited(_persistState());

    if (track.isLocal) {
      _setResolvingOnline(false);
      _needsOnlineResolveOnPlay = false;
      _userInitiatedNav = true;
      try {
        await _player.setAudioSource(
          _toAudioSource(track),
          initialPosition: initialPosition,
        );
        if ((_player.speed - _playbackSpeed).abs() > 0.01) {
          await _player.setSpeed(_playbackSpeed);
        }
        await _player.setLoopMode(
          _queue.repeatMode == PrumoRepeatMode.one ? LoopMode.one : LoopMode.off,
        );
        unawaited(refreshAudioEffects());
        if (autoPlay) {
          unawaited(_player.play());
        }
      } catch (_) {
      } finally {
        _userInitiatedNav = false;
      }
      return;
    }

    // Faixa online restaurada pausada: não resolve o link até o usuário dar play.
    if (!autoPlay) {
      _setResolvingOnline(false);
      _needsOnlineResolveOnPlay = true;
      return;
    }

    // Pausa imediatamente o áudio anterior antes de resolver a nova faixa online.
    try {
      if (_player.playing) {
        await _player.pause();
      }
    } catch (_) {}

    final online = _onlineMedia;
    if (online == null) {
      _needsOnlineResolveOnPlay = true;
      _emitMessage(AppStrings.exploreTrackUnavailable);
      return;
    }

    _needsOnlineResolveOnPlay = false;
    _setResolvingOnline(true);
    try {
      final resolved = await online.resolveForPlayback(track);
      if (epoch != _loadEpoch) return;

      if (resolved.localCoverPath != null &&
          resolved.localCoverPath != track.coverPath) {
        track = track.copyWith(
          coverPath: resolved.localCoverPath,
          codec: resolved.stream.codec,
        );
        final updated = List<Track>.of(_queue.tracks);
        if (index < updated.length) {
          updated[index] = track;
          _setQueue(_queue.copyWith(tracks: updated));
        }
      }

      _userInitiatedNav = true;
      try {
        await _player.setAudioSource(
          _toUriAudioSource(track, resolved.stream.url, resolved.stream.headers),
          initialPosition: initialPosition,
        );
        await _player.setLoopMode(
          _queue.repeatMode == PrumoRepeatMode.one ? LoopMode.one : LoopMode.off,
        );
        unawaited(refreshAudioEffects());
        _consecutiveOnlineFailures = 0;
        // Limpa o estado de resolução antes de iniciar play() (que só completa ao pausar/terminar).
        _setResolvingOnline(false);
        unawaited(_player.play());
      } finally {
        _userInitiatedNav = false;
      }
    } on OnlineSourceException catch (e, st) {
      if (epoch != _loadEpoch) return;
      ProblemLogService.instance.record(
        source: 'online_play_${track.source}',
        error: e,
        stackTrace: st,
        context: 'Falha ao resolver/tocar faixa online',
      );
      try {
        await _player.pause();
      } catch (_) {}
      _needsOnlineResolveOnPlay = true;
      _emitMessage(e.userMessage);
      final canSkip = shouldAutoSkipAfterOnlineError(
        consecutiveFailures: _consecutiveOnlineFailures,
        hasNextTrack: index + 1 < _queue.tracks.length,
        isRetry: isRetry,
      );
      if (canSkip) {
        _consecutiveOnlineFailures++;
        unawaited(_loadSingleTrackAt(index + 1, autoPlay: true));
      }
    } catch (e, st) {
      if (epoch != _loadEpoch) return;
      ProblemLogService.instance.record(
        source: 'online_play_${track.source}',
        error: e,
        stackTrace: st,
        context: 'Erro ao abrir faixa online no player',
      );
      try {
        await _player.pause();
      } catch (_) {}
      _needsOnlineResolveOnPlay = true;
      _emitMessage(
        track.source == 'soundcloud'
            ? AppStrings.onlinePlaySoundCloudFailed
            : AppStrings.onlinePlayYoutubeFailed,
      );
      final canSkip = shouldAutoSkipAfterOnlineError(
        consecutiveFailures: _consecutiveOnlineFailures,
        hasNextTrack: index + 1 < _queue.tracks.length,
        isRetry: isRetry,
      );
      if (canSkip) {
        _consecutiveOnlineFailures++;
        unawaited(_loadSingleTrackAt(index + 1, autoPlay: true));
      }
    } finally {
      if (epoch == _loadEpoch) {
        _setResolvingOnline(false);
      }
    }
  }

  /// Tenta tocar novamente a faixa online atual (acionado pelo botão "Tentar de novo").
  Future<void> retryCurrentOnlineTrack() async {
    final current = _queue.currentTrack;
    if (current == null || !current.isOnline) return;
    _consecutiveOnlineFailures = 0;
    _onlineRetryUsed = false;
    await _loadSingleTrackAt(_queue.currentIndex, autoPlay: true);
  }

  Future<void> _advanceInSingleTrackMode() async {
    if (_queue.isEmpty) return;
    if (_queue.repeatMode == PrumoRepeatMode.one) {
      await _loadSingleTrackAt(_queue.currentIndex, autoPlay: true);
      return;
    }
    final nextIdx = _queue.currentIndex + 1;
    if (nextIdx < _queue.tracks.length) {
      await _loadSingleTrackAt(nextIdx, autoPlay: true);
    } else if (_queue.repeatMode == PrumoRepeatMode.all) {
      await _loadSingleTrackAt(0, autoPlay: true);
    }
  }

  Future<void> _handleOnlinePlaybackError(Track track) async {
    if (!_onlineRetryUsed) {
      _onlineRetryUsed = true;
      final resumePos = _player.position;
      await _loadSingleTrackAt(
        _queue.currentIndex,
        autoPlay: true,
        initialPosition: resumePos,
        isRetry: true,
      );
      return;
    }
    _emitMessage(
      track.source == 'soundcloud'
          ? AppStrings.exploreSoundCloudUnavailable
          : AppStrings.exploreYoutubeUnavailable,
    );
    if (_queue.currentIndex + 1 < _queue.tracks.length) {
      await _loadSingleTrackAt(_queue.currentIndex + 1, autoPlay: true);
    }
  }

  void _setResolvingOnline(bool value) {
    if (_isResolvingOnline == value) return;
    _isResolvingOnline = value;
    if (!_resolvingOnlineController.isClosed) {
      _resolvingOnlineController.add(value);
    }
  }

  void _emitMessage(String msg) {
    if (!_messageController.isClosed && msg.isNotEmpty) {
      _messageController.add(msg);
    }
  }

  Future<void> togglePlayPause() async {
    if (_queue.isEmpty) return;
    _pausedByFocusLoss = false;
    _cancelNonGaplessGap();
    if (_needsOnlineResolveOnPlay && _singleTrackMode) {
      await _loadSingleTrackAt(
        _queue.currentIndex,
        autoPlay: true,
        initialPosition: _pendingRestorePosition,
      );
      return;
    }
    if (_isCrossfading) {
      if (_player.playing) {
        _pauseActiveCrossfade();
        await _player.pause();
        try {
          await _standbyPlayer.pause();
        } catch (_) {}
      } else {
        unawaited(_player.play());
        try {
          unawaited(_standbyPlayer.play());
        } catch (_) {}
        _resumeActiveCrossfade();
      }
      return;
    }
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  @override
  Future<void> seek(Duration position) async {
    _cancelNonGaplessGap();
    await _cancelActiveCrossfade();
    _userInitiatedNav = true;
    try {
      await _player.seek(position);
      _lastObservedPosMs = position.inMilliseconds;
      unawaited(_persistState());
    } finally {
      _userInitiatedNav = false;
    }
  }

  @override
  Future<void> skipToNext() async {
    await _cancelActiveCrossfade();
    if (_singleTrackMode) {
      final nextIdx = _queue.currentIndex + 1;
      if (nextIdx < _queue.tracks.length) {
        await _loadSingleTrackAt(nextIdx, autoPlay: true);
      } else if (_queue.repeatMode == PrumoRepeatMode.all && _queue.tracks.isNotEmpty) {
        await _loadSingleTrackAt(0, autoPlay: true);
      }
      return;
    }
    if (!_player.hasNext) return;
    _cancelNonGaplessGap();
    _userInitiatedNav = true;
    try {
      await _player.seekToNext();
    } finally {
      _userInitiatedNav = false;
    }
  }

  @override
  Future<void> skipToPrevious() async {
    _cancelNonGaplessGap();
    await _cancelActiveCrossfade();
    if (_singleTrackMode) {
      if (_player.position.inSeconds > 3) {
        await seek(Duration.zero);
      } else if (_queue.currentIndex > 0) {
        await _loadSingleTrackAt(_queue.currentIndex - 1, autoPlay: true);
      } else {
        await seek(Duration.zero);
      }
      return;
    }
    _userInitiatedNav = true;
    try {
      // Se já passou de 3 segundos, volta ao início da faixa atual.
      if (_player.position.inSeconds > 3) {
        await _player.seek(Duration.zero);
        _lastObservedPosMs = 0;
      } else if (_player.hasPrevious) {
        await _player.seekToPrevious();
      } else {
        await _player.seek(Duration.zero);
        _lastObservedPosMs = 0;
      }
    } finally {
      _userInitiatedNav = false;
    }
  }

  Future<void> skipToIndex(int index) async {
    if (index < 0 || index >= _queue.tracks.length) return;
    _cancelNonGaplessGap();
    await _cancelActiveCrossfade();
    if (_singleTrackMode) {
      await _loadSingleTrackAt(index, autoPlay: true);
      return;
    }
    _userInitiatedNav = true;
    try {
      await _player.seek(Duration.zero, index: index);
      _lastObservedPosMs = 0;
      if (!_player.playing) {
        await _player.play();
      }
    } finally {
      _userInitiatedNav = false;
    }
  }

  /// Insere [track] logo após a faixa em reprodução ("Tocar a seguir").
  /// Se a fila estiver vazia, inicia a reprodução com esta faixa.
  Future<void> insertNext(Track track) async {
    if (_queue.isEmpty) {
      await playQueue([track], startIndex: 0);
      return;
    }

    final insertAt = (_queue.currentIndex + 1).clamp(0, _queue.tracks.length);
    final updated = List<Track>.of(_queue.tracks)..insert(insertAt, track);
    final wasSingleMode = _singleTrackMode;
    if (track.isOnline) {
      _singleTrackMode = true;
    }
    _setQueue(_queue.copyWith(tracks: updated));

    if (_singleTrackMode) {
      // Se acabou de entrar no modo misto com uma faixa local tocando, remove o
      // restante da playlist nativa para o término disparar `_advanceInSingleTrackMode`.
      if (!wasSingleMode && _queue.currentIndex + 1 < updated.length - 1) {
        try {
          await _player.removeAudioSourceRange(
            _queue.currentIndex + 1,
            updated.length - 1,
          );
        } catch (_) {}
      }
    } else {
      try {
        await _player.insertAudioSource(insertAt, _toAudioSource(track));
      } catch (_) {}
    }
    unawaited(_persistState());
  }

  /// Atualiza metadados em memória na fila após edição em Propriedades.
  void refreshTrackMetadata(Track updated) {
    if (_queue.tracks.every((t) => t.id != updated.id)) return;
    final nextTracks = [
      for (final t in _queue.tracks) t.id == updated.id ? updated : t,
    ];
    _setQueue(_queue.copyWith(tracks: nextTracks));
  }

  /// Reordena uma faixa dentro da seção "A seguir" (índices relativos a
  /// `queue.upNext`, já ajustados pelo `onReorderItem`).
  Future<void> reorderUpNext(int oldUpNextIndex, int newUpNextIndex) async {
    final base = _queue.currentIndex + 1;
    if (base <= 0 || base >= _queue.tracks.length) return;

    final oldAbs = base + oldUpNextIndex;
    final newAbs = base + newUpNextIndex;
    if (oldAbs == newAbs) return;
    if (oldAbs < base ||
        oldAbs >= _queue.tracks.length ||
        newAbs < base ||
        newAbs >= _queue.tracks.length) {
      return;
    }

    final updated = List<Track>.of(_queue.tracks);
    final moved = updated.removeAt(oldAbs);
    updated.insert(newAbs, moved);

    _setQueue(_queue.copyWith(tracks: updated));
    if (!_singleTrackMode) {
      try {
        await _player.moveAudioSource(oldAbs, newAbs);
      } catch (_) {}
    }
    unawaited(_persistState());
  }

  @override
  Future<void> toggleShuffle() async {
    final next = !_queue.shuffle;
    final scope = _settingsRepo.loadPlayback().shuffleScope;
    _setQueue(_queue.copyWith(shuffle: next));
    if (_singleTrackMode) {
      if (next) {
        await _reshuffleUpNextByScope(scope);
      }
    } else if (scope == ShuffleScope.track) {
      await _player.setShuffleModeEnabled(next);
      if (next) {
        await _player.shuffle();
      }
    } else {
      await _player.setShuffleModeEnabled(false);
      if (next) {
        await _reshuffleUpNextByScope(scope);
      }
    }
    unawaited(_persistState());
  }

  /// Reaplica o modo aleatório quando o usuário muda o escopo em Configurações.
  Future<void> onShuffleScopeChanged(ShuffleScope scope) async {
    if (!_queue.shuffle) return;
    if (_singleTrackMode) {
      await _reshuffleUpNextByScope(scope);
    } else if (scope == ShuffleScope.track) {
      await _player.setShuffleModeEnabled(true);
      await _player.shuffle();
    } else {
      await _player.setShuffleModeEnabled(false);
      await _reshuffleUpNextByScope(scope);
    }
    unawaited(_persistState());
  }

  Future<void> _reshuffleUpNextByScope(ShuffleScope scope) async {
    final curIdx = _queue.currentIndex;
    if (curIdx < 0 || curIdx + 1 >= _queue.tracks.length) return;
    final prefix = _queue.tracks.sublist(0, curIdx + 1);
    final tail = _queue.tracks.sublist(curIdx + 1);
    final shuffledTail = PlaybackRules.shuffleTracks(tail, scope);
    final oldLen = _queue.tracks.length;

    _setQueue(_queue.copyWith(tracks: [...prefix, ...shuffledTail]));
    if (!_singleTrackMode) {
      try {
        await _player.removeAudioSourceRange(curIdx + 1, oldLen);
        await _player.addAudioSources(shuffledTail.map(_toAudioSource).toList());
      } catch (_) {}
    }
  }

  Future<void> cycleRepeatMode() async {
    final next = switch (_queue.repeatMode) {
      PrumoRepeatMode.off => PrumoRepeatMode.all,
      PrumoRepeatMode.all => PrumoRepeatMode.one,
      PrumoRepeatMode.one => PrumoRepeatMode.off,
    };
    _setQueue(_queue.copyWith(repeatMode: next));
    if (_singleTrackMode) {
      await _player.setLoopMode(
        next == PrumoRepeatMode.one ? LoopMode.one : LoopMode.off,
      );
    } else {
      await _player.setLoopMode(_toLoopMode(next));
    }
    unawaited(_persistState());
  }

  Future<void> toggleFavorite(Track track) async {
    if (track.isOnline && track.id <= 0) {
      final saved = await _trackRepo.upsertOnlineTrack(track, isFavorite: true);
      final nextTracks = [
        for (final t in _queue.tracks)
          (t.onlineKey != null && t.onlineKey == track.onlineKey) ? saved : t,
      ];
      _setQueue(_queue.copyWith(tracks: nextTracks));
      unawaited(_persistState());
      return;
    }
    await _trackRepo.setFavorite(track.id, !track.isFavorite);
  }

  Future<void> _restoreState() async {
    final rawIds = _prefs.getString(_kQueueIds);
    if (rawIds == null || rawIds.isEmpty) return;

    try {
      final decoded = (jsonDecode(rawIds) as List<dynamic>).cast<int>();
      if (decoded.isEmpty) return;

      final onlineMapRaw = _prefs.getString(_kQueueOnlineMap);
      final onlineById = <int, Track>{};
      if (onlineMapRaw != null && onlineMapRaw.isNotEmpty) {
        final decodedMap = jsonDecode(onlineMapRaw) as Map<String, dynamic>;
        for (final entry in decodedMap.entries) {
          final id = int.tryParse(entry.key);
          if (id != null && entry.value is Map<String, dynamic>) {
            final ot = OnlineTrack.fromJson(entry.value as Map<String, dynamic>);
            if (ot != null) {
              onlineById[id] = ot.toTrack();
            }
          }
        }
      }

      final dbIds = decoded.where((id) => id > 0).toList();
      final dbTracks = await _trackRepo.getByIds(dbIds);
      final dbById = {for (final t in dbTracks) t.id: t};

      final onlineEnabled = _settingsRepo.loadPlayback().onlineListeningEnabled;
      final valid = <Track>[];
      for (final id in decoded) {
        if (id > 0) {
          final t = dbById[id];
          if (t == null) continue;
          if (t.isLocal) {
            if (await File(t.path).exists()) valid.add(t);
          } else if (onlineEnabled) {
            valid.add(t);
          }
        } else if (onlineEnabled) {
          final ot = onlineById[id];
          if (ot != null) valid.add(ot);
        }
      }
      if (valid.isEmpty) return;

      final savedIndex = (_prefs.getInt(_kIndex) ?? 0).clamp(0, valid.length - 1);
      final savedPosMs = (_prefs.getInt(_kPositionMs) ?? 0).clamp(0, 1 << 30);
      final shuffle = _prefs.getBool(_kShuffle) ?? false;
      final repeatName = _prefs.getString(_kRepeat);
      final repeat = PrumoRepeatMode.values.firstWhere(
        (m) => m.name == repeatName,
        orElse: () => PrumoRepeatMode.off,
      );

      final savedContext = PlaybackContext.fromStored(
        _prefs.getString(_kContextType),
        _prefs.getString(_kContextName),
      );

      _singleTrackMode = valid.any((t) => t.isOnline);
      _setQueue(
        QueueSnapshot(
          tracks: valid,
          currentIndex: savedIndex,
          shuffle: shuffle,
          repeatMode: repeat,
          context: savedContext,
        ),
      );
      _resetPlayCounter(valid[savedIndex].id);

      if (_singleTrackMode) {
        await _loadSingleTrackAt(
          savedIndex,
          autoPlay: false,
          initialPosition: Duration(milliseconds: savedPosMs),
        );
        return;
      }

      await _player.setAudioSources(
        valid.map(_toAudioSource).toList(),
        initialIndex: savedIndex,
        initialPosition: Duration(milliseconds: savedPosMs),
      );
      final scope = _settingsRepo.loadPlayback().shuffleScope;
      await _player.setShuffleModeEnabled(shuffle && scope == ShuffleScope.track);
      await _player.setLoopMode(_toLoopMode(repeat));
      unawaited(refreshAudioEffects());
      // Mantém pausado conforme especificado.
    } catch (_) {
      // Se o estado salvo estiver corrompido, inicia limpo.
    }
  }

  Future<void> _persistState() async {
    try {
      final ids = _queue.tracks.map((t) => t.id).toList();
      final onlineMap = <String, dynamic>{};
      for (final t in _queue.tracks) {
        if (t.isOnline && t.id <= 0 && t.onlineId != null) {
          final prov = OnlineProvider.fromSourceKey(t.source);
          if (prov != null) {
            onlineMap['${t.id}'] = OnlineTrack(
              provider: prov,
              onlineId: t.onlineId!,
              title: t.title,
              artist: t.artist,
              durationMs: t.durationMs,
              thumbnailUrl: t.thumbnailUrl,
              pageUrl: t.pageUrl,
            ).toJson();
          }
        }
      }
      await _prefs.setString(_kQueueIds, jsonEncode(ids));
      if (onlineMap.isEmpty) {
        await _prefs.remove(_kQueueOnlineMap);
      } else {
        await _prefs.setString(_kQueueOnlineMap, jsonEncode(onlineMap));
      }
      await _prefs.setInt(_kIndex, _queue.currentIndex);
      await _prefs.setInt(_kPositionMs, _player.position.inMilliseconds);
      await _prefs.setBool(_kShuffle, _queue.shuffle);
      await _prefs.setString(_kRepeat, _queue.repeatMode.name);
      await _prefs.setString(_kContextType, _queue.context.type.name);
      final ctxName = _queue.context.subtitle;
      if (ctxName == null) {
        await _prefs.remove(_kContextName);
      } else {
        await _prefs.setString(_kContextName, ctxName);
      }
    } catch (_) {}
  }

  void _setQueue(QueueSnapshot snapshot) {
    _queue = snapshot;
    if (!_queueController.isClosed) {
      _queueController.add(snapshot);
    }
    _syncHomeWidget();
  }

  void _syncHomeWidget() {
    final track = _queue.currentTrack;
    unawaited(
      SystemChannel.updateHomeWidget(
        title: track?.title ?? 'Prumo',
        artist: track?.artist ?? 'Nada tocando',
        coverPath: track?.coverPath,
        isPlaying: _player.playing,
      ),
    );
  }

  void _resetPlayCounter(int trackId) {
    _activeTrackId = trackId;
    _playedMsForTrack = 0;
    _playCountedForTrack = false;
    _nowPlayingSentForTrack = false;
    _trackStartedAt = DateTime.now();
  }

  AudioSource _toAudioSource(Track track) {
    return AudioSource.file(track.path);
  }

  AudioSource _toUriAudioSource(
    Track track,
    Uri url,
    Map<String, String> headers,
  ) {
    return AudioSource.uri(
      url,
      headers: headers.isEmpty ? null : headers,
    );
  }

  static LoopMode _toLoopMode(PrumoRepeatMode mode) => switch (mode) {
        PrumoRepeatMode.off => LoopMode.off,
        PrumoRepeatMode.all => LoopMode.all,
        PrumoRepeatMode.one => LoopMode.one,
      };

  // ---------------------------------------------------------------------------
  // Motor Dual-Deck de Mix de Playlist (Parte 1)
  // ---------------------------------------------------------------------------

  /// Liga ou atualiza a sessão de Mix em tempo real sem interromper a faixa atual.
  Future<void> setActiveMixSession(ActiveMixSession? session) async {
    final enable = session != null && session.config.enabled;
    await _cancelActiveCrossfade();
    _setMixSessionInternal(enable ? session : null);

    if (enable) {
      _ensureDeckB();
      if (!_singleTrackMode && _queue.tracks.isNotEmpty) {
        // Remove faixas seguintes da playlist nativa do deck para que o motor
        // Dual-Deck assuma o avanço sem duplicar transições.
        _singleTrackMode = true;
        final nextIdx = _queue.currentIndex + 1;
        if (nextIdx < _queue.tracks.length) {
          try {
            await _player.removeAudioSourceRange(nextIdx, _queue.tracks.length);
          } catch (_) {}
        }
      }
      _startMixWatchTimer();
    } else {
      _stopMixWatchTimer();
    }
  }

  void _setMixSessionInternal(ActiveMixSession? session) {
    final wasActive = isMixActive;
    _mixSession = session;
    final nowActive = isMixActive;
    if (wasActive != nowActive && !_mixActiveController.isClosed) {
      _mixActiveController.add(nowActive);
    }
  }

  void _setCrossfadingInternal(bool value) {
    if (_isCrossfading == value) return;
    _isCrossfading = value;
    if (!_crossfadingController.isClosed) {
      _crossfadingController.add(value);
    }
  }

  void _bindActiveDeckStreams() {
    for (final s in _activeDeckSubs) {
      unawaited(s.cancel());
    }
    _activeDeckSubs.clear();

    final deck = _player;

    _activeDeckSubs.add(
      deck.playingStream.listen((playing) {
        if (!_playingRelay.isClosed) _playingRelay.add(playing);
        _syncHomeWidget();
        if (!playing) {
          unawaited(_persistState());
        } else {
          unawaited(refreshAudioEffects());
          final track = _queue.currentTrack;
          if (track != null && !_nowPlayingSentForTrack) {
            _nowPlayingSentForTrack = true;
            _trackStartedAt = DateTime.now();
            unawaited(_lastfm?.updateNowPlaying(track));
          }
        }
      }),
    );

    _activeDeckSubs.add(
      deck.positionStream.listen((pos) {
        if (!_positionRelay.isClosed) _positionRelay.add(pos);
      }),
    );

    _activeDeckSubs.add(
      deck.durationStream.listen((dur) {
        if (!_durationRelay.isClosed) _durationRelay.add(dur);
        final track = _queue.currentTrack;
        if (track != null && dur != null && dur.inMilliseconds > 0) {
          if (track.durationMs == 0) {
            unawaited(_trackRepo.updateDurationIfMissing(
              track.id,
              dur.inMilliseconds,
            ));
          }
        }
      }),
    );

    _activeDeckSubs.add(
      deck.playbackEventStream.listen(
        (event) {
          if (!_playbackEventRelay.isClosed) _playbackEventRelay.add(event);
        },
        onError: (Object err, StackTrace st) {
          final track = _queue.currentTrack;
          if (_singleTrackMode &&
              track != null &&
              track.isOnline &&
              !_isResolvingOnline) {
            unawaited(_handleOnlinePlaybackError(track));
          }
        },
      ),
    );

    _activeDeckSubs.add(
      deck.processingStateStream.listen((state) {
        if (!_processingStateRelay.isClosed) _processingStateRelay.add(state);
        if (state != ProcessingState.completed) return;
        if (_isCrossfading) return;
        if (_sleepTimer.endOfTrack) {
          unawaited(_finishSleepTimerEndOfTrack());
          return;
        }
        if (_singleTrackMode && !_isResolvingOnline) {
          unawaited(_advanceInSingleTrackMode());
        }
      }),
    );

    _activeDeckSubs.add(
      deck.androidAudioSessionIdStream.listen((sessionId) {
        if (sessionId != null && sessionId > 0) {
          _audioSessionId = sessionId;
          unawaited(refreshAudioEffects());
        }
      }),
    );

    _activeDeckSubs.add(
      deck.currentIndexStream.listen((idx) {
        if (_singleTrackMode) return;
        if (idx == null || idx == _queue.currentIndex) return;
        if (idx < 0 || idx >= _queue.tracks.length) return;
        final autoAdvanced = !_userInitiatedNav;
        _setQueue(_queue.copyWith(currentIndex: idx));
        _resetPlayCounter(_queue.currentTrack?.id ?? -1);
        unawaited(_persistState());
        unawaited(refreshAudioEffects());

        if (_sleepTimer.endOfTrack && autoAdvanced && _player.playing) {
          unawaited(_finishSleepTimerEndOfTrack());
        } else if (autoAdvanced &&
            _player.playing &&
            !_settingsRepo.loadPlayback().gaplessEnabled) {
          _triggerNonGaplessGap();
        }
      }),
    );

    // Sincroniza instantaneamente ouvintes (UI + cartão de mídia) após troca de deck.
    if (!_playingRelay.isClosed) _playingRelay.add(deck.playing);
    if (!_positionRelay.isClosed) _positionRelay.add(deck.position);
    if (!_durationRelay.isClosed) _durationRelay.add(deck.duration);
    if (!_processingStateRelay.isClosed) {
      _processingStateRelay.add(deck.processingState);
    }
    if (!_playbackEventRelay.isClosed) {
      _playbackEventRelay.add(deck.playbackEvent);
    }
  }

  void _startMixWatchTimer() {
    _mixWatchTimer?.cancel();
    _mixWatchTimer = Timer.periodic(
      const Duration(milliseconds: 200),
      (_) => _onMixWatchTick(),
    );
  }

  void _stopMixWatchTimer() {
    _mixWatchTimer?.cancel();
    _mixWatchTimer = null;
  }

  int? _nextMixTargetIndex() {
    if (_queue.tracks.length < 2) return null;
    if (_queue.repeatMode == PrumoRepeatMode.one) return null;
    final nextIdx = _queue.currentIndex + 1;
    if (nextIdx < _queue.tracks.length) return nextIdx;
    if (_queue.repeatMode == PrumoRepeatMode.all) return 0;
    return null;
  }

  /// Atualiza o motor Dual-Deck quando o usuário muda Crossfade ou Mix automático.
  Future<void> refreshCrossfadeSetting() async {
    if (isMixActive) return;
    final pb = _settingsRepo.loadPlayback();
    final enable = pb.autoMixEverywhere || pb.crossfadeSeconds > 0;
    if (enable) {
      _ensureDeckB();
      if (!_singleTrackMode && _queue.tracks.isNotEmpty) {
        _singleTrackMode = true;
        final nextIdx = _queue.currentIndex + 1;
        if (nextIdx < _queue.tracks.length) {
          try {
            await _player.removeAudioSourceRange(nextIdx, _queue.tracks.length);
          } catch (_) {}
        }
      }
      _startMixWatchTimer();
      if (pb.autoMixEverywhere && _queue.currentIndex >= 0) {
        unawaited(_analyzeUpcomingForAutoMix(_queue.currentIndex));
      }
    } else {
      await _cancelActiveCrossfade();
      _stopMixWatchTimer();
    }
  }

  /// Analisa silenciosamente BPM e tom da faixa atual e da próxima no Mix automático.
  Future<void> _analyzeUpcomingForAutoMix(int baseIndex) async {
    final indices = [baseIndex, baseIndex + 1];
    for (final idx in indices) {
      if (idx < 0 || idx >= _queue.tracks.length) continue;
      final t = _queue.tracks[idx];
      if (!t.isLocal || (t.bpm != null && t.musicalKey != null)) continue;
      final res = await AudioAnalyzerChannel.analyzeTrack(
        trackId: t.id,
        filePath: t.path,
        buckets: 180,
      );
      if (res == null) continue;
      final updated = t.copyWith(
        bpm: t.bpm ?? res.bpm,
        musicalKey: t.musicalKey ?? res.camelotKey,
      );
      refreshTrackMetadata(updated);
    }
  }

  /// Pré-escuta uma transição específica entre [from] e [to] (usado no Editor de Transições).
  /// Inicia 2 segundos antes do ponto de saída para ouvir a emenda completa imediatamente.
  Future<void> previewTransition({
    required Track from,
    required Track to,
    required PlaylistTransition transition,
  }) async {
    final session = ActiveMixSession(
      config: PlaylistMixConfig(
        playlistId: transition.playlistId,
        enabled: true,
        mode: MixMode.custom,
        defaultPreset: transition.preset,
        defaultDurationMs: transition.durationMs,
      ),
      transitions: {
        ActiveMixSession.pairKey(from.id, to.id): transition,
      },
    );
    await playQueue(
      [from, to],
      startIndex: 0,
      context: const PlaybackContext.library(),
      mixSession: session,
    );
    final durMs = (_player.duration?.inMilliseconds ?? 0) > 0
        ? _player.duration!.inMilliseconds
        : from.durationMs;
    if (durMs > 3000) {
      final triggerMs = MixCurveMath.computeTriggerPositionMs(
        trackDurationMs: durMs,
        transitionDurationMs: transition.durationMs,
        cueOutMs: transition.cueOutMs,
      );
      if (triggerMs > 0) {
        final previewStart = (triggerMs - 2000).clamp(0, durMs - 1500);
        await _preloadStandbyDeck(1, to, transition);
        await _player.seek(Duration(milliseconds: previewStart));
      }
    }
  }

  void _onMixWatchTick() {
    if (!_isDualDeckActive ||
        !_player.playing ||
        _isCrossfading ||
        _isResolvingOnline) {
      return;
    }
    if (_sleepTimer.endOfTrack) return;

    final current = _queue.currentTrack;
    final nextIdx = _nextMixTargetIndex();
    if (current == null || nextIdx == null) return;
    final nextTrack = _queue.tracks[nextIdx];

    final durMs = (_player.duration?.inMilliseconds ?? 0) > 0
        ? _player.duration!.inMilliseconds
        : current.durationMs;
    if (durMs <= 2500) return;

    final PlaylistTransition tr;
    if (isMixActive) {
      tr = _mixSession!.resolveTransition(current, nextTrack);
    } else if (_isAutoMixEverywhere) {
      tr = MixCurveMath.resolveAutoTransition(
        playlistId: -1,
        from: current,
        to: nextTrack,
      );
    } else {
      final cfSec = _settingsRepo.loadPlayback().crossfadeSeconds;
      if (cfSec <= 0) return;
      tr = PlaylistTransition(
        playlistId: -1,
        fromTrackId: current.id,
        toTrackId: nextTrack.id,
        preset: MixPreset.blend,
        volumeCurve: MixVolumeCurve.equalPower,
        eqMode: MixEqMode.none,
        filterMode: MixFilterMode.none,
        durationMs: cfSec * 1000,
        tempoMatch: false,
      );
    }

    final triggerMs = MixCurveMath.computeTriggerPositionMs(
      trackDurationMs: durMs,
      transitionDurationMs: tr.durationMs,
      cueOutMs: tr.cueOutMs,
    );
    if (triggerMs < 0) return;

    final posMs = _player.position.inMilliseconds;

    // Pré-carrega o deck reserva até 4 segundos antes do ponto de disparo.
    if (posMs >= triggerMs - 4000 &&
        _mixPreloadedIndex != nextIdx &&
        !_mixPreloading) {
      unawaited(_preloadStandbyDeck(nextIdx, nextTrack, tr));
    }

    // Inicia o crossfade quando chega ao ponto de disparo com o deck reserva pronto.
    if (posMs >= triggerMs && _mixPreloadedIndex == nextIdx) {
      unawaited(_startCrossfade(nextIdx, tr, current, nextTrack));
    }
  }

  Future<void> _preloadStandbyDeck(
    int nextIndex,
    Track nextTrack,
    PlaylistTransition tr,
  ) async {
    _mixPreloading = true;
    final epoch = ++_mixPreloadEpoch;
    try {
      final standby = _standbyPlayer;
      await standby.pause();
      await standby.setVolume(0.0);
      await standby.setLoopMode(LoopMode.off);

      final initialPos = tr.cueInMs > 0
          ? Duration(milliseconds: tr.cueInMs)
          : Duration.zero;

      if (nextTrack.isLocal) {
        await standby.setAudioSource(
          _toAudioSource(nextTrack),
          initialPosition: initialPos,
        );
      } else if (_onlineMedia != null) {
        final resolved = await _onlineMedia.resolveForPlayback(nextTrack);
        if (epoch != _mixPreloadEpoch || !_isDualDeckActive) return;
        await standby.setAudioSource(
          _toUriAudioSource(
            nextTrack,
            resolved.stream.url,
            resolved.stream.headers,
          ),
          initialPosition: initialPos,
        );
      } else {
        return;
      }

      if (epoch == _mixPreloadEpoch && _isDualDeckActive) {
        _mixPreloadedIndex = nextIndex;
      }
    } catch (_) {
      if (epoch == _mixPreloadEpoch) {
        _mixPreloadedIndex = null;
      }
    } finally {
      if (epoch == _mixPreloadEpoch) {
        _mixPreloading = false;
      }
    }
  }

  Future<void> _startCrossfade(
    int nextIndex,
    PlaylistTransition tr,
    Track fromTrack,
    Track toTrack,
  ) async {
    if (_isCrossfading || !_isDualDeckActive) return;
    _setCrossfadingInternal(true);
    _activeTransition = tr;
    _crossfadeTargetIndex = nextIndex;
    _crossfadeFromTrack = fromTrack;
    _crossfadeToTrack = toTrack;
    _crossfadePausedElapsed = Duration.zero;
    _crossfadeStartedAt = DateTime.now();
    _mixOutGain = 1.0;
    _mixInGain = 0.0;
    _dspTickCounter = 0;

    try {
      await _standbyPlayer.setVolume(0.0);
      if (tr.tempoMatch) {
        final (_, inSpeed) = MixCurveMath.evaluateTempoMatchSpeeds(
          fromBpm: fromTrack.bpm,
          toBpm: toTrack.bpm,
          tempoMatch: true,
          t: 0.0,
        );
        if ((inSpeed - 1.0).abs() > 0.005) {
          await _standbyPlayer.setSpeed(inSpeed);
        }
      }
      unawaited(_standbyPlayer.play());
    } catch (_) {
      await _cancelActiveCrossfade();
      return;
    }

    _runCrossfadeTicker();
  }

  void _runCrossfadeTicker() {
    _crossfadeTimer?.cancel();
    final tr = _activeTransition;
    final targetIdx = _crossfadeTargetIndex;
    if (tr == null || targetIdx == null) return;

    _crossfadeTimer = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) {
        if (!_isCrossfading) {
          _crossfadeTimer?.cancel();
          return;
        }
        final startedAt = _crossfadeStartedAt ?? DateTime.now();
        final elapsedMs = _crossfadePausedElapsed.inMilliseconds +
            DateTime.now().difference(startedAt).inMilliseconds;
        final t = (elapsedMs / tr.durationMs).clamp(0.0, 1.0);
        final (outGain, inGain) = MixCurveMath.evaluateVolumes(
          curve: tr.volumeCurve,
          t: t,
        );
        _mixOutGain = outGain;
        _mixInGain = inGain;
        unawaited(_applyEffectiveVolume());

        // DSP de transição (EQ/Filtro + Beatmatch ±6%) atualizado a cada 100 ms.
        _dspTickCounter++;
        if (_dspTickCounter % 2 == 0) {
          _applyTransitionDsp(tr, t);
        }

        if (t >= 1.0) {
          _crossfadeTimer?.cancel();
          _crossfadeTimer = null;
          unawaited(_completeCrossfade(targetIdx));
        }
      },
    );
  }

  void _applyTransitionDsp(PlaylistTransition tr, double t) {
    if (tr.eqMode != MixEqMode.none || tr.filterMode != MixFilterMode.none) {
      final (outOffsets, inOffsets) = MixCurveMath.evaluateEqAndFilterOffsets(
        eqMode: tr.eqMode,
        filterMode: tr.filterMode,
        t: t,
      );
      final outSession = _player.androidAudioSessionId;
      if (outSession != null && outSession > 0) {
        unawaited(EqualizerChannel.apply(
          sessionId: outSession,
          settings: _eqSettingsCache,
          replayGainBoostDb: 0.0,
          slot: _activeEqSlot,
          mixOffsetsDb: outOffsets,
        ));
      }
      final inSession = _standbyPlayer.androidAudioSessionId;
      if (inSession != null && inSession > 0) {
        unawaited(EqualizerChannel.apply(
          sessionId: inSession,
          settings: _eqSettingsCache,
          replayGainBoostDb: 0.0,
          slot: _standbyEqSlot,
          mixOffsetsDb: inOffsets,
        ));
      }
    }

    if (tr.tempoMatch) {
      final (outSpeed, inSpeed) = MixCurveMath.evaluateTempoMatchSpeeds(
        fromBpm: _crossfadeFromTrack?.bpm,
        toBpm: _crossfadeToTrack?.bpm,
        tempoMatch: true,
        t: t,
      );
      if ((_player.speed - outSpeed).abs() > 0.005) {
        unawaited(_player.setSpeed(outSpeed).catchError((_) {}));
      }
      if ((_standbyPlayer.speed - inSpeed).abs() > 0.005) {
        unawaited(_standbyPlayer.setSpeed(inSpeed).catchError((_) {}));
      }
    }
  }

  void _pauseActiveCrossfade() {
    if (!_isCrossfading) return;
    _crossfadeTimer?.cancel();
    _crossfadeTimer = null;
    if (_crossfadeStartedAt != null) {
      _crossfadePausedElapsed += DateTime.now().difference(_crossfadeStartedAt!);
      _crossfadeStartedAt = null;
    }
  }

  void _resumeActiveCrossfade() {
    if (!_isCrossfading) return;
    _crossfadeStartedAt = DateTime.now();
    _runCrossfadeTicker();
  }

  Future<void> _completeCrossfade(int nextIndex) async {
    if (!_isCrossfading) return;
    final outgoing = _player;

    try {
      await outgoing.pause();
      await outgoing.setVolume(1.0);
      if (outgoing.speed != 1.0) await outgoing.setSpeed(1.0);
    } catch (_) {}
    unawaited(EqualizerChannel.release(slot: _activeEqSlot));

    _usingDeckB = !_usingDeckB;
    try {
      if (_player.speed != 1.0) await _player.setSpeed(1.0);
    } catch (_) {}
    _mixOutGain = 1.0;
    _mixInGain = 0.0;
    _activeTransition = null;
    _crossfadeTargetIndex = null;
    _crossfadeFromTrack = null;
    _crossfadeToTrack = null;
    _crossfadeStartedAt = null;
    _crossfadePausedElapsed = Duration.zero;
    _mixPreloadedIndex = null;
    _setCrossfadingInternal(false);

    // Rebinda os relays para o novo deck ativo (UI + PrumoAudioHandler atualizam na hora).
    _bindActiveDeckStreams();

    if (nextIndex >= 0 && nextIndex < _queue.tracks.length) {
      final nextTrack = _queue.tracks[nextIndex];
      _setQueue(_queue.copyWith(currentIndex: nextIndex));
      _resetPlayCounter(nextTrack.id);
      _lastObservedPosMs = _player.position.inMilliseconds;
      _audioSessionId = _player.androidAudioSessionId;
      unawaited(refreshAudioEffects());
      unawaited(_persistState());
      if (_isAutoMixEverywhere) {
        unawaited(_analyzeUpcomingForAutoMix(nextIndex));
      }
    }
  }

  Future<void> _cancelActiveCrossfade() async {
    _crossfadeTimer?.cancel();
    _crossfadeTimer = null;
    ++_mixPreloadEpoch;
    _mixPreloading = false;
    _mixPreloadedIndex = null;
    _activeTransition = null;
    _crossfadeTargetIndex = null;
    _crossfadeFromTrack = null;
    _crossfadeToTrack = null;
    _crossfadeStartedAt = null;
    _crossfadePausedElapsed = Duration.zero;
    final wasCrossfading = _isCrossfading;
    _setCrossfadingInternal(false);
    _mixOutGain = 1.0;
    _mixInGain = 0.0;

    if (wasCrossfading && _deckB != null) {
      try {
        await _standbyPlayer.pause();
        await _standbyPlayer.setVolume(1.0);
        if (_standbyPlayer.speed != 1.0) await _standbyPlayer.setSpeed(1.0);
        if (_player.speed != 1.0) await _player.setSpeed(1.0);
      } catch (_) {}
      unawaited(EqualizerChannel.release(slot: _standbyEqSlot));
      unawaited(refreshAudioEffects());
    }
  }

  Future<void> dispose() async {
    _playClock?.cancel();
    _fadeTimer?.cancel();
    _gaplessTimer?.cancel();
    _mixWatchTimer?.cancel();
    _crossfadeTimer?.cancel();
    for (final s in _activeDeckSubs) {
      await s.cancel();
    }
    _activeDeckSubs.clear();
    for (final s in _subs) {
      await s.cancel();
    }
    await _persistState();
    await EqualizerChannel.release();
    await _deckA.dispose();
    await _deckB?.dispose();
    await _playingRelay.close();
    await _positionRelay.close();
    await _durationRelay.close();
    await _playbackEventRelay.close();
    await _processingStateRelay.close();
    await _mixActiveController.close();
    await _crossfadingController.close();
    await _queueController.close();
    await _sleepTimerController.close();
    await _sleepTimerFinishedController.close();
    await _eqStatusController.close();
    await _resolvingOnlineController.close();
    await _messageController.close();
  }
}
