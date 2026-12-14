import 'package:flutter_test/flutter_test.dart';

import 'package:prumo_mobile/core/utils/lrc_parser.dart';

void main() {
  group('LrcParser', () {
    test('detecta timestamps válidos com hasTimestamps', () {
      expect(LrcParser.hasTimestamps('[00:12.34]Linha 1'), isTrue);
      expect(LrcParser.hasTimestamps('[01:02]Sem centésimos'), isTrue);
      expect(LrcParser.hasTimestamps('Letra simples sem tempos'), isFalse);
      expect(LrcParser.hasTimestamps('[ar:Artista]\n[ti:Título]'), isFalse);
    });

    test('faz parse de timestamps .xx, .xxx, :xx e sem fração', () {
      const raw = '''
[ar:Artista]
[ti:Música]
[00:05.50]Primeira linha
[00:10.125]Segunda linha
[00:15:20]Terceira linha
[01:02]Quarta linha
''';
      final lines = LrcParser.parse(raw);
      expect(lines.length, 4);
      expect(lines[0].timestamp, const Duration(seconds: 5, milliseconds: 500));
      expect(lines[0].text, 'Primeira linha');
      expect(lines[1].timestamp, const Duration(seconds: 10, milliseconds: 125));
      expect(lines[2].timestamp, const Duration(seconds: 15, milliseconds: 200));
      expect(lines[3].timestamp, const Duration(minutes: 1, seconds: 2));
    });

    test('expande múltiplos timestamps na mesma linha e ordena', () {
      const raw = '''
[00:30.00][01:10.50]Refrão
[00:10.00]Verso 1
[00:50.00]Verso 2
''';
      final lines = LrcParser.parse(raw);
      expect(lines.map((l) => l.text).toList(), [
        'Verso 1',
        'Refrão',
        'Verso 2',
        'Refrão',
      ]);
      expect(lines[1].timestamp, const Duration(seconds: 30));
      expect(lines[3].timestamp, const Duration(minutes: 1, seconds: 10, milliseconds: 500));
    });

    test('preserva linhas vazias como pausa instrumental', () {
      const raw = '''
[00:10.00]Linha A
[00:15.00]
[00:25.00]Linha B
''';
      final lines = LrcParser.parse(raw);
      expect(lines.length, 3);
      expect(lines[1].isInstrumentalPause, isTrue);
      expect(lines[1].text, isEmpty);
    });

    test('aplica tag [offset:+/-ms] sem gerar tempos negativos', () {
      const raw = '''
[offset:500]
[00:00.20]Início
[00:10.00]Depois
''';
      final lines = LrcParser.parse(raw);
      expect(lines[0].timestamp, Duration.zero);
      expect(lines[1].timestamp, const Duration(seconds: 9, milliseconds: 500));
    });

    test('activeLineIndex encontra a linha correta em busca binária', () {
      final lines = LrcParser.parse('''
[00:05.00]Um
[00:10.00]Dois
[00:20.00]Três
''');
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 2)), -1);
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 5)), 0);
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 9, milliseconds: 999)), 0);
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 10)), 1);
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 15)), 1);
      expect(LrcParser.activeLineIndex(lines, const Duration(seconds: 45)), 2);
      expect(LrcParser.activeLineIndex(const [], const Duration(seconds: 5)), -1);
    });
  });
}
