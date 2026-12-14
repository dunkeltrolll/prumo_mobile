import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Garante uma capa JPEG padrão (512x512) no diretório de suporte do app
/// para faixas sem capa embutida, garantindo que o cartão de mídia do sistema
/// sempre exiba uma imagem válida.
abstract final class MediaArtworkHelper {
  static String? _cachedDefaultPath;

  static Future<String?> ensureDefaultArtworkPath() async {
    if (_cachedDefaultPath != null &&
        await File(_cachedDefaultPath!).exists()) {
      return _cachedDefaultPath;
    }
    try {
      final support = await getApplicationSupportDirectory();
      final coversDir = Directory(p.join(support.path, 'covers'));
      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }
      final file = File(p.join(coversDir.path, '_default_media_art.jpg'));
      if (!await file.exists()) {
        final bytes = _generateDefaultCoverJpeg();
        await file.writeAsBytes(bytes, flush: true);
      }
      _cachedDefaultPath = file.path;
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static List<int> _generateDefaultCoverJpeg() {
    const size = 512;
    final image = img.Image(width: size, height: size);

    // Fundo escuro com degradê roxo suave (paleta Prumo).
    for (var y = 0; y < size; y++) {
      final t = y / (size - 1);
      final r = (24 + (44 - 24) * t).round();
      final g = (18 + (28 - 18) * t).round();
      final b = (42 + (78 - 42) * t).round();
      for (var x = 0; x < size; x++) {
        image.setPixelRgba(x, y, r, g, b, 255);
      }
    }

    // Círculo central translúcido com borda lilás e nota musical estilizada.
    final accent = img.ColorRgba8(167, 139, 250, 255);
    final gold = img.ColorRgba8(245, 200, 91, 255);
    img.fillCircle(
      image,
      x: 256,
      y: 256,
      radius: 132,
      color: img.ColorRgba8(48, 34, 84, 255),
    );
    img.drawCircle(
      image,
      x: 256,
      y: 256,
      radius: 132,
      color: accent,
    );
    // Cabeça da nota musical + haste + bandeira.
    img.fillCircle(image, x: 226, y: 306, radius: 36, color: gold);
    img.fillRect(image, x1: 252, y1: 176, x2: 274, y2: 306, color: gold);
    img.fillRect(image, x1: 252, y1: 176, x2: 328, y2: 204, color: gold);

    return img.encodeJpg(image, quality: 88);
  }
}
