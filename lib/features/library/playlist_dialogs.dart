import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_sheet.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/track.dart';
import 'providers/library_providers.dart';

/// Diálogo para criar uma nova playlist. Retorna o ID criado ou null.
Future<int?> showCreatePlaylistDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final name = await _showNameDialog(
    context,
    title: AppStrings.newPlaylist,
    confirmLabel: AppStrings.create,
  );
  if (name == null || name.trim().isEmpty) return null;
  return ref.read(playlistRepositoryProvider).createPlaylist(name.trim());
}

/// Diálogo para renomear uma playlist existente.
Future<String?> showRenamePlaylistDialog(
  BuildContext context,
  WidgetRef ref,
  PlaylistSummary playlist,
) async {
  final name = await _showNameDialog(
    context,
    title: AppStrings.renamePlaylist,
    confirmLabel: AppStrings.save,
    initialValue: playlist.name,
  );
  if (name == null || name.trim().isEmpty) return null;
  await ref
      .read(playlistRepositoryProvider)
      .renamePlaylist(playlist.id, name.trim());
  return name.trim();
}

/// Diálogo de confirmação para apagar uma playlist.
Future<bool> showDeletePlaylistDialog(
  BuildContext context,
  WidgetRef ref,
  PlaylistSummary playlist,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      final p = ctx.palette;
      return Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          color: p.sheetFill,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(AppStrings.deletePlaylistTitle, style: AppText.title(p)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${playlist.name}\n\n${AppStrings.deletePlaylistBody}',
                style: AppText.bodySecondary(p),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(
                      AppStrings.cancel,
                      style: AppText.button(p.textSecondary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentPink,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: Text(
                      AppStrings.delete,
                      style: AppText.button(Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (confirmed == true) {
    await ref.read(playlistRepositoryProvider).deletePlaylist(playlist.id);
    return true;
  }
  return false;
}

/// Diálogo estilo Spotify quando a música já existe na playlist.
/// Retorna `true` se o usuário escolher "Adicionar mesmo assim", `false` caso contrário.
Future<bool> showDuplicateTrackInPlaylistDialog(
  BuildContext context, {
  required String playlistName,
}) async {
  final res = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) {
      final p = ctx.palette;
      return Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          color: p.sheetFill,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Já adicionado',
                style: AppText.title(p).copyWith(fontSize: 20),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Isso já está na sua playlist "$playlistName".',
                style: AppText.bodySecondary(p),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        'Adicionar mesmo assim',
                        textAlign: TextAlign.center,
                        style: AppText.button(p.textPrimary).copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.gold,
                      foregroundColor: AppColors.onGold,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm + 2,
                      ),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text(
                      'Não adicionar',
                      style: AppText.button(AppColors.onGold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return res == true;
}

/// Bottom sheet seletor de playlists para adicionar [track].
Future<void> showAddToPlaylistSheet(
  BuildContext context,
  Track track,
) {
  return showGlassSheet<void>(
    context,
    builder: (_) => _AddToPlaylistSheet(track: track),
  );
}

class _AddToPlaylistSheet extends ConsumerWidget {
  const _AddToPlaylistSheet({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final rootContext = Navigator.of(context).context;
    final playlistsAsync = ref.watch(userPlaylistsProvider);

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
          Text(AppStrings.addToPlaylist, style: AppText.title(p)),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            borderRadius: BorderRadius.circular(AppRadii.small),
            onTap: () async {
              Navigator.of(context).pop();
              final id = await showCreatePlaylistDialog(rootContext, ref);
              if (id != null) {
                await ref
                    .read(playlistRepositoryProvider)
                    .addTrack(id, track.id);
                if (rootContext.mounted) {
                  showPrumoSnack(rootContext, AppStrings.addedToPlaylist);
                }
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.md - 2,
              ),
              child: Row(
                children: [
                  Icon(Icons.add_rounded, color: p.accentSoft),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    AppStrings.newPlaylistEllipsis,
                    style: AppText.body(p).copyWith(
                      color: p.accentSoft,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(color: p.glassBorder, height: AppSpacing.md),
          playlistsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (playlists) => ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: playlists.length,
                itemBuilder: (ctx, i) {
                  final pl = playlists[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    onTap: () async {
                      final repo = ref.read(playlistRepositoryProvider);
                      final alreadyIn =
                          await repo.containsTrack(pl.id, track.id);
                      if (alreadyIn) {
                        if (!ctx.mounted) return;
                        final addAnyway =
                            await showDuplicateTrackInPlaylistDialog(
                          ctx,
                          playlistName: pl.name,
                        );
                        if (!addAnyway) return;
                      }
                      await repo.addTrack(pl.id, track.id);
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      if (rootContext.mounted) {
                        showPrumoSnack(rootContext, AppStrings.addedToPlaylist);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          TrackArtwork(
                            coverPath: pl.coverPath,
                            size: 40,
                            radius: AppRadii.small,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              pl.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(p),
                            ),
                          ),
                          Text('${pl.trackCount}', style: AppText.caption(p)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<String?> _showNameDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initialValue = '',
}) {
  final controller = TextEditingController(text: initialValue);
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) {
      final p = ctx.palette;
      return Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          color: p.sheetFill,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppText.title(p)),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                style: AppText.body(p),
                textInputAction: TextInputAction.done,
                onSubmitted: (v) => Navigator.of(ctx).pop(v),
                decoration: InputDecoration(
                  hintText: AppStrings.playlistNameHint,
                  hintStyle: AppText.bodySecondary(p),
                  filled: true,
                  fillColor: p.glassFill,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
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
                    borderSide: BorderSide(color: p.accent),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(
                      AppStrings.cancel,
                      style: AppText.button(p.textSecondary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(controller.text),
                    child: Text(
                      confirmLabel,
                      style: AppText.button(Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
