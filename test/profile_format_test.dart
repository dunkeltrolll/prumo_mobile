import 'package:flutter_test/flutter_test.dart';

import 'package:prumo_mobile/core/utils/format.dart';
import 'package:prumo_mobile/domain/models/profile_models.dart';

void main() {
  group('Formatação do Perfil e Biografia', () {
    test('formatIntPtBr formata inteiros com ponto de milhar', () {
      expect(formatIntPtBr(0), '0');
      expect(formatIntPtBr(999), '999');
      expect(formatIntPtBr(1000), '1.000');
      expect(formatIntPtBr(4274), '4.274');
      expect(formatIntPtBr(1234567), '1.234.567');
    });

    test('formatLikeCount usa singular e plural corretamente', () {
      expect(formatLikeCount(0), '0 curtidas');
      expect(formatLikeCount(1), '1 curtida');
      expect(formatLikeCount(2), '2 curtidas');
      expect(formatLikeCount(1200), '1.200 curtidas');
    });

    test('formatAlbumSubtitle formata ano e contagem de faixas', () {
      expect(formatAlbumSubtitle(2005, 14), '2005 · 14 faixas');
      expect(formatAlbumSubtitle(1999, 1), '1999 · 1 faixa');
      expect(formatAlbumSubtitle(null, 8), '8 faixas');
      expect(formatAlbumSubtitle(null, 1), '1 faixa');
      expect(formatAlbumSubtitle(0, 3), '3 faixas');
    });

    test('formatRelativeTimePtBr formata tempos relativos', () {
      final now = DateTime(2026, 11, 24, 12, 0, 0);
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(seconds: 20)), now: now),
        'agora',
      );
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(minutes: 5)), now: now),
        'há 5 min',
      );
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(hours: 2)), now: now),
        'há 2 h',
      );
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(days: 1)), now: now),
        'ontem',
      );
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(days: 3)), now: now),
        'há 3 dias',
      );
      expect(
        formatRelativeTimePtBr(now.subtract(const Duration(days: 65)), now: now),
        'há 2 meses',
      );
    });

    test('profilePeriodCutoff calcula janelas corretamente', () {
      final now = DateTime(2026, 11, 24, 12, 0, 0);
      expect(
        profilePeriodCutoff(ProfilePeriod.week, now: now),
        now.subtract(const Duration(days: 7)),
      );
      expect(
        profilePeriodCutoff(ProfilePeriod.month, now: now),
        now.subtract(const Duration(days: 30)),
      );
      expect(
        profilePeriodCutoff(ProfilePeriod.year, now: now),
        now.subtract(const Duration(days: 365)),
      );
      expect(profilePeriodCutoff(ProfilePeriod.allTime, now: now), isNull);
    });

    test('splitBioParagraphsAndCc separa parágrafos e detecta aviso CC BY-SA', () {
      const raw =
          'Primeiro parágrafo.\n\nSegundo parágrafo.\n'
          'User-contributed text is available under the Creative Commons By-SA License; additional terms may apply.';
      final res = splitBioParagraphsAndCc(raw);
      expect(res.hasCcNotice, isTrue);
      expect(res.paragraphs, ['Primeiro parágrafo.', 'Segundo parágrafo.']);
    });
  });
}
