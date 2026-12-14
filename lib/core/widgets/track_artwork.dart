import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Capa de álbum arredondada com fallback elegante e decodificação em
/// tamanho limitado (`cacheWidth`) para economizar RAM em listas.
class TrackArtwork extends StatelessWidget {
  const TrackArtwork({
    super.key,
    required this.coverPath,
    required this.size,
    this.radius = AppRadii.small,
    this.shadow = false,
    this.showBorder = false,
  });

  final String? coverPath;
  final double size;
  final double radius;
  final bool shadow;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (size * dpr).round().clamp(64, 900);

    Widget content;
    if (coverPath != null && coverPath!.isNotEmpty) {
      content = Image.file(
        File(coverPath!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: cachePx,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _Placeholder(size: size, palette: p),
      );
    } else {
      content = _Placeholder(size: size, palette: p);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ]
            : null,
      ),
      foregroundDecoration: showBorder
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: p.glassBorder,
                width: AppSizes.borderWidth,
              ),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.size, required this.palette});

  final double size;
  final PrumoPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.accent.withValues(alpha: 0.35),
            palette.bgBottom,
          ],
        ),
      ),
      child: Icon(
        Icons.music_note_rounded,
        size: size * 0.42,
        color: palette.textSecondary,
      ),
    );
  }
}
