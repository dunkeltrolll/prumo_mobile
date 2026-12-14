import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/audio/player_service.dart';
import '../../../data/db/app_database.dart' show AppDatabase;
import '../../../data/lastfm/lastfm_service.dart';
import '../../../data/online/download_service.dart';
import '../../../data/online/online_media_service.dart';
import '../../../data/platform/equalizer_channel.dart';
import '../../../data/repositories/track_repository.dart';
import '../../../data/scanner/library_scanner.dart';
import '../../../domain/models/lastfm_settings.dart';
import '../../../domain/models/track.dart';
import '../../settings/providers/settings_providers.dart';

/// Banco SQLite principal (injetado via override no `main()`).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final trackRepositoryProvider = Provider<TrackRepository>(
  (ref) => TrackRepository(ref.watch(appDatabaseProvider)),
);

final libraryScannerProvider = Provider<LibraryScanner>(
  (ref) => LibraryScanner(ref.watch(trackRepositoryProvider)),
);

/// Cliente Last.fm (sobrescrito em `main()` após `init()`).
final lastfmServiceProvider = Provider<LastfmService>((ref) {
  final service = LastfmService(
    db: ref.watch(appDatabaseProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
    trackRepo: ref.watch(trackRepositoryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Estado reativo da conta Last.fm conectada (username, avatar, sessão expirada).
final lastfmAccountProvider = StreamProvider<LastfmAccountState>((ref) async* {
  final service = ref.watch(lastfmServiceProvider);
  yield service.account;
  yield* service.accountStream;
});

/// Quantidade de scrobbles aguardando reenvio na fila offline.
final pendingScrobblesCountProvider = StreamProvider<int>((ref) {
  return ref.watch(lastfmServiceProvider).watchPendingQueueCount();
});

/// Serviço isolado de fontes online (sobrescrito no `main()`).
final onlineMediaServiceProvider = Provider<OnlineMediaService>((ref) {
  final service = OnlineMediaService(
    db: ref.watch(appDatabaseProvider),
    trackRepo: ref.watch(trackRepositoryProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Serviço de downloads persistente (sobrescrito no `main()`).
final downloadServiceProvider = Provider<DownloadService>((ref) {
  final service = DownloadService(
    db: ref.watch(appDatabaseProvider),
    trackRepo: ref.watch(trackRepositoryProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
    onlineMedia: ref.watch(onlineMediaServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Fila reativa de downloads exibida em Configurações > Downloader.
final downloadQueueProvider = StreamProvider<List<DownloadQueueItem>>((ref) {
  return ref.watch(downloadServiceProvider).watchQueue();
});

/// Serviço de áudio (sobrescrito no `main()` após `init()`, ou criado sob demanda).
final playerServiceProvider = Provider<PlayerService>((ref) {
  final service = PlayerService(
    trackRepo: ref.watch(trackRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    settingsRepo: ref.watch(settingsRepositoryProvider),
    lastfm: ref.watch(lastfmServiceProvider),
    onlineMedia: ref.watch(onlineMediaServiceProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Indica quando o player está resolvendo o link de áudio de uma faixa online.
final resolvingOnlineProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.isResolvingOnline;
  yield* service.resolvingOnlineStream;
});

/// Indica quando o player está fazendo buffer/carregamento de uma faixa.
final isBufferingProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.isBuffering;
  yield* service.bufferingStream;
});

/// Controla se o player em tela cheia está aberto (evita duplicatas e oculta o MiniPlayer).
class FullPlayerOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;
}

final fullPlayerOpenProvider =
    NotifierProvider<FullPlayerOpenNotifier, bool>(FullPlayerOpenNotifier.new);

/// Avisos curtos vindos do player (ex.: fonte indisponível, sem internet/Wi-Fi).
final playerMessageProvider = StreamProvider<String>((ref) {
  return ref.watch(playerServiceProvider).messageStream;
});

/// Estado reativo do timer para dormir (atualizado a cada segundo quando ativo).
final sleepTimerProvider = StreamProvider<SleepTimerState>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.sleepTimer;
  yield* service.sleepTimerStream;
});

/// Emite um evento quando o timer para dormir encerra e pausa a reprodução.
final sleepTimerFinishedProvider = StreamProvider<int>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  var count = 0;
  await for (final _ in service.sleepTimerFinishedStream) {
    yield ++count;
  }
});

/// Status do motor nativo de equalizador (DynamicsProcessing 10 bandas ou fallback).
final equalizerStatusProvider = StreamProvider<EqualizerEngineStatus>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.equalizerStatus;
  yield* service.equalizerStatusStream;
});

/// Stream reativo de todas as faixas da biblioteca.
final allTracksProvider = StreamProvider<List<Track>>((ref) {
  return ref.watch(trackRepositoryProvider).watchAll();
});

/// Snapshot atual da fila (tracks, índice, shuffle, repeat).
final queueProvider = StreamProvider<QueueSnapshot>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.queue;
  yield* service.queueStream;
});

/// ID da faixa em reprodução no momento (ou null se a fila estiver vazia).
final currentTrackIdProvider = Provider<int?>((ref) {
  return ref.watch(queueProvider).asData?.value.currentTrack?.id;
});

/// Faixa atual: busca do banco quando está na Biblioteca (`id > 0`), ou usa
/// diretamente o snapshot da fila quando for faixa online efêmera (`id < 0`).
final currentTrackProvider = StreamProvider<Track?>((ref) {
  final track = ref.watch(queueProvider).asData?.value.currentTrack;
  if (track == null) return Stream.value(null);
  if (track.id <= 0) return Stream.value(track);
  return ref.watch(trackRepositoryProvider).watchById(track.id);
});

/// Estado de play/pausa.
final isPlayingProvider = StreamProvider<bool>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.isPlaying;
  yield* service.playingStream;
});

/// Posição atual de reprodução.
final positionProvider = StreamProvider<Duration>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.position;
  yield* service.positionStream;
});

/// Duração real reportada pelo player.
final durationProvider = StreamProvider<Duration?>((ref) async* {
  final service = ref.watch(playerServiceProvider);
  yield service.duration;
  yield* service.durationStream;
});
