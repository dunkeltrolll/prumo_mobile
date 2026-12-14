import 'dart:io';
import 'dart:ui';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/logging/problem_log_service.dart';
import 'core/theme/app_theme.dart';
import 'data/audio/player_service.dart';
import 'data/audio/prumo_audio_handler.dart';
import 'data/backup/app_restore_controller.dart';
import 'data/backup/backup_service.dart';
import 'data/db/app_database.dart';
import 'data/lastfm/lastfm_service.dart';
import 'data/online/download_service.dart';
import 'data/online/online_media_service.dart';
import 'data/platform/download_channel.dart';
import 'data/platform/system_channel.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/track_repository.dart';
import 'data/scanner/library_scanner.dart';
import 'features/now_playing/providers/player_providers.dart';
import 'features/settings/providers/settings_providers.dart';

class _PrumoSession {
  const _PrumoSession({
    required this.prefs,
    required this.initialApiKey,
    required this.db,
    required this.lastfmService,
    required this.onlineMediaService,
    required this.playerService,
    required this.downloadService,
    required this.audioHandler,
  });

  final SharedPreferences prefs;
  final String initialApiKey;
  final AppDatabase db;
  final LastfmService lastfmService;
  final OnlineMediaService onlineMediaService;
  final PlayerService playerService;
  final DownloadService downloadService;
  final PrumoAudioHandler? audioHandler;

  static Future<_PrumoSession> bootstrap({
    required SharedPreferences prefs,
    PrumoAudioHandler? audioHandler,
    AppDatabase? existingDb,
  }) async {
    final settingsRepo = SettingsRepository(prefs);
    final initialApiKey = await settingsRepo.loadSecureApiKey();

    final db = existingDb ?? AppDatabase();
    final trackRepo = TrackRepository(db);
    final lastfmService = LastfmService(
      db: db,
      settingsRepo: settingsRepo,
      trackRepo: trackRepo,
    );
    await lastfmService.init();

    final onlineMediaService = OnlineMediaService(
      db: db,
      trackRepo: trackRepo,
      settingsRepo: settingsRepo,
    );

    final playerService = PlayerService(
      trackRepo: trackRepo,
      prefs: prefs,
      settingsRepo: settingsRepo,
      lastfm: lastfmService,
      onlineMedia: onlineMediaService,
    );
    await playerService.init();
    audioHandler?.attach(playerService);

    final downloadService = DownloadService(
      db: db,
      trackRepo: trackRepo,
      settingsRepo: settingsRepo,
      onlineMedia: onlineMediaService,
      onTrackPromoted: playerService.refreshTrackMetadata,
    );
    await downloadService.init();

    // Escaneamento incremental silencioso 5s após abrir para detectar músicas novas.
    Future<void>.delayed(const Duration(seconds: 5), () {
      LibraryScanner(trackRepo).scanNewFilesQuietly();
    });

    return _PrumoSession(
      prefs: prefs,
      initialApiKey: initialApiKey,
      db: db,
      lastfmService: lastfmService,
      onlineMediaService: onlineMediaService,
      playerService: playerService,
      downloadService: downloadService,
      audioHandler: audioHandler,
    );
  }

  Future<void> quiesceAndClose() async {
    // Desanexa primeiro para que comandos do cartão/fone durante a restauração
    // sejam ignorados com segurança sem exceção.
    audioHandler?.detach();
    try {
      if (playerService.isPlaying) {
        await playerService.togglePlayPause();
      }
    } catch (_) {}
    try {
      await DownloadChannel.stopForeground();
    } catch (_) {}
    try {
      await downloadService.dispose();
    } catch (_) {}
    try {
      await playerService.dispose();
    } catch (_) {}
    try {
      await lastfmService.dispose();
    } catch (_) {}
    try {
      onlineMediaService.dispose();
    } catch (_) {}
    try {
      await db.close();
    } catch (_) {}
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProblemLogService.instance.init();

  final previousFlutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    ProblemLogService.instance.record(
      source: 'flutter',
      error: details.exception,
      stackTrace: details.stack,
      context: details.context?.toDescription(),
    );
    if (previousFlutterError != null) {
      previousFlutterError(details);
    } else {
      FlutterError.presentError(details);
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    ProblemLogService.instance.record(
      source: 'dart',
      error: error,
      stackTrace: stack,
    );
    return false;
  };

  SystemChannel.init();

  // Desenha atrás das barras do sistema (o fundo de capa cobre a tela toda).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Inicializa o AudioService uma única vez por processo antes do runApp.
  // Se falhar, registra no Registro de problemas e segue abrindo o app normalmente.
  PrumoAudioHandler? audioHandler;
  try {
    audioHandler = await AudioService.init<PrumoAudioHandler>(
      builder: PrumoAudioHandler.new,
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.prumo.prumo_mobile.channel.audio',
        androidNotificationChannelName: 'Reprodução',
        androidNotificationChannelDescription:
            'Controles de reprodução de música do Prumo',
        androidNotificationIcon: 'drawable/ic_stat_prumo',
        notificationColor: AppColors.accentPurple,
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationClickStartsActivity: true,
        artDownscaleWidth: 512,
        artDownscaleHeight: 512,
        preloadArtwork: true,
      ),
    );
  } catch (e, st) {
    ProblemLogService.instance.record(
      source: 'audio_service_init',
      error: e,
      stackTrace: st,
      context: 'Falha ao iniciar sessão de mídia; app segue sem cartão de mídia',
    );
    audioHandler = null;
  }

  final prefs = await SharedPreferences.getInstance();
  final initialSession = await _PrumoSession.bootstrap(
    prefs: prefs,
    audioHandler: audioHandler,
  );

  runApp(_PrumoAppHost(initialSession: initialSession));
}

/// Hospeda o `ProviderScope` raiz para permitir reinício completo do estado do
/// app após uma restauração de backup (fechando o banco, trocando os arquivos e
/// recriando todos os serviços e providers de forma limpa).
class _PrumoAppHost extends StatefulWidget {
  const _PrumoAppHost({required this.initialSession});

  final _PrumoSession initialSession;

  @override
  State<_PrumoAppHost> createState() => _PrumoAppHostState();
}

class _PrumoAppHostState extends State<_PrumoAppHost>
    implements AppRestoreController {
  late _PrumoSession _session;
  int _generation = 0;
  PostRestoreNotice? _pendingNotice;

  @override
  void initState() {
    super.initState();
    _session = widget.initialSession;
  }

  @override
  Future<void> restoreFromInspected(InspectedBackup inspected) async {
    final supportDir = await getApplicationSupportDirectory();
    final rollbackDir = Directory(p.join(supportDir.path, 'prumo_rollback_backup'));
    final prefs = _session.prefs;

    try {
      final result = await BackupService.executeRestore(
        currentDb: _session.db,
        prefs: prefs,
        inspected: inspected,
        rollbackDir: rollbackDir,
        prepareForRestore: _session.quiesceAndClose,
        openDatabase: () async => AppDatabase(),
      );

      final nextSession = await _PrumoSession.bootstrap(
        prefs: prefs,
        audioHandler: _session.audioHandler,
        existingDb: result.database,
      );

      if (!mounted) return;
      setState(() {
        _session = nextSession;
        _generation++;
        _pendingNotice = PostRestoreNotice(
          trackCount: result.verifiedTrackCount,
          playlistCount: result.manifest.playlistCount,
          favoriteCount: result.manifest.favoriteCount,
          revertedToOnlineCount: result.revertedToOnlineCount,
          missingLocalCount: result.missingLocalCount,
        );
      });
    } catch (e) {
      // Se falhou após fechar o banco, o rollback já restaurou os arquivos:
      // reabrimos a sessão com os dados anteriores intactos.
      final recovered = await _PrumoSession.bootstrap(
        prefs: prefs,
        audioHandler: _session.audioHandler,
      );
      if (mounted) {
        setState(() {
          _session = recovered;
          _generation++;
          _pendingNotice = null;
        });
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _pendingNotice;
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(_session.prefs),
        initialLastfmApiKeyProvider.overrideWithValue(_session.initialApiKey),
        appDatabaseProvider.overrideWithValue(_session.db),
        lastfmServiceProvider.overrideWithValue(_session.lastfmService),
        onlineMediaServiceProvider.overrideWithValue(_session.onlineMediaService),
        downloadServiceProvider.overrideWithValue(_session.downloadService),
        playerServiceProvider.overrideWithValue(_session.playerService),
        appRestoreControllerProvider.overrideWithValue(this),
        postRestoreNoticeProvider.overrideWithValue(notice),
      ],
      child: const PrumoApp(),
    );
  }
}
