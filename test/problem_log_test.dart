import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prumo_mobile/core/logging/problem_log_service.dart';
import 'package:prumo_mobile/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSecureStorage extends FlutterSecureStorage {
  _FakeSecureStorage({
    Map<String, String>? initial,
    Set<String>? failingReadKeys,
  })  : _store = Map<String, String>.from(initial ?? const {}),
        _failingReadKeys = Set<String>.from(failingReadKeys ?? const {});

  final Map<String, String> _store;
  final Set<String> _failingReadKeys;
  final List<String> deletedKeys = [];

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (_failingReadKeys.contains(key)) {
      throw PlatformException(
        code: 'DecryptionError',
        message: 'BadPaddingException on key $key',
      );
    }
    return _store[key];
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    deletedKeys.add(key);
    _store.remove(key);
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }
}

void main() {
  group('ProblemLogService.sanitize', () {
    test('remove URLs com tokens, caminhos locais, arquivos de áudio e chaves longas', () {
      const raw = 'Falha ao baixar '
          'https://rr3---sn-test.googlevideo.com/videoplayback?expire=123&sig=ABCDEF1234567890ABCDEF123456 '
          'em /storage/emulated/0/Music/Banda/01_faixa_privada.mp3 '
          'com api_key=0123456789abcdef0123456789abcdef '
          'sk=superSecretSessionKeyValue9999 '
          'e arquivo minha_musica.flac';

      final clean = ProblemLogService.sanitize(raw, maxLength: 400);

      expect(clean, isNot(contains('googlevideo')));
      expect(clean, isNot(contains('videoplayback')));
      expect(clean, isNot(contains('/storage/emulated')));
      expect(clean, isNot(contains('01_faixa_privada.mp3')));
      expect(clean, isNot(contains('minha_musica.flac')));
      expect(clean, isNot(contains('0123456789abcdef')));
      expect(clean, isNot(contains('superSecretSessionKeyValue9999')));
      expect(clean, contains('[removido]'));
    });

    test('remove caminhos content:// e Windows e trunca textos longos', () {
      const longText =
          'Erro em content://media/external/audio/media/9912 e '
          r'C:\Users\teste\Music\album\track01.m4a — '
          'Este texto simula uma letra longa que nunca deve ser gravada por completo no log '
          'porque o limite de caracteres corta qualquer bloco extenso imediatamente após o prefixo '
          'mantendo apenas um resumo seguro e curto para diagnóstico técnico.';

      final clean = ProblemLogService.sanitize(longText);

      expect(clean, isNot(contains('content://')));
      expect(clean, isNot(contains(r'C:\Users')));
      expect(clean, isNot(contains('track01.m4a')));
      expect(clean.length, lessThanOrEqualTo(220));
    });
  });

  group('ProblemLogService persistência e limite de 200 entradas', () {
    late Directory tempDir;
    late ProblemLogService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('prumo_log_test_');
      service = ProblemLogService.forTest();
      await service.init(directory: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('mantém no máximo 200 entradas e gera/limpa relatório', () async {
      for (var i = 0; i < 215; i++) {
        service.record(
          source: 'online_youtube',
          error: StateError('Erro #$i em https://exemplo.com/token=123456789012345678901234'),
        );
      }
      await service.flush();

      final entries = await service.loadEntries();
      expect(entries.length, ProblemLogService.maxEntries);
      expect(entries.first.message, contains('Erro #15'));
      expect(entries.last.message, contains('Erro #214'));
      expect(entries.last.message, isNot(contains('exemplo.com')));

      final report = await service.buildReport(
        appVersion: '1.0.0 (1)',
        platformSummary: 'android-test',
      );
      expect(report, contains('Versão: 1.0.0 (1)'));
      expect(report, contains('Entradas: 200'));

      await service.clear();
      expect(await service.entryCount(), 0);
    });
  });

  group('SettingsRepository armazenamento seguro seletivo', () {
    test('só remove a entrada que lançou exceção e preserva as legíveis', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeSecure = _FakeSecureStorage(
        initial: {
          'lastfm.api_key': 'valid-key-123',
          'lastfm.api_secret': 'valid-secret-456',
          'lastfm.username': 'usuario_prumo',
          'lastfm.session_key': 'corrupted-key',
        },
        failingReadKeys: {'lastfm.session_key'},
      );
      final repo = SettingsRepository(prefs, secureStorage: fakeSecure);

      // Leitura de entradas saudáveis funciona e não apaga nada.
      expect(await repo.loadSecureApiKey(), 'valid-key-123');
      expect(await repo.loadLastfmSecret(), 'valid-secret-456');
      expect(fakeSecure.deletedKeys, isEmpty);

      // Leitura da conta: session_key falha -> só session_key é limpa;
      // api_key, api_secret e username ficam intactos; retorna desconectado com aviso.
      final account = await repo.loadLastfmAccount();
      expect(account.isConnected, isFalse);
      expect(account.sessionExpired, isTrue);
      expect(fakeSecure.deletedKeys, equals(['lastfm.session_key']));
      expect(await repo.loadSecureApiKey(), 'valid-key-123');
      expect(await repo.loadLastfmSecret(), 'valid-secret-456');
    });
  });
}
