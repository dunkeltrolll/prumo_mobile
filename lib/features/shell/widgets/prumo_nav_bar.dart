import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Navegação inferior em pílula de vidro. A aba ativa fica numa pílula
/// branca com texto escuro, como em 01-tocando.png.
///
/// Cada aba ocupa espaço proporcional ao próprio texto (em vez de 1/5 fixo),
/// para que rótulos maiores como "Biblioteca" respirem confortavelmente em
/// telas estreitas (720p / 360 dp).
class PrumoNavBar extends StatelessWidget {
  const PrumoNavBar({
    super.key,
    required this.labels,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _innerPadding = AppSpacing.xs - 1;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: BackdropFilter(
          filter:
              ImageFilter.blur(sigmaX: AppBlur.glass, sigmaY: AppBlur.glass),
          child: Container(
            height: AppSizes.navBarHeight,
            padding: const EdgeInsets.all(_innerPadding),
            decoration: ShapeDecoration(
              color: p.glassFill,
              shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth,
                    minHeight: constraints.maxHeight,
                    maxHeight: constraints.maxHeight,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < labels.length; i++)
                        _NavItem(
                          label: labels[i],
                          active: i == currentIndex,
                          onTap: () => onSelected(i),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final motion = context.motion;
    return Semantics(
      selected: active,
      button: true,
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: motion.fast,
            curve: Curves.easeOutCubic,
            height: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: active ? p.navActiveFill : Colors.transparent,
              shape: const StadiumBorder(),
            ),
            child: AnimatedDefaultTextStyle(
              duration: motion.fast,
              style: AppText.button(
                active ? p.navActiveText : p.textSecondary,
              ).copyWith(fontSize: AppFontSizes.chip),
              child: Text(label, maxLines: 1, softWrap: false),
            ),
          ),
        ),
      ),
    );
  }
}
