import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/providers/settings_providers.dart';
import 'features/shell/app_shell.dart';

class PrumoApp extends ConsumerWidget {
  const PrumoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(visualSettingsProvider);
    final brightness = ref.watch(effectiveBrightnessProvider);

    final theme = AppTheme.build(
      brightness: brightness,
      accent: settings.accent,
      reducedMotion: settings.reducedMotion,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle(brightness),
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: theme,
        themeAnimationDuration:
            settings.reducedMotion ? AppDurations.reduced : AppDurations.normal,
        locale: const Locale('pt', 'BR'),
        home: const AppShell(),
      ),
    );
  }
}
