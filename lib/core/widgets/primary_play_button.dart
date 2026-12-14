import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Botão play/pausa: círculo dourado grande com sombra inferior amarelada
/// (a "base" mais escura que aparece embaixo do botão nas referências).
class PrimaryPlayButton extends StatelessWidget {
  const PrimaryPlayButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.size = AppSizes.playButton,
  });

  final bool isPlaying;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final motion = context.motion;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // "Degrau" sólido inferior, como no desktop.
          BoxShadow(
            color: AppColors.goldShadow,
            offset: Offset(0, size * 0.06),
          ),
          // Brilho suave amarelado.
          BoxShadow(
            color: p.gold.withValues(alpha: 0.35),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Material(
        color: p.gold,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: AnimatedSwitcher(
              duration: motion.fast,
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(isPlaying),
                color: p.onGold,
                size: size * 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
