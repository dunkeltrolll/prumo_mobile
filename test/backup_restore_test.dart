import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:prumo_mobile/data/backup/backup_service.dart';
import 'package:prumo_mobile/data/db/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  group('BackupService regras puras', () {
    test('gera nome padrão prumo-backup-AAAA-MM-DD.prumobackup', () {
      final name = BackupService.buildBackupFileName(DateTime(2026, 12, 5));
      expect(name, 'prumo-backup-2026-12-05.prumobackup');
    });

    test('valida manifesto.json e regra de versão de esquema', () {
      final manifest = BackupManifest(
        formatVersion: 1,
        appVersion: '1.0.0 (1)',
        schemaVersion: 10,
        exportedAt: DateTime.utc(2026, 12, 1, 15, 30),
        trackCount: 42,
        playlistCount: 3,
        favoriteCount: 7,
      );
      final parsed = BackupManifest.fromJson(manifest.toJson());
      expect(parsed.trackCount, 42);
      expect(parsed.playlistCount, 3);
      expect(parsed.favoriteCount, 7);
      expect(parsed.schemaVersion, 10);

      // Versão igual ou mais antiga: aceita
      BackupService.validateSchemaVersion(
        backupSchemaVersion: 10,
        appSchemaVersion: 12,
      );
      BackupService.validateSchemaVersion(
        backupSchemaVersion: 8,
        appSchemaVersion: 12,
      );

      // Versão mais nova: recusa pedindo atualização do app
      expect(
        () => BackupService.validateSchemaVersion(
          backupSchemaVersion: 13,
          appSchemaVersion: 12,
        ),
        throwsA(
          isA<BackupException>().having(
            (e) => e.userMessage,
            'userMessage',
            contains('Atualize o app'),
          ),
        ),
      );
    });

    test('extrai apenas chaves da lista permitida e exclui chaves/credenciais', () async {
      SharedPreferences.setMockInitialValues({
        'visual.theme': 'dark',
        'playback.gapless_enabled': false,
        'eq.enabled': true,
        'lastfm.show_profile_tab': true,
        // Chaves proibidas (incluindo legada da API do Last.fm)
        'lastfm.api_key': 'SECRET_API_KEY_123',
        'playback.lastfm_api_key': 'LEGACY_SECRET_API_KEY',
        'lastfm.api_secret': 'SUPER_SECRET',
        'lastfm.session_key': 'SESSION_KEY_XYZ',
        'lastfm.username': 'meu_usuario',
        'lastfm.avatar_url': 'https://example.com/avatar.jpg',
        'chave.desconhecida': 'nao_deve_entrar',
      });
      final prefs = await SharedPreferences.getInstance();

      final exported = BackupService.extractAllowedSettings(prefs);

      expect(exported['visual.theme'], 'dark');
      expect(exported['playback.gapless_enabled'], false);
      expect(exported['eq.enabled'], true);
      expect(exported['lastfm.show_profile_tab'], true);

      expect(exported.containsKey('lastfm.api_key'), isFalse);
      expect(exported.containsKey('playback.lastfm_api_key'), isFalse);
      expect(exported.containsKey('lastfm.api_secret'), isFalse);
      expect(exported.containsKey('lastfm.session_key'), isFalse);
      expect(exported.containsKey('lastfm.username'), isFalse);
      expect(exported.containsKey('lastfm.avatar_url'), isFalse);
      expect(exported.containsKey('chave.desconhecida'), isFalse);
    });

    test('lembrete discreto de 30 dias respeita biblioteca vazia e dispensa', () {
      final now = DateTime(2026, 12, 1);

      expect(
        BackupService.shouldShowBackupReminder(
          lastBackupAt: null,
          dismissedAt: null,
          trackCount: 0,
          now: now,
        ),
        isFalse,
      );
      expect(
        BackupService.shouldShowBackupReminder(
          lastBackupAt: null,
          dismissedAt: null,
          trackCount: 10,
          now: now,
        ),
        isTrue,
      );
      expect(
        BackupService.shouldShowBackupReminder(
          lastBackupAt: DateTime(2026, 11, 20),
          dismissedAt: null,
          trackCount: 10,
          now: now,
        ),
        isFalse,
      );
      expect(
        BackupService.shouldShowBackupReminder(
          lastBackupAt: DateTime(2026, 10, 15),
          dismissedAt: null,
          trackCount: 10,
          now: now,
        ),
        isTrue,
      );
      expect(
        BackupService.shouldShowBackupReminder(
          lastBackupAt: DateTime(2026, 10, 15),
          dismissedAt: DateTime(2026, 11, 25),
          trackCount: 10,
          now: now,
        ),
        isFalse,
      );
    });
  });

  group('BackupService ida e volta, substituição e rollback', () {
    late Directory tempRoot;

    setUp(() async {
      tempRoot = await Directory.systemTemp.createTemp('prumo_backup_test_');
    });

    tearDown(() async {
      if (await tempRoot.exists()) {
        await tempRoot.delete(recursive: true);
      }
    });

    test('exporta sem filas efêmeras, substitui banco com dados diferentes e reconcilia faixa baixada ausente', () async {
      // 1) Cria arquivo de música real para 1 faixa local e deixa 1 faixa baixada sem arquivo no disco.
      final existingAudioFile = File(p.join(tempRoot.path, 'existente.mp3'));
      await existingAudioFile.writeAsBytes([1, 2, 3, 4]);

      final dbAFile = File(p.join(tempRoot.path, 'db_a.sqlite'));
      final dbA = AppDatabase(NativeDatabase(dbAFile));

      final t1Id = await dbA.into(dbA.tracks).insert(
            TracksCompanion.insert(
              path: existingAudioFile.path,
              title: 'Faixa Local Real',
              artist: 'Artista A',
              album: 'Álbum A',
              codec: 'MP3',
              playCount: const Value(12),
              isFavorite: const Value(true),
            ),
          );
      await dbA.into(dbA.tracks).insert(
            TracksCompanion.insert(
              path: p.join(tempRoot.path, 'baixada_que_sumiu.m4a'),
              title: 'Faixa Baixada Online',
              artist: 'Artista Online',
              album: 'YouTube',
              codec: 'M4A',
              source: const Value('local'),
              onlineId: const Value('yt_abc123'),
              pageUrl: const Value('https://youtube.com/watch?v=yt_abc123'),
              playCount: const Value(5),
              isFavorite: const Value(true),
            ),
          );
      final plId = await dbA.into(dbA.playlists).insert(
            PlaylistsCompanion.insert(name: 'Minha Playlist A'),
          );
      await dbA.into(dbA.playlistTracks).insert(
            PlaylistTracksCompanion.insert(
              playlistId: plId,
              trackId: t1Id,
              position: 0,
            ),
          );
      // Popula filas efêmeras que NÃO devem ir para o backup.
      await dbA.into(dbA.downloadQueue).insert(
            DownloadQueueCompanion.insert(
              source: 'youtube',
              onlineId: 'dl_temp',
              title: 'Em andamento',
              artist: 'Artista',
            ),
          );
      await dbA.into(dbA.scrobbleQueue).insert(
            ScrobbleQueueCompanion.insert(
              artist: 'Artista A',
              title: 'Faixa Local Real',
              album: 'Álbum A',
              durationSec: 200,
              timestampSec: 1700000000,
            ),
          );

      SharedPreferences.setMockInitialValues({
        'visual.accent': 'green',
        'playback.gapless_enabled': false,
        'lastfm.api_key': 'NAO_DEVE_EXPORTAR',
      });
      final prefs = await SharedPreferences.getInstance();

      // 2) Exporta backup do Banco A.
      final exported = await BackupService.createBackupArchive(
        db: dbA,
        prefs: prefs,
        workingDir: tempRoot,
        appVersion: '1.0.0 (1)',
      );
      await dbA.close();

      expect(exported.manifest.trackCount, 2);
      expect(exported.manifest.playlistCount, 1);
      expect(exported.manifest.favoriteCount, 2);

      // 3) Inspeciona o ZIP e confirma que download_queue e scrobble_queue foram limpas.
      final inspected = await BackupService.inspectBackupArchive(
        zipFile: exported.zipFile,
        workingDir: tempRoot,
        appSchemaVersion: 12,
      );
      final checkDb = sqlite.sqlite3.open(
        inspected.extractedDbPath,
        mode: sqlite.OpenMode.readOnly,
      );
      try {
        expect(
          checkDb.select('SELECT COUNT(*) FROM download_queue').first.columnAt(0),
          0,
        );
        expect(
          checkDb.select('SELECT COUNT(*) FROM scrobble_queue').first.columnAt(0),
          0,
        );
      } finally {
        checkDb.close();
      }
      expect(inspected.settingsMap.containsKey('lastfm.api_key'), isFalse);

      // 4) Cria Banco B com dados COMPLETAMENTE diferentes.
      final dbBFile = File(p.join(tempRoot.path, 'db_b.sqlite'));
      final dbB = AppDatabase(NativeDatabase(dbBFile));
      await dbB.into(dbB.tracks).insert(
            TracksCompanion.insert(
              path: '/caminho/antigo/outra.mp3',
              title: 'Faixa Antiga do Banco B',
              artist: 'Artista B',
              album: 'Álbum B',
              codec: 'MP3',
            ),
          );
      await prefs.setString('visual.accent', 'orange');

      // 5) Restaura Backup A por cima do Banco B.
      final rollbackDir = Directory(p.join(tempRoot.path, 'rollback'));
      final result = await BackupService.executeRestore(
        currentDb: dbB,
        prefs: prefs,
        inspected: inspected,
        rollbackDir: rollbackDir,
        prepareForRestore: () => dbB.close(),
        openDatabase: () async => AppDatabase(NativeDatabase(dbBFile)),
      );
      await inspected.dispose();

      // Confirma que os dados do Banco B foram substituídos pelos do Banco A.
      expect(result.verifiedTrackCount, 2);
      expect(result.revertedToOnlineCount, 1);
      expect(result.missingLocalCount, 0);

      final restoredTracks = await result.database.select(result.database.tracks).get();
      expect(restoredTracks.any((t) => t.title == 'Faixa Antiga do Banco B'), isFalse);
      expect(restoredTracks.any((t) => t.title == 'Faixa Local Real' && t.playCount == 12), isTrue);

      final reverted = restoredTracks.firstWhere((t) => t.title == 'Faixa Baixada Online');
      expect(reverted.source, 'youtube');
      expect(reverted.path, 'online:youtube:yt_abc123');
      expect(reverted.isFavorite, isTrue);
      expect(reverted.playCount, 5);

      expect(prefs.getString('visual.accent'), 'green');
      expect(prefs.getBool('playback.gapless_enabled'), isFalse);
      expect(await rollbackDir.exists(), isTrue);

      await result.database.close();
    });

    test('recusa arquivo corrompido e executa rollback automático se a restauração falhar', () async {
      // 1) Arquivo corrompido é recusado na validação antes de tocar no banco.
      final badFile = File(p.join(tempRoot.path, 'corrompido.prumobackup'));
      await badFile.writeAsString('isso nao e um zip valido');
      await expectLater(
        () => BackupService.inspectBackupArchive(
          zipFile: badFile,
          workingDir: tempRoot,
          appSchemaVersion: 12,
        ),
        throwsA(isA<BackupException>()),
      );

      // 2) Simula falha durante executeRestore após fechar o banco: rollback preserva Banco Original.
      final dbOrigFile = File(p.join(tempRoot.path, 'db_orig.sqlite'));
      final dbOrig = AppDatabase(NativeDatabase(dbOrigFile));
      await dbOrig.into(dbOrig.tracks).insert(
            TracksCompanion.insert(
              path: '/musica/intacta.mp3',
              title: 'Faixa Que Deve Sobreviver',
              artist: 'Artista Original',
              album: 'Álbum Original',
              codec: 'FLAC',
            ),
          );

      SharedPreferences.setMockInitialValues({'visual.accent': 'pink'});
      final prefs = await SharedPreferences.getInstance();

      // Cria um backup válido (vazio) apenas para passar da inspeção.
      final emptyDbFile = File(p.join(tempRoot.path, 'db_empty.sqlite'));
      final emptyDb = AppDatabase(NativeDatabase(emptyDbFile));
      final exported = await BackupService.createBackupArchive(
        db: emptyDb,
        prefs: prefs,
        workingDir: tempRoot,
        appVersion: '1.0.0 (1)',
      );
      await emptyDb.close();
      final inspected = await BackupService.inspectBackupArchive(
        zipFile: exported.zipFile,
        workingDir: tempRoot,
        appSchemaVersion: 12,
      );

      final rollbackDir = Directory(p.join(tempRoot.path, 'rollback_fail'));
      await expectLater(
        () => BackupService.executeRestore(
          currentDb: dbOrig,
          prefs: prefs,
          inspected: inspected,
          rollbackDir: rollbackDir,
          prepareForRestore: () => dbOrig.close(),
          openDatabase: () async => throw StateError('Falha simulada ao reabrir'),
        ),
        throwsA(isA<BackupException>()),
      );
      await inspected.dispose();

      // Reabre o banco original e confirma que os dados sobreviveram ao rollback!
      final reopened = AppDatabase(NativeDatabase(dbOrigFile));
      final tracks = await reopened.select(reopened.tracks).get();
      expect(tracks.length, 1);
      expect(tracks.first.title, 'Faixa Que Deve Sobreviver');
      expect(prefs.getString('visual.accent'), 'pink');
      await reopened.close();
    });
  });
}
