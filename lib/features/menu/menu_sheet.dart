import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/glass_sheet.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_label.dart';
import '../library/folder_import_flow.dart';
import '../now_playing/providers/player_providers.dart';
import '../settings/settings_page.dart';

/// Abre o Menu (ver 03-menu.png).
Future<void> showMenuSheet(BuildContext context) =>
    showGlassSheet<void>(context, builder: (_) => const MenuSheet());

class MenuSheet extends ConsumerWidget {
  const MenuSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final sleep = ref.watch(sleepTimerProvider).asData?.value;
    // Contexto da tela por baixo, para mostrar avisos/diálogos após fechar o sheet.
    final rootContext = Navigator.of(context).context;

    final isEndOfTrack = sleep?.endOfTrack ?? false;
    final selectedMin = sleep?.selectedMinutes;
    final isActive = sleep?.isActive ?? false;

    String? statusText;
    if (isEndOfTrack) {
      statusText = AppStrings.sleepTimerEndActive;
    } else if (sleep?.endsAt != null) {
      final rem = Duration(seconds: sleep!.remainingSeconds ?? 0);
      statusText = '${AppStrings.sleepTimerInPrefix}${formatDuration(rem)}';
    }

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
          _MenuItem(
            label: AppStrings.addMusicFolder,
            onTap: () {
              Navigator.of(context).pop();
              importMusicFolder(rootContext, ref);
            },
          ),
          Divider(color: p.glassBorder, height: AppSpacing.lg),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs,
            ),
            child: SectionLabel(AppStrings.sleepTimer),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (final (i, opt) in AppStrings.sleepTimerOptions.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: PillChip(
                    label: opt,
                    expand: true,
                    height: AppSizes.chipHeight + 6,
                    variant: (!isEndOfTrack &&
                            selectedMin == AppStrings.sleepTimerMinutes[i])
                        ? PillChipVariant.accent
                        : PillChipVariant.neutral,
                    onTap: () => ref
                        .read(playerServiceProvider)
                        .setSleepTimerMinutes(AppStrings.sleepTimerMinutes[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          PillChip(
            label: AppStrings.sleepTimerEndOfTrack,
            expand: true,
            height: AppSizes.chipHeight + 6,
            variant:
                isEndOfTrack ? PillChipVariant.accent : PillChipVariant.neutral,
            onTap: () =>
                ref.read(playerServiceProvider).setSleepTimerEndOfTrack(),
          ),
          if (isActive && statusText != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.bedtime_rounded,
                  size: AppSizes.iconSm - 2,
                  color: p.accentSoft,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    statusText,
                    style: AppText.caption(p).copyWith(
                      color: p.accentSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      ref.read(playerServiceProvider).cancelSleepTimer(),
                  style: TextButton.styleFrom(
                    foregroundColor: p.textSecondary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                  ),
                  child: const Text(AppStrings.cancel),
                ),
              ],
            ),
          ],
          Divider(color: p.glassBorder, height: AppSpacing.xl),
          _MenuItem(
            label: AppStrings.settingsEllipsis,
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(rootContext).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.small),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        child: Text(label, style: AppText.itemTitle(p)),
      ),
    );
  }
}

/// Seletor dedicado de Timer para dormir (reutilizado pelo player em tela cheia).
Future<void> showSleepTimerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _SleepTimerModal(),
  );
}

class _SleepTimerModal extends ConsumerWidget {
  const _SleepTimerModal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final sleep = ref.watch(sleepTimerProvider).asData?.value;
    final isEndOfTrack = sleep?.endOfTrack ?? false;
    final selectedMin = sleep?.selectedMinutes;
    final isActive = sleep?.isActive ?? false;

    String? statusText;
    if (isEndOfTrack) {
      statusText = AppStrings.sleepTimerEndActive;
    } else if (sleep?.endsAt != null) {
      final rem = Duration(seconds: sleep!.remainingSeconds ?? 0);
      statusText = '${AppStrings.sleepTimerInPrefix}${formatDuration(rem)}';
    }

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: p.sheetFill,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: p.glassBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              decoration: BoxDecoration(
                color: p.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SectionLabel(AppStrings.sleepTimer),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (i, opt) in AppStrings.sleepTimerOptions.indexed)
                PillChip(
                  label: opt,
                  variant: (!isEndOfTrack &&
                          selectedMin == AppStrings.sleepTimerMinutes[i])
                      ? PillChipVariant.accent
                      : PillChipVariant.neutral,
                  onTap: () {
                    ref
                        .read(playerServiceProvider)
                        .setSleepTimerMinutes(AppStrings.sleepTimerMinutes[i]);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          PillChip(
            label: AppStrings.sleepTimerEndOfTrack,
            icon: Icons.music_note_rounded,
            variant:
                isEndOfTrack ? PillChipVariant.accent : PillChipVariant.neutral,
            onTap: () {
              ref.read(playerServiceProvider).setSleepTimerEndOfTrack();
              Navigator.of(context).pop();
            },
          ),
          if (isActive && statusText != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.bedtime_rounded, size: 16, color: p.accentSoft),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    statusText,
                    style: AppText.caption(p).copyWith(
                      color: p.accentSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    ref.read(playerServiceProvider).cancelSleepTimer();
                    Navigator.of(context).pop();
                  },
                  child: const Text(AppStrings.cancel),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
