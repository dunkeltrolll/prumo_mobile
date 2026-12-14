import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_sheet.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';

/// Abre o painel da Fila em bottom sheet arrastável (ver 02-fila.png).
Future<void> showQueueSheet(BuildContext context) {
  return showGlassSheet<void>(
    context,
    isScrollControlled: true,
    builder: (_) => const _QueueSheetContent(),
  );
}

class _QueueSheetContent extends ConsumerWidget {
  const _QueueSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final queue = ref.watch(queueProvider).asData?.value;
    final current = queue?.currentTrack;
    final upNext = queue?.upNext ?? const <Track>[];
    final totalCount = queue?.tracks.length ?? 0;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabeçalho: "Fila" + "N faixas"
              Row(
                children: [
                  Text(AppStrings.queueTitle, style: AppText.headline(p)),
                  const Spacer(),
                  Text(
                    formatTrackCount(totalCount),
                    style: AppText.caption(p),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // TOCANDO AGORA
              if (current != null) ...[
                const SectionLabel(AppStrings.nowPlayingLabel),
                const SizedBox(height: AppSpacing.xs),
                _CurrentQueueTile(track: current),
                const SizedBox(height: AppSpacing.lg),
              ],

              // A SEGUIR · arraste para reordenar + botão Salvar
              SectionLabel(
                AppStrings.upNextLabel,
                suffix: AppStrings.dragToReorder,
                trailing: PillChip(
                  label: AppStrings.save,
                  variant: PillChipVariant.accent,
                  onTap: () => showPrumoSnack(
                    context,
                    AppStrings.savePlaylistSoon,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Lista reordenável ou estado vazio
              Expanded(
                child: upNext.isEmpty
                    ? const EmptyState(
                        message: AppStrings.queueEmpty,
                        mascotSize: AppSizes.mascotSmall,
                      )
                    : ReorderableListView.builder(
                        scrollController: scrollController,
                        buildDefaultDragHandles: false,
                        proxyDecorator: (child, index, animation) => Material(
                          color: Colors.transparent,
                          elevation: 6,
                          borderRadius: BorderRadius.circular(AppRadii.small),
                          child: child,
                        ),
                        itemCount: upNext.length,
                        onReorderItem: (oldIndex, newIndex) => ref
                            .read(playerServiceProvider)
                            .reorderUpNext(oldIndex, newIndex),
                        itemBuilder: (context, index) {
                          final track = upNext[index];
                          final absIndex = (queue?.currentIndex ?? 0) + 1 + index;
                          return _UpNextTile(
                            key: ValueKey('${track.id}_$index'),
                            index: index,
                            track: track,
                            onTap: () => ref
                                .read(playerServiceProvider)
                                .skipToIndex(absIndex),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CurrentQueueTile extends StatelessWidget {
  const _CurrentQueueTile({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: p.gold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(color: p.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.play_arrow_rounded,
            size: AppSizes.iconSm,
            color: p.gold,
          ),
          const SizedBox(width: AppSpacing.xs),
          TrackArtwork(
            coverPath: track.coverPath,
            size: 42,
            radius: AppRadii.small - 2,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  _subtitle(track),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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

class _UpNextTile extends StatelessWidget {
  const _UpNextTile({
    super.key,
    required this.index,
    required this.track,
    required this.onTap,
  });

  final int index;
  final Track track;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxs,
          vertical: AppSpacing.xs + 1,
        ),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.xs,
                ),
                child: Icon(
                  Icons.drag_indicator_rounded,
                  size: AppSizes.iconSm,
                  color: p.textTertiary,
                ),
              ),
            ),
            TrackArtwork(
              coverPath: track.coverPath,
              size: 42,
              radius: AppRadii.small - 2,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    _subtitle(track),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(p),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _subtitle(Track track) {
  final dur = track.durationMs > 0 ? formatDuration(track.duration) : '--:--';
  return '${track.artist} · $dur';
}
