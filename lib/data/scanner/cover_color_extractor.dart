import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_color_utilities/quantize/quantizer_celebi.dart';
import 'package:material_color_utilities/score/score.dart';

/// Extrai a cor dominante (ARGB 32-bit) de uma capa usando o mesmo algoritmo
/// do Material 3 (`QuantizerCelebi` + `Score`), mas com fallback neutro
/// (grafite/cinza) em vez do azul padrão do Material (`0xFF4285F4`) para capas
/// preto-e-branco ou de baixa saturação.
Future<int?> extractDominantColor(Uint8List bytes) async {
  try {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    final small = img.copyResize(
      decoded,
      width: 32,
      height: 32,
      interpolation: img.Interpolation.average,
    );

    final pixels = <int>[];
    var sumLuma = 0;
    for (final pixel in small) {
      final a = pixel.a.toInt().clamp(0, 255);
      if (a < 128) continue;
      final r = pixel.r.toInt().clamp(0, 255);
      final g = pixel.g.toInt().clamp(0, 255);
      final b = pixel.b.toInt().clamp(0, 255);
      sumLuma += ((r * 299) + (g * 587) + (b * 114)) ~/ 1000;
      pixels.add((0xFF << 24) | (r << 16) | (g << 8) | b);
    }
    if (pixels.isEmpty) return null;

    // Fallback neutro derivado da luminância real da imagem (evita azul em capas P&B).
    final avgLuma = (sumLuma ~/ pixels.length).clamp(42, 118);
    final neutralFallback =
        (0xFF << 24) | (avgLuma << 16) | (avgLuma << 8) | avgLuma;

    final result = await QuantizerCelebi().quantize(pixels, 32);
    final ranked = Score.score(
      result.colorToCount,
      desired: 1,
      fallbackColorARGB: neutralFallback,
    );
    return ranked.isNotEmpty ? ranked.first : neutralFallback;
  } catch (_) {
    return null;
  }
}
