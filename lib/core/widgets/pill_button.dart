import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Botão em pílula de vidro com ícone + texto (ex.: "Menu", "Ouvir junto").
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppBlur.glass, sigmaY: AppBlur.glass),
        child: Material(
          color: p.glassFill,
          shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: AppSizes.pillButtonHeight,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: AppSizes.iconSm, color: p.textPrimary),
                  const SizedBox(width: AppSpacing.xs),
                  Text(label, style: AppText.button(p.textPrimary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
