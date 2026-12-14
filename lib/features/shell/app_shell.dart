import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../data/backup/app_restore_controller.dart';
import '../../data/platform/system_channel.dart';
import '../explore/explore_page.dart';
import '../library/library_page.dart';
import '../lyrics/lyrics_page.dart';
import '../now_playing/full_player_page.dart';
import '../now_playing/now_playing_page.dart';
import '../now_playing/providers/player_providers.dart';
import '../now_playing/widgets/mini_player.dart';
import '../profile/profile_page.dart';
import '../settings/playback_settings_page.dart';
import '../settings/providers/settings_providers.dart';
import 'providers/shell_providers.dart';
import 'widgets/app_background.dart';
import 'widgets/prumo_nav_bar.dart';
import 'widgets/top_bar.dart';

/// Estrutura principal: fundo, barra superior, conteúdo da aba e
/// navegação inferior em pílula.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  static const _allTabEntries = <(int, String)>[
    (AppTab.nowPlaying, AppStrings.tabNowPlaying),
    (AppTab.library, AppStrings.tabLibrary),
    (AppTab.explore, AppStrings.tabExplore),
    (AppTab.lyrics, AppStrings.tabLyrics),
    (AppTab.profile, AppStrings.tabProfile),
  ];

  static const _kNotifPrompted = 'perms.notif_prompted';
  static const _kBatteryTipShown = 'tips.battery_bg_shown';

  StreamSubscription<void>? _notifClickSub;
  bool _playedInBackground = false;
  bool _notifDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notifClickSub = SystemChannel.mediaNotificationClicks.listen((_) {
      if (!mounted) return;
      unawaited(openFullPlayer(context, ref));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowPostRestoreNotice();
      unawaited(_maybeOpenFromColdStartNotification());
    });
  }

  Future<void> _maybeOpenFromColdStartNotification() async {
    final clicked = await SystemChannel.consumePendingMediaNotificationClick();
    if (!clicked || !mounted) return;
    if (ref.read(currentTrackProvider).asData?.value != null) {
      await openFullPlayer(context, ref);
    }
  }

  Future<void> _maybeShowPostRestoreNotice() async {
    if (!mounted) return;
    final notice = ref.read(postRestoreNoticeProvider);
    if (notice == null) return;

    final details = StringBuffer()
      ..writeln(
        '${notice.trackCount} faixas, ${notice.playlistCount} playlists e '
        '${notice.favoriteCount} favoritos restaurados.',
      )
      ..writeln()
      ..write(AppStrings.backupRestoredReminder);

    if (notice.revertedToOnlineCount > 0) {
      details
        ..writeln()
        ..writeln()
        ..write(
          '${notice.revertedToOnlineCount} faixa(s) baixada(s) sem arquivo neste '
          'aparelho voltaram ao modo online (nuvem), mantendo favoritos e playlists.',
        );
    }
    if (notice.missingLocalCount > 0) {
      details
        ..writeln()
        ..writeln()
        ..write(
          '${notice.missingLocalCount} faixa(s) local(is) ainda não foram encontradas '
          'neste aparelho; use "Reescanear tudo" em Configurações > Biblioteca.',
        );
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.backupRestoredTitle),
        content: Text(details.toString()),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifClickSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Nunca pausamos nem descartamos o player ao ir para segundo plano.
    if (state == AppLifecycleState.paused) {
      try {
        ref.read(downloadServiceProvider).setAppInForeground(false);
      } catch (_) {}
      final playing = ref.read(isPlayingProvider).asData?.value ?? false;
      if (playing) {
        _playedInBackground = true;
      }
    } else if (state == AppLifecycleState.resumed) {
      try {
        ref.read(downloadServiceProvider).setAppInForeground(true);
      } catch (_) {}
      // Recalcula o timer imediatamente ao voltar do segundo plano.
      final timerActive =
          ref.read(sleepTimerProvider).asData?.value.isActive ?? false;
      if (timerActive) {
        ref.read(playerServiceProvider).refreshSleepTimer();
      }
      if (_playedInBackground) {
        _playedInBackground = false;
        unawaited(_maybeShowBatteryTipOnce());
      }
    }
  }

  Future<void> _maybePromptNotificationPermission() async {
    if (!Platform.isAndroid || _notifDialogOpen || !mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs.getBool(_kNotifPrompted) == true) return;

    try {
      final status = await Permission.notification.status;
      if (status.isGranted) {
        await prefs.setBool(_kNotifPrompted, true);
        return;
      }
      if (!mounted) return;
      _notifDialogOpen = true;
      await prefs.setBool(_kNotifPrompted, true);
      if (!mounted) {
        _notifDialogOpen = false;
        return;
      }

      final allow = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(AppStrings.notifPermTitle),
          content: const Text(AppStrings.notifPermBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text(AppStrings.notifPermNotNow),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(AppStrings.notifPermAllow),
            ),
          ],
        ),
      );
      _notifDialogOpen = false;

      if (allow == true) {
        final result = await Permission.notification.request();
        if (!result.isGranted && mounted) {
          showPrumoSnack(context, AppStrings.notifPermDeniedHint);
        }
      } else if (allow == false && mounted) {
        showPrumoSnack(context, AppStrings.notifPermDeniedHint);
      }
    } catch (_) {
      _notifDialogOpen = false;
    }
  }

  Future<void> _maybeShowBatteryTipOnce() async {
    if (!Platform.isAndroid || !mounted) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs.getBool(_kBatteryTipShown) == true) return;

    final unrestricted = await SystemChannel.isIgnoringBatteryOptimizations();
    if (unrestricted) {
      await prefs.setBool(_kBatteryTipShown, true);
      return;
    }
    await prefs.setBool(_kBatteryTipShown, true);
    if (!mounted) return;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.batteryTipTitle),
        content: const Text(AppStrings.batteryTipBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.batteryTipDismiss),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.batteryTipOpenSettings),
          ),
        ],
      ),
    );
    if (openSettings == true && mounted) {
      unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const PlaybackSettingsPage()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<int>>(sleepTimerFinishedProvider, (prev, next) {
      final count = next.asData?.value ?? 0;
      if (count > 0 && count != prev?.asData?.value) {
        showPrumoSnack(context, AppStrings.sleepTimerFinished);
      }
    });

    ref.listen<AsyncValue<bool>>(isPlayingProvider, (prev, next) {
      final wasPlaying = prev?.asData?.value ?? false;
      final isNowPlaying = next.asData?.value ?? false;
      if (!wasPlaying && isNowPlaying) {
        unawaited(_maybePromptNotificationPermission());
      }
    });

    ref.listen<AsyncValue<String>>(playerMessageProvider, (_, next) {
      final msg = next.asData?.value;
      if (msg != null && msg.isNotEmpty) {
        final cur = ref.read(currentTrackProvider).asData?.value;
        final isPlaying = ref.read(isPlayingProvider).asData?.value ?? false;
        final showRetry = cur != null &&
            cur.isOnline &&
            !isPlaying &&
            msg != AppStrings.exploreYoutubeBlockedNotice;
        if (showRetry) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(msg),
                action: SnackBarAction(
                  label: AppStrings.onlinePlayFailedRetry,
                  onPressed: () {
                    unawaited(
                      ref.read(playerServiceProvider).retryCurrentOnlineTrack(),
                    );
                  },
                ),
              ),
            );
        } else {
          showPrumoSnack(context, msg);
        }
      }
    });

    final showProfile = ref.watch(
      lastfmSettingsProvider.select((s) => s.showProfileTab),
    );
    final showExplore = ref.watch(
      playbackSettingsProvider.select((s) => s.onlineListeningEnabled),
    );
    final rawTabId = ref.watch(currentTabProvider);

    final visibleEntries = [
      for (final entry in _allTabEntries)
        if ((entry.$1 != AppTab.explore || showExplore) &&
            (entry.$1 != AppTab.profile || showProfile))
          entry,
    ];
    final activeVisibleIdx = visibleEntries.indexWhere((e) => e.$1 == rawTabId);
    final resolvedTabId =
        activeVisibleIdx >= 0 ? rawTabId : AppTab.nowPlaying;
    final navBarIndex = activeVisibleIdx >= 0 ? activeVisibleIdx : 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: Column(
                children: [
                  const TopBar(),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: IndexedStack(
                      index: resolvedTabId,
                      children: const [
                        NowPlayingPage(),
                        LibraryPage(),
                        ExplorePage(),
                        LyricsPage(),
                        ProfilePage(),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (resolvedTabId != AppTab.nowPlaying) ...[
                    const MiniPlayer(),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  PrumoNavBar(
                    labels: [for (final e in visibleEntries) e.$2],
                    currentIndex: navBarIndex,
                    onSelected: (i) => ref
                        .read(currentTabProvider.notifier)
                        .select(visibleEntries[i].$1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
