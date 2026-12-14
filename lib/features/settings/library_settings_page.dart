import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../domain/models/library_models.dart';
import '../library/folder_import_flow.dart';
import '../library/providers/library_providers.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';

/// Configurações > Biblioteca: gerencia pastas adicionadas e reescaneamento.
class LibrarySettingsPage extends ConsumerWidget {
  const LibrarySettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final foldersAsync = ref.watch(musicFoldersProvider);

    return SubpageScaffold(
      title: AppStrings.sectionLibrary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          const SectionLabel(AppStrings.foldersHeader),
          const SizedBox(height: AppSpacing.sm),

          foldersAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (folders) {
              if (folders.isEmpty) {
                return GlassCard(
                  radius: AppRadii.item,
                  blur: false,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    AppStrings.foldersEmpty,
                    style: AppText.bodySecondary(p),
                  ),
                );
              }
              return GlassCard(
                radius: AppRadii.item,
                blur: false,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    for (final (i, folder) in folders.indexed) ...[
                      if (i > 0)
                        Divider(
                          color: p.glassBorder,
                          height: 1,
                          indent: AppSpacing.md,
                          endIndent: AppSpacing.md,
                        ),
                      _FolderTile(
                        folder: folder,
                        onRemove: () => _confirmRemove(context, ref, folder),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: AppSpacing.lg),

          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              PillChip(
                label: AppStrings.addFolder,
                icon: Icons.create_new_folder_outlined,
                variant: PillChipVariant.accent,
                height: AppSizes.pillButtonHeight,
                onTap: () => importMusicFolder(context, ref),
              ),
              PillChip(
                label: AppStrings.rescanAll,
                icon: Icons.refresh_rounded,
                variant: PillChipVariant.gold,
                height: AppSizes.pillButtonHeight,
                onTap: () => rescanAllFolders(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    WidgetRef ref,
    MusicFolderEntry folder,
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
                Text(AppStrings.removeFolderTitle, style: AppText.title(p)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${folder.path}\n\n${AppStrings.removeFolderBody}',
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
                        AppStrings.remove,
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
      await ref
          .read(trackRepositoryProvider)
          .removeMusicFolder(folder.id, folder.path);
      if (context.mounted) {
        showPrumoSnack(context, AppStrings.folderRemoved);
      }
    }
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({
    required this.folder,
    required this.onRemove,
  });

  final MusicFolderEntry folder;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(
            Icons.folder_rounded,
            size: AppSizes.iconMd,
            color: p.accentSoft,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              folder.path,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(p).copyWith(fontSize: AppFontSizes.caption + 0.5),
            ),
          ),
          IconButton(
            tooltip: AppStrings.remove,
            onPressed: onRemove,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: AppSizes.iconSm + 2,
              color: p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
