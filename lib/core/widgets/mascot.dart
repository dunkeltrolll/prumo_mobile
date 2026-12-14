import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Mascote do Prumo (monstrinho roxo com fones).
///
/// PONTO DE TROCA: coloque a imagem final em `assets/mascote.png`.
/// Enquanto o arquivo não existir, é desenhado um placeholder simples.
class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = AppSizes.mascot});

  static const assetPath = 'assets/mascote.png';

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Brilho roxo suave atrás do mascote real.
          IgnorePointer(
            child: Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.mascotBody.withValues(alpha: 0.32),
                    AppColors.mascotBodyDark.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              isAntiAlias: true,
              errorBuilder: (_, _, _) => _MascotPlaceholder(size: size),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder: corpinho roxo arredondado, olhos, bochechas e fones.
class _MascotPlaceholder extends StatelessWidget {
  const _MascotPlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final body = size * 0.72;
    final eye = size * 0.07;
    return Stack(
      alignment: Alignment.center,
      children: [
        // Corpo
        Container(
          width: body,
          height: body * 0.95,
          margin: EdgeInsets.only(top: size * 0.08),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.mascotBody, AppColors.mascotBodyDark],
            ),
            borderRadius: BorderRadius.circular(body * 0.45),
            boxShadow: [
              BoxShadow(
                color: AppColors.mascotBodyDark.withValues(alpha: 0.4),
                blurRadius: size * 0.15,
                offset: Offset(0, size * 0.05),
              ),
            ],
          ),
        ),
        // Fones de ouvido
        Positioned(
          top: size * 0.02,
          child: Icon(Icons.headphones_rounded, size: size * 0.86, color: p.gold),
        ),
        // Olhos
        Positioned(
          top: size * 0.44,
          child: Row(
            children: [
              _dot(eye, Colors.white),
              SizedBox(width: size * 0.16),
              _dot(eye, Colors.white),
            ],
          ),
        ),
        // Bochechas
        Positioned(
          top: size * 0.56,
          child: Row(
            children: [
              _dot(eye * 1.2, AppColors.mascotCheek.withValues(alpha: 0.8)),
              SizedBox(width: size * 0.28),
              _dot(eye * 1.2, AppColors.mascotCheek.withValues(alpha: 0.8)),
            ],
          ),
        ),
        // Sorriso
        Positioned(
          top: size * 0.56,
          child: Container(
            width: size * 0.12,
            height: size * 0.06,
            decoration: BoxDecoration(
              color: AppColors.onGold,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(size * 0.06),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(double d, Color c) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}
