import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';

/// Botão de favoritar centralizado (hoje usa o coração do Prumo;
/// ponto único para trocar por círculo com check no futuro, se desejado).
class FavoriteIconButton extends StatelessWidget {
  const FavoriteIconButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.size = AppSizes.iconMd + 2,
    this.activeColor,
    this.inactiveColor,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: isFavorite ? AppStrings.unfavorite : AppStrings.favorite,
      onPressed: onPressed,
      icon: Icon(
        isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        size: size,
        color: isFavorite
            ? (activeColor ?? p.gold)
            : (inactiveColor ?? p.textSecondary),
      ),
    );
  }
}
