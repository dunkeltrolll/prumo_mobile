import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fundo de tela cheia.
///
/// - Com [cover]: a capa ampliada e muito desfocada, tingida pela cor
///   dominante ([tint]) e coberta por uma camada escura para legibilidade.
/// - Sem capa: degradê escuro roxo-azulado (`#0E0B1F → #1B1636`).
/// - Com [solid] = true (estilo "Normal"): fundo sólido do tema.
///
/// Ao trocar de capa, faz uma transição cruzada suave.
class BlurredCoverBackground extends StatelessWidget {
  const BlurredCoverBackground({
    super.key,
    this.cover,
    this.coverKey,
    this.tint,
    this.solid = false,
  });

  final ImageProvider? cover;

  /// Identifica a capa atual (ex.: caminho do arquivo) para a transição.
  final Object? coverKey;
  final Color? tint;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final motion = context.motion;

    final Widget layer;
    if (solid) {
      layer = ColoredBox(key: const ValueKey('solid'), color: p.solidBackground);
    } else if (cover == null) {
      layer = _Gradient(key: const ValueKey('gradient'), palette: p);
    } else {
      layer = _BlurredCover(
        key: ValueKey(coverKey ?? cover),
        cover: cover!,
        tint: tint,
        palette: p,
      );
    }

    return RepaintBoundary(
      child: AnimatedSwitcher(
        duration: motion.slow,
        layoutBuilder: (current, previous) => Stack(
          fit: StackFit.expand,
          children: [...previous, ?current],
        ),
        child: layer,
      ),
    );
  }
}

class _Gradient extends StatelessWidget {
  const _Gradient({super.key, required this.palette});

  final PrumoPalette palette;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [palette.bgTop, palette.bgBottom],
          ),
        ),
      );
}

class _BlurredCover extends StatelessWidget {
  const _BlurredCover({
    super.key,
    required this.cover,
    required this.tint,
    required this.palette,
  });

  final ImageProvider cover;
  final Color? tint;
  final PrumoPalette palette;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Gradient(palette: palette),
          // A capa é decodificada em baixa resolução e isolada em
          // RepaintBoundary: o blur só é calculado ao trocar de faixa,
          // nunca a cada frame da barra de progresso.
          RepaintBoundary(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: AppBlur.cover,
                sigmaY: AppBlur.cover,
                tileMode: TileMode.mirror,
              ),
              child: Transform.scale(
                scale: 1.25, // amplia para esconder as bordas do blur
                child: Image(
                  image: ResizeImage(cover, width: AppBlur.coverDecodeWidth),
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
          if (tint != null)
            ColoredBox(color: tint!.withValues(alpha: AppOpacity.coverTint)),
          ColoredBox(color: palette.scrim),
        ],
      ),
    );
  }
}
