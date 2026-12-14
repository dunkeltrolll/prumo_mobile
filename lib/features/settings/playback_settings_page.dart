import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_label.dart';
import '../../data/platform/system_channel.dart';
import '../../domain/models/playback_settings.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';
import 'providers/settings_providers.dart';

/// Configurações > Reprodução (22-config-reproducao-1/2/3.png adaptada ao Android).
class PlaybackSettingsPage extends ConsumerStatefulWidget {
  const PlaybackSettingsPage({super.key});

  @override
  ConsumerState<PlaybackSettingsPage> createState() =>
      _PlaybackSettingsPageState();
}

class _PlaybackSettingsPageState extends ConsumerState<PlaybackSettingsPage>
    with WidgetsBindingObserver {
  late final TextEditingController _thresholdCtrl;
  PlayCountMode? _syncedMode;
  bool? _batteryUnrestricted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = ref.read(playbackSettingsProvider);
    _syncedMode = s.playCountMode;
    _thresholdCtrl = TextEditingController(
      text: s.playCountMode == PlayCountMode.seconds
          ? '${s.playCountSeconds}'
          : '${s.playCountPercent}',
    );
    unawaited(_refreshBatteryStatus());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _thresholdCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshBatteryStatus());
    }
  }

  Future<void> _refreshBatteryStatus() async {
    final allowed = await SystemChannel.isIgnoringBatteryOptimizations();
    if (mounted) {
      setState(() => _batteryUnrestricted = allowed);
    }
  }

  void _syncController(PlaybackSettings s) {
    if (_syncedMode != s.playCountMode) {
      _syncedMode = s.playCountMode;
      _thresholdCtrl.text = s.playCountMode == PlayCountMode.seconds
          ? '${s.playCountSeconds}'
          : '${s.playCountPercent}';
    }
  }

  void _commitThreshold(PlaybackSettings s) {
    final parsed = int.tryParse(_thresholdCtrl.text.trim());
    final notifier = ref.read(playbackSettingsProvider.notifier);
    if (s.playCountMode == PlayCountMode.seconds) {
      final clamped = (parsed ?? s.playCountSeconds).clamp(5, 600);
      notifier.update((cur) => cur.copyWith(playCountSeconds: clamped));
      _thresholdCtrl.text = '$clamped';
    } else {
      final clamped = (parsed ?? s.playCountPercent).clamp(10, 100);
      notifier.update((cur) => cur.copyWith(playCountPercent: clamped));
      _thresholdCtrl.text = '$clamped';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = ref.watch(playbackSettingsProvider);
    final notifier = ref.read(playbackSettingsProvider.notifier);
    _syncController(s);

    final isSeconds = s.playCountMode == PlayCountMode.seconds;

    return SubpageScaffold(
      title: AppStrings.sectionPlayback,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          // CONTAR EXECUÇÃO APÓS
          const SectionLabel(AppStrings.playbackCountAfterSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RadioRow(
                  label: AppStrings.playbackCountSeconds,
                  selected: isSeconds,
                  onTap: () => notifier.update(
                    (cur) => cur.copyWith(playCountMode: PlayCountMode.seconds),
                  ),
                ),
                _RadioRow(
                  label: AppStrings.playbackCountPercent,
                  selected: !isSeconds,
                  onTap: () => notifier.update(
                    (cur) =>
                        cur.copyWith(playCountMode: PlayCountMode.percentage),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    SizedBox(
                      width: 88,
                      child: TextField(
                        controller: _thresholdCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.sm,
                          ),
                          filled: true,
                          fillColor: p.chipFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.small),
                            borderSide: BorderSide(color: p.glassBorder),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.small),
                            borderSide: BorderSide(color: p.glassBorder),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.small),
                            borderSide: BorderSide(color: p.accent, width: 1.5),
                          ),
                        ),
                        onSubmitted: (_) => _commitThreshold(s),
                        onTapOutside: (_) {
                          FocusScope.of(context).unfocus();
                          _commitThreshold(s);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      isSeconds ? 'segundos' : '%',
                      style: AppText.body(p),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isSeconds
                      ? AppStrings.playbackCountSecondsDesc
                      : AppStrings.playbackCountPercentDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ALEATÓRIO
          const SectionLabel(AppStrings.playbackShuffleSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RadioRow(
                  label: AppStrings.playbackShuffleTrack,
                  selected: s.shuffleScope == ShuffleScope.track,
                  onTap: () {
                    notifier.update(
                      (cur) => cur.copyWith(shuffleScope: ShuffleScope.track),
                    );
                    unawaited(
                      ref
                          .read(playerServiceProvider)
                          .onShuffleScopeChanged(ShuffleScope.track),
                    );
                  },
                ),
                _RadioRow(
                  label: AppStrings.playbackShuffleAlbum,
                  selected: s.shuffleScope == ShuffleScope.album,
                  onTap: () {
                    notifier.update(
                      (cur) => cur.copyWith(shuffleScope: ShuffleScope.album),
                    );
                    unawaited(
                      ref
                          .read(playerServiceProvider)
                          .onShuffleScopeChanged(ShuffleScope.album),
                    );
                  },
                ),
                _RadioRow(
                  label: AppStrings.playbackShuffleArtist,
                  selected: s.shuffleScope == ShuffleScope.artist,
                  onTap: () {
                    notifier.update(
                      (cur) => cur.copyWith(shuffleScope: ShuffleScope.artist),
                    );
                    unawaited(
                      ref
                          .read(playerServiceProvider)
                          .onShuffleScopeChanged(ShuffleScope.artist),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(AppStrings.playbackShuffleDesc, style: AppText.caption(p)),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // REPLAYGAIN (tags do arquivo)
          const SectionLabel(AppStrings.playbackReplayGainSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RadioRow(
                  label: AppStrings.playbackReplayGainOff,
                  selected: s.replayGainMode == ReplayGainMode.off,
                  onTap: () {
                    notifier.update(
                      (cur) => cur.copyWith(replayGainMode: ReplayGainMode.off),
                    );
                    unawaited(
                      ref.read(playerServiceProvider).refreshAudioEffects(),
                    );
                  },
                ),
                _RadioRow(
                  label: AppStrings.playbackReplayGainTrack,
                  selected: s.replayGainMode == ReplayGainMode.track,
                  onTap: () {
                    notifier.update(
                      (cur) =>
                          cur.copyWith(replayGainMode: ReplayGainMode.track),
                    );
                    unawaited(
                      ref.read(playerServiceProvider).refreshAudioEffects(),
                    );
                  },
                ),
                _RadioRow(
                  label: AppStrings.playbackReplayGainAlbum,
                  selected: s.replayGainMode == ReplayGainMode.album,
                  onTap: () {
                    notifier.update(
                      (cur) =>
                          cur.copyWith(replayGainMode: ReplayGainMode.album),
                    );
                    unawaited(
                      ref.read(playerServiceProvider).refreshAudioEffects(),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackReplayGainDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          const SectionLabel(AppStrings.playbackGaplessSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.playbackGaplessTitle,
                  value: s.gaplessEnabled,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(gaplessEnabled: v)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackGaplessDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          const SectionLabel(AppStrings.playbackCrossfadeSection),
          const SizedBox(height: AppSpacing.sm),
          const SectionLabel(AppStrings.playbackCrossfadeSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.playbackCrossfadeSection,
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      s.crossfadeSeconds == 0
                          ? AppStrings.playbackCrossfadeOff
                          : '${s.crossfadeSeconds} s',
                      style: AppText.body(p).copyWith(
                        color: s.crossfadeSeconds > 0 ? p.gold : p.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: s.crossfadeSeconds.toDouble(),
                  min: 0,
                  max: 12,
                  divisions: 12,
                  activeColor: p.gold,
                  onChanged: (v) {
                    final sec = v.round();
                    notifier.update((cur) => cur.copyWith(crossfadeSeconds: sec));
                    ref.read(playerServiceProvider).refreshCrossfadeSetting();
                  },
                ),
                Text(
                  AppStrings.playbackCrossfadeActiveDesc,
                  style: AppText.caption(p),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: 'Mix automático fora de playlists',
                  value: s.autoMixEverywhere,
                  onChanged: (v) {
                    notifier.update((cur) => cur.copyWith(autoMixEverywhere: v));
                    ref.read(playerServiceProvider).refreshCrossfadeSetting();
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Aplica transições estilo DJ (curvas, EQ e ritmo) automaticamente '
                  'em filas fora de playlists, ordenando por harmonia e analisando '
                  'BPM/tom em segundo plano.',
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // LETRAS
          const SectionLabel(AppStrings.playbackLyricsSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.playbackFetchLyricsTitle,
                  value: s.fetchLyricsOnline,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(fetchLyricsOnline: v)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackFetchLyricsDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // BIOGRAFIA
          const SectionLabel(AppStrings.playbackBioSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.playbackFetchBioTitle,
                  value: s.fetchBioOnline,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(fetchBioOnline: v)),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.playbackAutoTranslateBioTitle,
                  value: s.autoTranslateBio,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(autoTranslateBio: v)),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                Text(
                  AppStrings.playbackLastfmMovedNote,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // OUVIR ONLINE (22-config-reproducao-3.png)
          const SectionLabel(AppStrings.playbackOnlineSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.playbackOnlineTitle,
                  value: s.onlineListeningEnabled,
                  onChanged: (v) => notifier.update(
                    (cur) => cur.copyWith(onlineListeningEnabled: v),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackOnlineDesc,
                  style: AppText.caption(p),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.playbackOnlineWifiOnlyTitle,
                  value: s.onlineWifiOnly,
                  onChanged: (v) => notifier.update(
                    (cur) => cur.copyWith(onlineWifiOnly: v),
                  ),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.playbackDownloadWifiOnlyTitle,
                  value: s.downloadWifiOnly,
                  onChanged: (v) => notifier.update(
                    (cur) => cur.copyWith(downloadWifiOnly: v),
                  ),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.playbackYoutubeExperimentalTitle,
                  value: s.youtubeExperimentalEnabled,
                  onChanged: (v) => notifier.update(
                    (cur) => cur.copyWith(youtubeExperimentalEnabled: v),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackYoutubeExperimentalDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ABRIR NA ÚLTIMA MÚSICA
          const SectionLabel(AppStrings.playbackRestoreSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.playbackRestoreTitle,
                  value: s.restoreLastSession,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(restoreLastSession: v)),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.playbackRestoreDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // REPRODUÇÃO EM SEGUNDO PLANO (ECONOMIA DE BATERIA / SAMSUNG)
          const SectionLabel(AppStrings.playbackBgSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.playbackBgDesc,
                        style: AppText.caption(p),
                      ),
                    ),
                    if (_batteryUnrestricted != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      PillChip(
                        label: _batteryUnrestricted!
                            ? AppStrings.playbackBgAllowedBadge
                            : AppStrings.playbackBgRestrictedBadge,
                        variant: _batteryUnrestricted!
                            ? PillChipVariant.accent
                            : PillChipVariant.neutral,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                PillChip(
                  label: AppStrings.playbackBgAllowButton,
                  icon: Icons.battery_charging_full_rounded,
                  expand: true,
                  height: AppSizes.chipHeight + 8,
                  variant: _batteryUnrestricted == true
                      ? PillChipVariant.neutral
                      : PillChipVariant.accent,
                  onTap: () async {
                    await SystemChannel.requestIgnoreBatteryOptimizations();
                    await _refreshBatteryStatus();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.playbackBgSamsungTip,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: selected ? p.accent : p.textSecondary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppText.body(p).copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Switch(
          value: value,
          activeTrackColor: p.accent,
          activeThumbColor: Colors.white,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
