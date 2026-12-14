import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/scanner/cover_color_extractor.dart';
import '../../domain/models/visual_settings.dart';
import 'app_theme.dart';

/// Paleta dinâmica do Player em tela cheia e do Mini Player.
///
/// Respeita `VisualSettings.style` (`Normal` = fundo sólido sem tingimento;
/// `Capa desfocada` = degradê da cor dominante da capa) e `VisualSettings.accent`
/// (`Da capa` vs cor fixa), garantindo sempre contraste legível (>= 4.5:1)
/// para textos e destaques mesmo em capas muito claras, muito escuras ou P&B.
class PlayerColorPalette {
  const PlayerColorPalette({
    required this.bgTop,
    required this.bgBottom,
    required this.cardTint,
    required this.miniBg,
    required this.accent,
    required this.progressFill,
    required this.isTinted,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color cardTint;
  final Color miniBg;
  final Color accent;
  final Color progressFill;
  final bool isTinted;

  static const Color _defaultNeutralTop = Color(0xFF22202E);
  static const Color _defaultDarkBottom = Color(0xFF0C0B12);

  /// Fallback antigo do Material 3 (`#4285F4`) gravado no banco em scans antigos
  /// de capas P&B. Ignorado para forçar re-extração neutra/escura correta.
  static const int legacyMaterialBlue = 0xFF4285F4;

  static int? sanitizeDominantColor(int? raw) {
    if (raw == null) return null;
    if ((raw & 0x00FFFFFF) == (legacyMaterialBlue & 0x00FFFFFF)) return null;
    return raw;
  }

  /// Calcula a paleta completa (função 100% pura e testável).
  static PlayerColorPalette resolve({
    required int? dominantColor,
    required VisualSettings visual,
    required PrumoPalette themePalette,
  }) {
    final cleanDominant = sanitizeDominantColor(dominantColor);
    final useCoverBg = visual.style == BackgroundStyle.blurredCover;
    final useCoverAccent = visual.accent == AccentChoice.fromCover;

    final Color bgTop;
    final Color bgBottom;
    final Color cardTint;
    final Color miniBg;
    final bool isTinted;

    if (!useCoverBg) {
      // Estilo "Normal": fundo sólido do tema, sem tingimento da capa.
      bgTop = themePalette.solidBackground;
      bgBottom = themePalette.solidBackground;
      cardTint = Color.lerp(themePalette.solidBackground, Colors.white, 0.06)!;
      miniBg = themePalette.glassFill;
      isTinted = false;
    } else if (cleanDominant == null) {
      bgTop = _defaultNeutralTop;
      bgBottom = _defaultDarkBottom;
      cardTint = const Color(0xFF1A1826);
      miniBg = const Color(0xFF1A1826).withValues(alpha: 0.92);
      isTinted = false;
    } else {
      final raw = Color(cleanDominant);
      final hsl = HSLColor.fromColor(raw);
      final isMono = hsl.saturation < 0.12;

      if (isMono) {
        final l = hsl.lightness.clamp(0.18, 0.30);
        bgTop = HSLColor.fromAHSL(1.0, 0, 0.0, l).toColor();
        bgBottom = const Color(0xFF0E0E10);
        cardTint = HSLColor.fromAHSL(1.0, 0, 0.0, (l * 0.78).clamp(0.14, 0.24))
            .toColor();
        miniBg = HSLColor.fromAHSL(1.0, 0, 0.0, (l * 0.72).clamp(0.13, 0.22))
            .toColor()
            .withValues(alpha: 0.94);
      } else {
        final topSat = hsl.saturation.clamp(0.32, 0.72);
        final topLight = hsl.lightness.clamp(0.24, 0.38);
        bgTop = hsl.withSaturation(topSat).withLightness(topLight).toColor();
        bgBottom = hsl
            .withSaturation((topSat * 0.45).clamp(0.08, 0.32))
            .withLightness(0.065)
            .toColor();
        cardTint = hsl
            .withSaturation((topSat * 0.65).clamp(0.16, 0.45))
            .withLightness((topLight * 0.68).clamp(0.15, 0.25))
            .toColor();
        miniBg = hsl
            .withSaturation((topSat * 0.70).clamp(0.18, 0.48))
            .withLightness((topLight * 0.58).clamp(0.13, 0.22))
            .toColor()
            .withValues(alpha: 0.94);
      }
      isTinted = true;
    }

    final Color accent;
    if (!useCoverAccent) {
      accent = ensureReadableAccent(themePalette.accent, bgBottom);
    } else if (dominantColor == null) {
      accent = ensureReadableAccent(themePalette.accentSoft, bgBottom);
    } else {
      final hsl = HSLColor.fromColor(Color(dominantColor));
      if (hsl.saturation < 0.12) {
        accent = const Color(0xFFE5E5EC);
      } else {
        final candidate = hsl
            .withSaturation(hsl.saturation.clamp(0.55, 0.85))
            .withLightness(0.70)
            .toColor();
        accent = ensureReadableAccent(candidate, bgBottom);
      }
    }

    return PlayerColorPalette(
      bgTop: bgTop,
      bgBottom: bgBottom,
      cardTint: cardTint,
      miniBg: miniBg,
      accent: accent,
      progressFill: useCoverAccent ? accent : themePalette.accent,
      isTinted: isTinted,
    );
  }

  /// Garante contraste WCAG >= 4.5:1 de [foreground] sobre [background],
  /// preservando o matiz original.
  static Color ensureReadableAccent(Color foreground, Color background) {
    if (contrastRatio(foreground, background) >= 4.5) return foreground;
    var hsl = HSLColor.fromColor(foreground);
    for (var step = 0; step < 12; step++) {
      final nextL = (hsl.lightness + 0.05).clamp(0.0, 0.95);
      hsl = hsl.withLightness(nextL);
      final c = hsl.toColor();
      if (contrastRatio(c, background) >= 4.5) return c;
    }
    return Colors.white;
  }

  /// Razão de contraste WCAG 2.1 entre duas cores (1.0 a 21.0).
  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final hi = math.max(la, lb);
    final lo = math.min(la, lb);
    return (hi + 0.05) / (lo + 0.05);
  }
}

/// Cache leve em memória para extração sob demanda da cor dominante de capas
/// que ainda não possuem `dominantColor` (faixas online e locais antigas).
abstract final class CoverColorCache {
  static final Map<String, int> _cache = <String, int>{};
  static final Map<String, Future<int?>> _inFlight = <String, Future<int?>>{};

  static int? getCached(String? coverPath) {
    if (coverPath == null || coverPath.isEmpty) return null;
    return _cache[coverPath];
  }

  /// Extrai a cor de [coverPath] em segundo plano (`compute`), guarda em cache
  /// e evita trabalho duplicado se já estiver em andamento.
  static Future<int?> resolveFromFile(String? coverPath) async {
    if (coverPath == null || coverPath.isEmpty) return null;
    final cached = _cache[coverPath];
    if (cached != null) return cached;

    final existing = _inFlight[coverPath];
    if (existing != null) return existing;

    final future = _extract(coverPath);
    _inFlight[coverPath] = future;
    try {
      final color = await future;
      if (color != null) {
        if (_cache.length > 250) {
          _cache.remove(_cache.keys.first);
        }
        _cache[coverPath] = color;
      }
      return color;
    } finally {
      _inFlight.remove(coverPath);
    }
  }

  static Future<int?> _extract(String coverPath) async {
    try {
      final file = File(coverPath);
      if (!await file.exists()) return null;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return null;
      return await compute(extractDominantColor, bytes);
    } catch (_) {
      return null;
    }
  }
}
