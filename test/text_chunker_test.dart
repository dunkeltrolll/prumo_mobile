import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import 'package:prumo_mobile/core/utils/text_chunker.dart';
import 'package:prumo_mobile/core/utils/translation_decision.dart';

void main() {
  group('splitTextIntoChunks', () {
    test('retorna lista vazia para texto em branco', () {
      expect(splitTextIntoChunks(''), isEmpty);
      expect(splitTextIntoChunks('   \n\n  '), isEmpty);
    });

    test('mantém texto curto em um único bloco preservando parágrafos', () {
      const text = 'Parágrafo um.\n\nParágrafo dois.';
      final chunks = splitTextIntoChunks(text, maxChars: 200);
      expect(chunks, ['Parágrafo um.\n\nParágrafo dois.']);
    });

    test('agrupa parágrafos respeitando limite máximo', () {
      final p1 = 'A' * 40;
      final p2 = 'B' * 40;
      final p3 = 'C' * 40;
      final chunks = splitTextIntoChunks('$p1\n\n$p2\n\n$p3', maxChars: 90);
      expect(chunks.length, 2);
      expect(chunks[0], '$p1\n\n$p2');
      expect(chunks[1], p3);
    });

    test('quebra parágrafo muito longo em fronteiras de frase', () {
      final text =
          'Primeira frase bem completa aqui. Segunda frase também longa aqui. Terceira frase final.';
      final chunks = splitTextIntoChunks(text, maxChars: 45);
      expect(chunks.length, 3);
      for (final c in chunks) {
        expect(c.length, lessThanOrEqualTo(45));
      }
    });
  });

  group('decideTranslationAction', () {
    test('não mostra botão quando idioma detectado é português', () {
      final pt = decideTranslationAction('pt');
      expect(pt.showButton, isFalse);
      expect(pt.sourceLanguage, isNull);

      final ptBr = decideTranslationAction('pt-BR');
      expect(ptBr.showButton, isFalse);
    });

    test('mostra botão quando idioma detectado é diferente de português', () {
      final en = decideTranslationAction('en');
      expect(en.showButton, isTrue);
      expect(en.sourceLanguage, TranslateLanguage.english);
      expect(en.unsupportedLanguage, isFalse);

      final de = decideTranslationAction('de');
      expect(de.showButton, isTrue);
      expect(de.sourceLanguage, TranslateLanguage.german);
    });

    test('mostra botão com fallback inglês quando detecção retorna und ou falha', () {
      final und = decideTranslationAction('und');
      expect(und.showButton, isTrue);
      expect(und.sourceLanguage, TranslateLanguage.english);

      final err = decideTranslationAction(null);
      expect(err.showButton, isTrue);
      expect(err.sourceLanguage, TranslateLanguage.english);
    });
  });
}
