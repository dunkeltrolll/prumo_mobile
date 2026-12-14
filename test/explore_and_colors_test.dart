import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:prumo_mobile/core/l10n/app_strings.dart';
import 'package:prumo_mobile/core/theme/app_theme.dart';
import 'package:prumo_mobile/core/theme/player_color_palette.dart';
import 'package:prumo_mobile/data/online/online_media_service.dart';
import 'package:prumo_mobile/data/online/online_source.dart';
import 'package:prumo_mobile/data/scanner/cover_color_extractor.dart';
import 'package:prumo_mobile/domain/models/visual_settings.dart';

OnlineTrack _online(OnlineProvider p, String id) => OnlineTrack(
      provider: p,
      onlineId: id,
      title: 'Track $id',
      artist: 'Artist',
      durationMs: 180000,
    );

void main() {
  group('Problema B — Filtro por fonte das seções do Explorar', () {
    final sections = [
      ExploreSection(
        title: 'PORQUE VOCÊ OUVE LIFELOVER',
        seedArtist: 'Lifelover',
        tracks: [
          _online(OnlineProvider.youtube, 'yt1'),
          _online(OnlineProvider.soundcloud, 'sc1'),
          _online(OnlineProvider.youtube, 'yt2'),
        ],
      ),
      ExploreSection(
        title: 'PORQUE VOCÊ OUVE ARMAGEDDA',
        seedArtist: 'Armagedda',
        tracks: [
          _online(OnlineProvider.youtube, 'yt3'),
        ],
      ),
    ];

    test('Tudo mantém todas as fontes, SoundCloud e YouTube filtram corretamente', () {
      final all = OnlineMediaService.filterSectionsBySource(
        sections,
        OnlineSearchFilter.all,
      );
      expect(all[0].tracks.length, 3);
      expect(all[1].tracks.length, 1);

      final sc = OnlineMediaService.filterSectionsBySource(
        sections,
        OnlineSearchFilter.soundcloud,
      );
      expect(sc[0].tracks.map((t) => t.onlineId).toList(), ['sc1']);
      expect(sc[1].tracks, isEmpty);

      final yt = OnlineMediaService.filterSectionsBySource(
        sections,
        OnlineSearchFilter.youtube,
      );
      expect(yt[0].tracks.map((t) => t.onlineId).toList(), ['yt1', 'yt2']);
      expect(yt[1].tracks.map((t) => t.onlineId).toList(), ['yt3']);
    });

    test('retorna mensagens curtas específicas para seções vazias por fonte', () {
      expect(
        OnlineMediaService.emptySectionMessageFor(OnlineSearchFilter.soundcloud),
        AppStrings.exploreEmptySectionSoundCloud,
      );
      expect(
        OnlineMediaService.emptySectionMessageFor(OnlineSearchFilter.youtube),
        AppStrings.exploreEmptySectionYoutube,
      );
    });
  });

  group('Problema C — PlayerColorPalette e extrator P&B', () {
    final darkTheme = PrumoPalette.dark(AppColors.accentPurple);

    test('capa colorida tinge o fundo e garante contraste >= 4.5 no destaque e texto branco', () {
      const redCover = 0xFFD93025;
      final pal = PlayerColorPalette.resolve(
        dominantColor: redCover,
        visual: const VisualSettings(
          style: BackgroundStyle.blurredCover,
          accent: AccentChoice.fromCover,
        ),
        themePalette: darkTheme,
      );

      expect(pal.isTinted, isTrue);
      // Matiz vermelho preservado (perto de 0°/360°)
      final hue = HSLColor.fromColor(pal.bgTop).hue;
      expect(hue < 25 || hue > 335, isTrue);
      expect(PlayerColorPalette.contrastRatio(Colors.white, pal.bgTop), greaterThanOrEqualTo(4.5));
      expect(PlayerColorPalette.contrastRatio(pal.accent, pal.bgBottom), greaterThanOrEqualTo(4.5));
    });

    test('capa muito clara (branca) e capa P&B mantêm texto legível e nunca viram azul', () async {
      final whitePal = PlayerColorPalette.resolve(
        dominantColor: 0xFFFFFFFF,
        visual: const VisualSettings(),
        themePalette: darkTheme,
      );
      expect(HSLColor.fromColor(whitePal.bgTop).saturation, closeTo(0.0, 0.01));
      expect(
        PlayerColorPalette.contrastRatio(Colors.white, whitePal.bgTop),
        greaterThanOrEqualTo(4.5),
      );

      // Extrai de um PNG sintético preto e branco (xadrez 16x16)
      final bw = img.Image(width: 16, height: 16);
      for (var y = 0; y < 16; y++) {
        for (var x = 0; x < 16; x++) {
          final v = ((x + y) % 2 == 0) ? 20 : 230;
          bw.setPixelRgba(x, y, v, v, v, 255);
        }
      }
      final pngBytes = Uint8List.fromList(img.encodePng(bw));
      final extracted = await extractDominantColor(pngBytes);
      expect(extracted, isNotNull);
      expect(extracted, isNot(0xFF4285F4)); // Nunca o azul padrão do Material 3
      final c = Color(extracted!);
      expect(HSLColor.fromColor(c).saturation, lessThan(0.05));
    });

    test('respeita Estilo Normal (sem tingimento) e Cor de destaque fixa', () {
      final orangeTheme = PrumoPalette.dark(AppColors.accentOrange);
      final pal = PlayerColorPalette.resolve(
        dominantColor: 0xFF1DB954, // verde
        visual: const VisualSettings(
          style: BackgroundStyle.normal,
          accent: AccentChoice.orange,
        ),
        themePalette: orangeTheme,
      );

      expect(pal.isTinted, isFalse);
      expect(pal.bgTop, orangeTheme.solidBackground);
      expect(pal.bgBottom, orangeTheme.solidBackground);
      expect(pal.progressFill, orangeTheme.accent);
    });
  });
}
