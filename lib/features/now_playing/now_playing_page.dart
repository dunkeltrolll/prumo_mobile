import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/player_color_palette.dart';
import '../../core/utils/format.dart';
import '../../core/utils/playback_rules.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/primary_play_button.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/lastfm_settings.dart';
import '../../domain/models/playback_context.dart';
import '../../domain/models/track.dart';
import '../biography/biography_page.dart';
import '../menu/menu_sheet.dart';
import '../queue/queue_sheet.dart';
import '../settings/providers/settings_providers.dart';
import 'providers/player_providers.dart';

/// Tela "Tocando" (01-tocando.png adaptada para retrato).
///
/// Dimensiona capa, card e controles para caber tudo sem rolar em telas
/// 720x1600 (360dp de largura), mantendo `SingleChildScrollView` apenas
/// como segurança em telas ainda menores.
class NowPlayingPage extends ConsumerWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider).asData?.value;

    if (track == null) {
      return const EmptyState(
        message: AppStrings.nothingPlaying,
        hint: AppStrings.nothingPlayingHint,
      );
    }

    final motion = context.motion;
    final visual = ref.watch(visualSettingsProvider);
    final effectiveDominant =
        track.dominantColor ?? CoverColorCache.getCached(track.coverPath);
    final dyn = PlayerColorPalette.resolve(
      dominantColor: effectiveDominant,
      visual: visual,
      themePalette: context.palette,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Reserva espaço aproximado para o card de info (~158dp) + controles (~136dp) + folgas.
        final availableForCover = constraints.maxHeight - 316;
        final widthBased = constraints.maxWidth * 0.65;
        final coverSize = math
            .min(widthBased, availableForCover)
            .clamp(132.0, 260.0);
        final compact = constraints.maxHeight < 580;

        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Capa grande centralizada com transição suave.
                Padding(
                  padding: EdgeInsets.only(top: compact ? 2 : AppSpacing.xs),
                  child: AnimatedSwitcher(
                    duration: motion.normal,
                    child: TrackArtwork(
                      key: ValueKey('${track.id}_${track.coverPath}'),
                      coverPath: track.coverPath,
                      size: coverSize,
                      radius: AppRadii.cover,
                      shadow: true,
                    ),
                  ),
                ),

                SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),

                // Card de informações + chips em linha + botão da Fila.
                _TrackInfoCard(track: track, compact: compact),

                SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md),

                // Barra de progresso + controles de reprodução.
                GlassCard(
                  radius: AppRadii.card,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    compact ? AppSpacing.xs : AppSpacing.sm,
                    AppSpacing.md,
                    compact ? AppSpacing.sm : AppSpacing.md,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ProgressSection(
                        fallbackDurationMs: track.durationMs,
                        accentColor: dyn.accent,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      _TransportControls(
                        compact: compact,
                        accentColor: dyn.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TrackInfoCard extends ConsumerWidget {
  const _TrackInfoCard({required this.track, required this.compact});

  final Track track;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final visual = ref.watch(visualSettingsProvider);
    final countSource = ref.watch(
      lastfmSettingsProvider.select((s) => s.countSource),
    );
    final displayedPlays = countSource == PlayCountSource.imported
        ? track.lastfmPlayCount
        : track.playCount;
    final bitrateLabel = PlaybackRules.formatBitrateSampleRate(
      bitrate: track.bitrate,
      sampleRate: track.sampleRate,
    );

    return GlassCard(
      radius: AppRadii.card,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: compact ? AppSpacing.md : AppSpacing.md + 2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionLabel(
            AppStrings.nowPlayingLabel,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _SleepTimerBadge(),
                PillChip(
                  label: AppStrings.queueTitle,
                  icon: Icons.queue_music_rounded,
                  onTap: () => showQueueSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: compact
                ? AppText.title(p).copyWith(fontSize: 20)
                : AppText.headline(p).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 2),
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BiographyPage(
                  artistName: track.artist,
                  albumName: track.album,
                  albumCoverPath: track.coverPath,
                  albumDominantColor: track.dominantColor,
                ),
              ),
            ),
            child: Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(p).copyWith(
                color: p.accentSoft,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            track.album,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(p),
          ),
          SizedBox(height: compact ? AppSpacing.sm : AppSpacing.md - 2),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (visual.cardShowYear && track.year != null)
                PillChip(label: '${track.year}'),
              if (visual.cardShowCodec) PillChip(label: track.codec),
              if (visual.cardShowBitrate && bitrateLabel != null)
                PillChip(label: bitrateLabel),
              if (visual.cardShowPlayCount)
                PillChip(
                  label: formatPlayCount(displayedPlays),
                  variant: PillChipVariant.gold,
                ),
              PillChip(
                icon: track.isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor:
                    track.isFavorite ? AppColors.accentPink : p.textPrimary,
                onTap: () =>
                    ref.read(playerServiceProvider).toggleFavorite(track),
              ),
              PillChip(
                label: switch (track.source) {
                  'local' => AppStrings.sourceLocal,
                  'youtube' => AppStrings.sourceYoutube,
                  'soundcloud' => AppStrings.sourceSoundCloud,
                  _ => track.source,
                },
                icon: track.source == 'local'
                    ? Icons.folder_rounded
                    : Icons.cloud_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Indicador discreto do timer para dormir, isolado em [RepaintBoundary]
/// para atualizar apenas a pílula a cada segundo sem reconstruir a tela toda.
class _SleepTimerBadge extends ConsumerWidget {
  const _SleepTimerBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleep = ref.watch(sleepTimerProvider).asData?.value;
    if (sleep == null || !sleep.isActive) return const SizedBox.shrink();

    final label = sleep.endOfTrack
        ? AppStrings.sleepTimerEndOfTrack
        : formatDuration(Duration(seconds: sleep.remainingSeconds ?? 0));

    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.xs),
        child: PillChip(
          icon: Icons.bedtime_rounded,
          label: label,
          variant: PillChipVariant.accent,
          onTap: () => showMenuSheet(context),
        ),
      ),
    );
  }
}

class _ProgressSection extends ConsumerStatefulWidget {
  const _ProgressSection({
    required this.fallbackDurationMs,
    required this.accentColor,
  });

  final int fallbackDurationMs;
  final Color accentColor;

  @override
  ConsumerState<_ProgressSection> createState() => _ProgressSectionState();
}

class _ProgressSectionState extends ConsumerState<_ProgressSection> {
  double? _dragMs;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pos = ref.watch(positionProvider).asData?.value ?? Duration.zero;
    final dur = ref.watch(durationProvider).asData?.value;
    final totalMs = (dur?.inMilliseconds ?? 0) > 0
        ? dur!.inMilliseconds
        : widget.fallbackDurationMs;
    final maxMs = totalMs > 0 ? totalMs.toDouble() : 1.0;
    final currentMs =
        (_dragMs ?? pos.inMilliseconds.toDouble()).clamp(0.0, maxMs);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 5,
            trackShape: _GradientTrackShape(
              startColor: widget.accentColor,
              endColor: p.gold,
              inactiveColor: p.chipFill,
            ),
            thumbColor: p.gold,
            overlayColor: p.gold.withValues(alpha: 0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          ),
          child: Slider(
            value: currentMs,
            min: 0,
            max: maxMs,
            onChanged: totalMs > 0 ? (v) => setState(() => _dragMs = v) : null,
            onChangeEnd: totalMs > 0
                ? (v) {
                    setState(() => _dragMs = null);
                    ref
                        .read(playerServiceProvider)
                        .seek(Duration(milliseconds: v.round()));
                  }
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          child: Row(
            children: [
              Text(
                formatDuration(Duration(milliseconds: currentMs.round())),
                style: AppText.caption(p).copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                totalMs > 0
                    ? formatDuration(Duration(milliseconds: totalMs))
                    : '--:--',
                style: AppText.caption(p).copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TransportControls extends ConsumerWidget {
  const _TransportControls({
    required this.compact,
    required this.accentColor,
  });

  final bool compact;
  final Color accentColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final isPlaying = ref.watch(isPlayingProvider).asData?.value ?? false;
    final resolving = ref.watch(resolvingOnlineProvider).asData?.value ?? false;
    final buffering = ref.watch(isBufferingProvider).asData?.value ?? false;
    final queue = ref.watch(queueProvider).asData?.value;
    final currentTrack = queue?.currentTrack;
    final showSpinner = FullPlayerRules.shouldShowPlaySpinner(
      isOnlineTrack: currentTrack?.isOnline ?? false,
      isResolvingOnline: resolving,
      isBuffering: buffering,
      isPlaying: isPlaying,
    );
    final shuffle = queue?.shuffle ?? false;
    final repeat = queue?.repeatMode ?? PrumoRepeatMode.off;
    final service = ref.read(playerServiceProvider);

    final repeatIcon = repeat == PrumoRepeatMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;

    final playSize = compact ? AppSizes.playButton - 8 : AppSizes.playButton;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: AppStrings.shuffleTooltip,
          onPressed: service.toggleShuffle,
          icon: Icon(
            Icons.shuffle_rounded,
            size: AppSizes.iconMd,
            color: shuffle ? accentColor : p.textSecondary,
          ),
        ),
        IconButton(
          tooltip: AppStrings.previousTooltip,
          onPressed: service.skipToPrevious,
          icon: Icon(
            Icons.skip_previous_rounded,
            size: AppSizes.iconLg + 2,
            color: p.textPrimary,
          ),
        ),
        if (showSpinner)
          Container(
            width: playSize,
            height: playSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.gold,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: p.onGold,
              ),
            ),
          )
        else
          PrimaryPlayButton(
            isPlaying: isPlaying,
            onPressed: service.togglePlayPause,
            size: playSize,
          ),
        IconButton(
          tooltip: AppStrings.nextTooltip,
          onPressed: service.skipToNext,
          icon: Icon(
            Icons.skip_next_rounded,
            size: AppSizes.iconLg + 2,
            color: p.textPrimary,
          ),
        ),
        IconButton(
          tooltip: AppStrings.repeatTooltip,
          onPressed: service.cycleRepeatMode,
          icon: Icon(
            repeatIcon,
            size: AppSizes.iconMd,
            color: repeat == PrumoRepeatMode.off ? p.textSecondary : p.accent,
          ),
        ),
      ],
    );
  }
}

/// Trilha do slider com degradê roxo → dourado, como em 01-tocando.png.
class _GradientTrackShape extends RoundedRectSliderTrackShape {
  const _GradientTrackShape({
    required this.startColor,
    required this.endColor,
    required this.inactiveColor,
  });

  final Color startColor;
  final Color endColor;
  final Color inactiveColor;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final radius = Radius.circular(rect.height / 2);

    final inactivePaint = Paint()..color = inactiveColor;
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, radius),
      inactivePaint,
    );

    final activeRight = thumbCenter.dx.clamp(rect.left, rect.right);
    if (activeRight > rect.left) {
      final activeRect = Rect.fromLTRB(
        rect.left,
        rect.top,
        activeRight,
        rect.bottom,
      );
      final activePaint = Paint()
        ..shader = LinearGradient(
          colors: [startColor, endColor],
        ).createShader(activeRect);
      context.canvas.drawRRect(
        RRect.fromRectAndRadius(activeRect, radius),
        activePaint,
      );
    }
  }
}
