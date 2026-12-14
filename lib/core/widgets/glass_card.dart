import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Painel de "vidro" escuro translúcido: preenchimento semitransparente,
/// borda de 1 px branca a ~10% e desfoque do que está atrás.
///
/// [blur] = false desliga o BackdropFilter (mais barato), útil para itens
/// repetidos em listas, onde a translucidez simples já basta.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.card,
    this.blur = true,
    this.color,
    this.borderColor,
    this.borderWidth = AppSizes.borderWidth,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? p.glassBorder, width: borderWidth),
    );

    Widget content = Material(
      color: color ?? p.glassFill,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );

    if (blur) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: AppBlur.glass, sigmaY: AppBlur.glass),
          child: content,
        ),
      );
    }
    return content;
  }
}
