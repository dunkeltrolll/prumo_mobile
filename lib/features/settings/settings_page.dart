import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../shell/widgets/app_background.dart';
import 'about_settings_page.dart';
import 'advanced_settings_page.dart';
import 'downloader_settings_page.dart';
import 'lastfm_settings_page.dart';
import 'library_settings_page.dart';
import 'playback_settings_page.dart';
import 'visual_settings_page.dart';

/// Configurações: lista de seções. No celular cada seção abre uma subtela
/// (no desktop é um modal de duas colunas).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = <(String, IconData, WidgetBuilder?)>[
      (AppStrings.sectionVisual, Icons.palette_rounded, (_) => const VisualSettingsPage()),
      (AppStrings.sectionPlayback, Icons.play_circle_outline_rounded, (_) => const PlaybackSettingsPage()),
      (AppStrings.sectionLibrary, Icons.library_music_rounded, (_) => const LibrarySettingsPage()),
      (AppStrings.sectionDownloader, Icons.download_rounded, (_) => const DownloaderSettingsPage()),
      (AppStrings.sectionLastfm, Icons.graphic_eq_rounded, (_) => const LastfmSettingsPage()),
      (AppStrings.sectionAdvanced, Icons.tune_rounded, (_) => const AdvancedSettingsPage()),
      (AppStrings.sectionAbout, Icons.info_outline_rounded, (_) => const AboutSettingsPage()),
    ];

    return SubpageScaffold(
      title: AppStrings.settings,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) {
          final (label, icon, builder) = sections[i];
          final enabled = builder != null;
          return _SectionTile(
            label: label,
            icon: icon,
            enabled: enabled,
            onTap: enabled
                ? () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: builder),
                    )
                : () => showPrumoSnack(context, AppStrings.sectionSoon),
          );
        },
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = enabled ? p.textPrimary : p.textSecondary;
    return GlassCard(
      radius: AppRadii.item,
      blur: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: enabled ? p.accent : color),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: Text(label, style: AppText.itemTitle(p).copyWith(color: color))),
          if (enabled)
            Icon(Icons.chevron_right_rounded, color: p.textSecondary)
          else
            const PillChip(label: AppStrings.comingSoon),
        ],
      ),
    );
  }
}
