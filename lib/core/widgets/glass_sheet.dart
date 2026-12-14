import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Abre um bottom sheet de vidro escuro com alça, cantos arredondados no
/// topo e conteúdo livre. Usado pelo Menu (e, na Etapa 2, pela Fila).
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = false,
}) {
  final motion = context.motion;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    sheetAnimationStyle: AnimationStyle(
      duration: motion.slow,
      reverseDuration: motion.fast,
    ),
    builder: (ctx) => GlassSheet(child: builder(ctx)),
  );
}

/// Moldura visual do bottom sheet.
class GlassSheet extends StatelessWidget {
  const GlassSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const radius = BorderRadius.vertical(top: Radius.circular(AppRadii.card));
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppBlur.glass, sigmaY: AppBlur.glass),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.sheetFill,
            borderRadius: radius,
            border: Border(top: BorderSide(color: p.glassBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: AppSpacing.sm),
                Container(
                  width: AppSizes.sheetHandleWidth,
                  height: AppSizes.sheetHandleHeight,
                  decoration: BoxDecoration(
                    color: p.textTertiary,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
