import 'package:flutter_test/flutter_test.dart';

import 'package:prumo_mobile/core/utils/format.dart';

void main() {
  group('Formatação de Biografia', () {
    test('formatCompactPtBr formata ouvintes e scrobbles em pt-BR', () {
      expect(formatCompactPtBr(null), '—');
      expect(formatCompactPtBr(0), '0');
      expect(formatCompactPtBr(265), '265');
      expect(formatCompactPtBr(1500), '1,5 mil');
      expect(formatCompactPtBr(11400), '11 mil');
      expect(formatCompactPtBr(60200), '60 mil');
      expect(formatCompactPtBr(848100), '848 mil');
      expect(formatCompactPtBr(5430000), '5,4 mi');
      expect(formatCompactPtBr(1000000), '1 mi');
      expect(formatCompactPtBr(1200000000), '1,2 bi');
    });

    test('cleanLastFmText remove HTML e rodapé Read more on Last.fm', () {
      const raw =
          '<p>Banda formada em 1992 &amp; ativa até hoje.</p><br/>'
          '<a href="https://www.last.fm/music/Teste">Read more on Last.fm</a>.';
      expect(cleanLastFmText(raw), 'Banda formada em 1992 & ativa até hoje.');
    });
  });
}
