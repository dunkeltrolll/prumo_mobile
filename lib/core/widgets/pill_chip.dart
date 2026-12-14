import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PillChipVariant {
  /// Fundo translúcido escuro, texto branco (ex.: "AAC", "Rádio").
  neutral,

  /// Fundo dourado, texto escuro (ex.: "2 plays").
  gold,

  /// Fundo na cor de destaque (chip selecionado, "Salvar").
  accent,
}

/// Chip/pílula pequeno, texto em negrito.
class PillChip extends StatelessWidget {
  const PillChip({
    super.key,
    this.label,
    this.icon,
    this.variant = PillChipVariant.neutral,
    this.onTap,
    this.expand = false,
    this.height = AppSizes.chipHeight,
    this.iconColor,
  }) : assert(label != null || icon != null);

  final String? label;
  final IconData? icon;
  final PillChipVariant variant;
  final VoidCallback? onTap;

  /// Ocupa toda a largura disponível (ex.: "Fim da música" no menu).
  final bool expand;
  final double height;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (variant) {
      PillChipVariant.neutral => (p.chipFill, p.textPrimary),
      PillChipVariant.gold => (p.gold, p.onGold),
      PillChipVariant.accent => (p.accent, Colors.white),
    };

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null)
          Icon(icon, size: AppSizes.iconSm - 4, color: iconColor ?? fg),
        if (icon != null && label != null) const SizedBox(width: AppSpacing.xxs),
        if (label != null)
          expand
              ? Flexible(
                  child: Text(
                    label!,
                    style: AppText.chip(fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              : Text(
                  label!,
                  style: AppText.chip(fg),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
      ],
    );

    return Material(
      color: bg,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? AppSpacing.xs + 2 : AppSpacing.sm,
          ),
          alignment: expand ? Alignment.center : null,
          child: row,
        ),
      ),
    );
  }
}
