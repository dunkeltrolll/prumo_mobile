import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_sheet.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';
import 'playlist_dialogs.dart';
import 'providers/library_providers.dart';
import 'track_properties_page.dart';

/// Menu da faixa ao pressionar e segurar (ver 07-biblioteca-menu.png).
///
/// Se [playlistId] for informado (aberto dentro de uma playlist do usuário),
/// exibe também "Remover da playlist".
Future<void> showTrackMenuSheet(
  BuildContext context,
  Track track, {
  int? playlistId,
}) {
  return showGlassSheet<void>(
    context,
    builder: (_) => _TrackMenuSheet(track: track, playlistId: playlistId),
  );
}

class _TrackMenuSheet extends ConsumerWidget {
  const _TrackMenuSheet({
    required this.track,
    required this.playlistId,
  });

  final Track track;
  final int? playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final rootContext = Navigator.of(context).context;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cabeçalho compacto com a faixa selecionada
          Row(
            children: [
              TrackArtwork(
                coverPath: track.coverPath,
                size: 44,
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
                      style: AppText.body(p)
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${track.artist} — ${track.album}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(p),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(color: p.glassBorder, height: AppSpacing.lg),

          _ActionRow(
            label: AppStrings.playNext,
            icon: Icons.queue_play_next_rounded,
            onTap: () {
              Navigator.of(context).pop();
              ref.read(playerServiceProvider).insertNext(track);
              showPrumoSnack(rootContext, AppStrings.playNextToast);
            },
          ),
          _ActionRow(
            label: AppStrings.addToPlaylist,
            icon: Icons.playlist_add_rounded,
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: p.textSecondary,
            ),
            onTap: () {
              Navigator.of(context).pop();
              showAddToPlaylistSheet(rootContext, track);
            },
          ),
          _ActionRow(
            label: track.isFavorite
                ? AppStrings.unfavorite
                : AppStrings.favorite,
            icon: track.isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: track.isFavorite ? AppColors.accentPink : null,
            onTap: () {
              Navigator.of(context).pop();
              ref.read(playerServiceProvider).toggleFavorite(track);
            },
          ),
          if (track.isOnline)
            _ActionRow(
              label: AppStrings.exploreDownloadToDevice,
              icon: Icons.download_rounded,
              onTap: () {
                Navigator.of(context).pop();
                ref.read(downloadServiceProvider).enqueueTrack(track);
                showPrumoSnack(rootContext, AppStrings.downloaderAddedToast);
              },
            ),
          if (playlistId != null)
            _ActionRow(
              label: AppStrings.removeFromPlaylist,
              icon: Icons.remove_circle_outline_rounded,
              onTap: () {
                Navigator.of(context).pop();
                ref
                    .read(playlistRepositoryProvider)
                    .removeTrack(playlistId!, track.id);
                showPrumoSnack(rootContext, AppStrings.removedFromPlaylist);
              },
            ),
          _ActionRow(
            label: AppStrings.propertiesEllipsis,
            icon: Icons.info_outline_rounded,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(rootContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => TrackPropertiesPage(track: track),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.small),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md - 2,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconMd, color: iconColor ?? p.textPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: AppText.itemTitle(p)),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
