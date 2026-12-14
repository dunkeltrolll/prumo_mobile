import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mensagem rápida (SnackBar) padronizada, ex.: avisos de "em breve".
void showPrumoSnack(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSizes.navBarHeight + AppSpacing.xl,
        ),
      ),
    );
}
