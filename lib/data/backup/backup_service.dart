import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../../core/logging/problem_log_service.dart';
import '../db/app_database.dart';

/// Exceção de domínio com mensagem amigável em pt-BR para o usuário.
class BackupException implements Exception {
  const BackupException(this.userMessage, [this.technicalDetail]);

  final String userMessage;
  final String? technicalDetail;

  @override
  String toString() =>
      technicalDetail == null ? userMessage : '$userMessage ($technicalDetail)';
}

/// Metadados gravados em `manifesto.json` dentro do `.prumobackup`.
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.appVersion,
    required this.schemaVersion,
    required this.exportedAt,
    required this.trackCount,
    required this.playlistCount,
    required this.favoriteCount,
  });

  static const int currentFormatVersion = 1;

  final int formatVersion;
  final String appVersion;
  final int schemaVersion;
  final DateTime exportedAt;
  final int trackCount;
  final int playlistCount;
  final int favoriteCount;

  Map<String, dynamic> toJson() => {
        'formatVersion': formatVersion,
        'appVersion': appVersion,
        'schemaVersion': schemaVersion,
        'exportedAt': exportedAt.toUtc().toIso8601String(),
        'counts': {
          'tracks': trackCount,
          'playlists': playlistCount,
          'favorites': favoriteCount,
        },
        'dbFile': BackupService.dbEntryName,
        'settingsFile': BackupService.settingsEntryName,
      };

  static BackupManifest fromJson(Map<String, dynamic> map) {
    final formatVersion = map['formatVersion'];
    final appVersion = map['appVersion'];
    final schemaVersion = map['schemaVersion'];
    final exportedAtRaw = map['exportedAt'];
    final counts = map['counts'];

    if (formatVersion is! int ||
        formatVersion < 1 ||
        appVersion is! String ||
        schemaVersion is! int ||
        exportedAtRaw is! String ||
        counts is! Map<String, dynamic>) {
      throw const BackupException(
        'Este arquivo não é um backup válido do Prumo.',
        'manifesto.json com campos inválidos',
      );
    }

    final exportedAt = DateTime.tryParse(exportedAtRaw);
    if (exportedAt == null) {
      throw const BackupException(
        'Este arquivo não é um backup válido do Prumo.',
        'data inválida no manifesto.json',
      );
    }

    final tracks = counts['tracks'];
    final playlists = counts['playlists'];
    final favorites = counts['favorites'];
    if (tracks is! int || playlists is! int || favorites is! int) {
      throw const BackupException(
        'Este arquivo não é um backup válido do Prumo.',
        'contagens inválidas no manifesto.json',
      );
    }

    return BackupManifest(
      formatVersion: formatVersion,
      appVersion: appVersion,
      schemaVersion: schemaVersion,
      exportedAt: exportedAt.toLocal(),
      trackCount: tracks,
      playlistCount: playlists,
      favoriteCount: favorites,
    );
  }
}

/// Resultado de uma exportação concluída em arquivo ZIP temporário.
class BackupExportResult {
  const BackupExportResult({
    required this.zipFile,
    required this.bytes,
    required this.manifest,
  });

  final File zipFile;
  final int bytes;
  final BackupManifest manifest;
}

/// Resultado da inspeção/validação de um arquivo `.prumobackup` antes de restaurar.
class InspectedBackup {
  const InspectedBackup({
    required this.manifest,
    required this.stagingDir,
    required this.extractedDbPath,
    required this.settingsMap,
  });

  final BackupManifest manifest;
  final Directory stagingDir;
  final String extractedDbPath;
  final Map<String, dynamic> settingsMap;

  Future<void> dispose() async {
    try {
      if (await stagingDir.exists()) {
        await stagingDir.delete(recursive: true);
      }
    } catch (_) {}
  }
}

/// Resultado de uma restauração bem-sucedida.
class BackupRestoreResult {
  const BackupRestoreResult({
    required this.database,
    required this.manifest,
    required this.verifiedTrackCount,
    required this.revertedToOnlineCount,
    required this.missingLocalCount,
  });

  final AppDatabase database;
  final BackupManifest manifest;
  final int verifiedTrackCount;
  final int revertedToOnlineCount;
  final int missingLocalCount;
}

/// Serviço completo de exportação, validação, restauração com rollback e
/// reconciliação pós-restauração do Prumo Mobile.
abstract final class BackupService {
  static const String manifestEntryName = 'manifesto.json';
  static const String dbEntryName = 'prumo_library.sqlite';
  static const String settingsEntryName = 'settings.json';

  static const String prefLastBackupAt = 'backup.last_export_at';
  static const String prefReminderDismissedAt = 'backup.reminder_dismissed_at';

  /// Lista ESTRITAMENTE PERMITIDA de preferências incluídas no `settings.json`.
  /// Nenhuma credencial, chave de API, segredo, session key, token ou username
  /// entra aqui.
  static const Set<String> allowedSettingsKeys = {
    // Visual
    'visual.theme',
    'visual.style',
    'visual.accent',
    'visual.animations',
    'visual.card_show_year',
    'visual.card_show_codec',
    'visual.card_show_bitrate',
    'visual.card_show_play_count',
    // Reprodução
    'playback.play_count_mode',
    'playback.play_count_seconds',
    'playback.play_count_percent',
    'playback.shuffle_scope',
    'playback.replay_gain_mode',
    'playback.gapless_enabled',
    'playback.online_listening_enabled',
    'playback.online_wifi_only',
    'playback.download_wifi_only',
    'playback.restore_last_session',
    'playback.crossfade_seconds',
    'playback.auto_mix_everywhere',
    'playback.fetch_lyrics_online',
    'playback.fetch_bio_online',
    'playback.auto_translate_bio',
    // Equalizador
    'eq.enabled',
    'eq.preset_id',
    'eq.bands_json',
    'eq.volume_boost_db',
    // Last.fm (somente preferências não-sensíveis)
    'lastfm.show_profile_tab',
    'lastfm.stop_scrobbles',
    'lastfm.send_scrobble_on_play',
    'lastfm.pause_after_16h',
    'lastfm.count_source',
    'lastfm.load_more_batch',
  };

  /// Chaves que JAMAIS podem constar no `settings.json` (checagem defensiva dupla).
  static const Set<String> _forbiddenSensitiveKeys = {
    'lastfm.api_key',
    'playback.lastfm_api_key',
    'lastfm.api_secret',
    'lastfm.session_key',
    'lastfm.username',
    'lastfm.avatar_url',
    'lastfm.session_expired',
  };

  /// Gera o nome padrão `prumo-backup-AAAA-MM-DD.prumobackup`.
  static String buildBackupFileName(DateTime date) {
    final local = date.toLocal();
    final yyyy = local.year.toString().padLeft(4, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    return 'prumo-backup-$yyyy-$mm-$dd.prumobackup';
  }

  /// Valida compatibilidade da versão de esquema do backup.
  static void validateSchemaVersion({
    required int backupSchemaVersion,
    required int appSchemaVersion,
  }) {
    if (backupSchemaVersion <= 0) {
      throw const BackupException(
        'Este arquivo não é um backup válido do Prumo.',
        'schemaVersion <= 0',
      );
    }
    if (backupSchemaVersion > appSchemaVersion) {
      throw const BackupException(
        'Este backup foi feito numa versão mais nova do Prumo. '
        'Atualize o app antes de restaurar.',
        'schemaVersion mais novo que o app',
      );
    }
  }

  /// Decide se o lembrete discreto de backup (30 dias) deve aparecer.
  static bool shouldShowBackupReminder({
    required DateTime? lastBackupAt,
    required DateTime? dismissedAt,
    required int trackCount,
    DateTime? now,
  }) {
    if (trackCount <= 0) return false;
    final ref = now ?? DateTime.now();
    if (dismissedAt != null && ref.difference(dismissedAt).inDays < 30) {
      return false;
    }
    if (lastBackupAt == null) return true;
    return ref.difference(lastBackupAt).inDays >= 30;
  }

  static DateTime? loadLastBackupAt(SharedPreferences prefs) {
    final raw = prefs.getString(prefLastBackupAt);
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  static Future<void> saveLastBackupAt(
    SharedPreferences prefs,
    DateTime when,
  ) async {
    await prefs.setString(prefLastBackupAt, when.toUtc().toIso8601String());
  }

  static DateTime? loadReminderDismissedAt(SharedPreferences prefs) {
    final raw = prefs.getString(prefReminderDismissedAt);
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  static Future<void> dismissReminder(SharedPreferences prefs) async {
    await prefs.setString(
      prefReminderDismissedAt,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  /// Extrai APENAS as chaves permitidas de [prefs], verificando que nenhuma
  /// chave sensível (incluindo a chave legada da API do Last.fm) entre.
  static Map<String, dynamic> extractAllowedSettings(SharedPreferences prefs) {
    final out = <String, dynamic>{};
    for (final key in allowedSettingsKeys) {
      if (_forbiddenSensitiveKeys.contains(key)) continue;
      if (!prefs.containsKey(key)) continue;
      final value = prefs.get(key);
      if (value is String ||
          value is bool ||
          value is int ||
          value is double ||
          value is List<String>) {
        out[key] = value;
      }
    }
    // Verificação defensiva final antes de serializar.
    for (final forbidden in _forbiddenSensitiveKeys) {
      out.remove(forbidden);
    }
    return out;
  }

  /// Aplica apenas chaves da lista permitida ao [prefs].
  static Future<void> applyAllowedSettings(
    SharedPreferences prefs,
    Map<String, dynamic> map,
  ) async {
    for (final key in allowedSettingsKeys) {
      if (_forbiddenSensitiveKeys.contains(key)) continue;
      if (!map.containsKey(key)) {
        await prefs.remove(key);
        continue;
      }
      final val = map[key];
      if (val is String) {
        await prefs.setString(key, val);
      } else if (val is bool) {
        await prefs.setBool(key, val);
      } else if (val is int) {
        await prefs.setInt(key, val);
      } else if (val is double) {
        await prefs.setDouble(key, val);
      } else if (val is List) {
        final strings = val.whereType<String>().toList();
        await prefs.setStringList(key, strings);
      }
    }
  }

  /// Obtém o caminho real do arquivo SQLite aberto por [db] via `PRAGMA database_list`.
  static Future<String> resolveDatabaseFilePath(AppDatabase db) async {
    final rows = await db.customSelect('PRAGMA database_list').get();
    for (final row in rows) {
      if (row.read<String>('name') == 'main') {
        final file = row.read<String>('file');
        if (file.isNotEmpty) return file;
      }
    }
    throw const BackupException(
      'Não foi possível localizar o banco de dados do app.',
      'PRAGMA database_list sem caminho main',
    );
  }

  /// Cria uma cópia CONSISTENTE do banco via `VACUUM INTO`, limpa `download_queue`
  /// e `scrobble_queue` apenas na cópia exportada, junta com `settings.json` e
  /// `manifesto.json` e gera o arquivo `.prumobackup` (ZIP) em [workingDir].
  static Future<BackupExportResult> createBackupArchive({
    required AppDatabase db,
    required SharedPreferences prefs,
    required Directory workingDir,
    required String appVersion,
    DateTime? now,
  }) async {
    final exportTime = now ?? DateTime.now();
    final stagingDir = await workingDir.createTemp('prumo_export_');
    final tempDbPath = p.join(stagingDir.path, dbEntryName);
    final zipPath = p.join(workingDir.path, buildBackupFileName(exportTime));

    try {
      // 1) Cópia consistente do banco aberto via VACUUM INTO (nunca cópia crua).
      final escaped = tempDbPath.replaceAll("'", "''");
      await db.customStatement("VACUUM INTO '$escaped'");

      // 2) Limpa filas efêmeras somente na cópia exportada e coleta contagens.
      late final int trackCount;
      late final int playlistCount;
      late final int favoriteCount;
      final copyDb = sqlite.sqlite3.open(tempDbPath);
      try {
        if (_tableExists(copyDb, 'download_queue')) {
          copyDb.execute('DELETE FROM download_queue');
        }
        if (_tableExists(copyDb, 'scrobble_queue')) {
          copyDb.execute('DELETE FROM scrobble_queue');
        }
        copyDb.execute('VACUUM');

        trackCount = _scalarInt(copyDb, 'SELECT COUNT(*) FROM tracks');
        playlistCount = _scalarInt(copyDb, 'SELECT COUNT(*) FROM playlists');
        favoriteCount = _scalarInt(
          copyDb,
          'SELECT COUNT(*) FROM tracks WHERE is_favorite = 1',
        );
      } finally {
        copyDb.close();
      }

      // 3) Monta settings.json (lista permitida, sem credenciais) e manifesto.json.
      final settingsMap = extractAllowedSettings(prefs);
      final manifest = BackupManifest(
        formatVersion: BackupManifest.currentFormatVersion,
        appVersion: appVersion,
        schemaVersion: db.schemaVersion,
        exportedAt: exportTime,
        trackCount: trackCount,
        playlistCount: playlistCount,
        favoriteCount: favoriteCount,
      );

      final manifestBytes = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(manifest.toJson()),
      );
      final settingsBytes = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(settingsMap),
      );
      final dbBytes = await File(tempDbPath).readAsBytes();

      // 4) Empacota tudo em ZIP padrão.
      final archive = Archive()
        ..addFile(ArchiveFile(manifestEntryName, manifestBytes.length, manifestBytes))
        ..addFile(ArchiveFile(settingsEntryName, settingsBytes.length, settingsBytes))
        ..addFile(ArchiveFile(dbEntryName, dbBytes.length, dbBytes));

      final encoded = ZipEncoder().encode(archive);
      final zipFile = File(zipPath);
      await zipFile.writeAsBytes(encoded, flush: true);

      return BackupExportResult(
        zipFile: zipFile,
        bytes: encoded.length,
        manifest: manifest,
      );
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'backup_export',
        error: e,
        stackTrace: st,
        context: 'Falha ao gerar arquivo de backup',
      );
      if (e is BackupException) rethrow;
      throw const BackupException(
        'Não foi possível gerar o arquivo de backup.',
      );
    } finally {
      try {
        if (await stagingDir.exists()) {
          await stagingDir.delete(recursive: true);
        }
      } catch (_) {}
    }
  }

  /// Valida um arquivo `.prumobackup` ANTES de alterar qualquer dado do app:
  /// integridade do ZIP, `manifesto.json`, `schemaVersion` e `PRAGMA integrity_check`.
  static Future<InspectedBackup> inspectBackupArchive({
    required File zipFile,
    required Directory workingDir,
    required int appSchemaVersion,
  }) async {
    final stagingDir = await workingDir.createTemp('prumo_inspect_');
    try {
      if (!await zipFile.exists()) {
        throw const BackupException('Arquivo de backup não encontrado.');
      }

      final bytes = await zipFile.readAsBytes();
      if (bytes.isEmpty) {
        throw const BackupException('O arquivo escolhido está vazio.');
      }

      late final Archive archive;
      try {
        archive = ZipDecoder().decodeBytes(bytes, verify: true);
      } catch (_) {
        throw const BackupException(
          'Este arquivo está corrompido ou não é um backup válido do Prumo.',
        );
      }

      ArchiveFile? manifestEntry;
      ArchiveFile? dbEntry;
      ArchiveFile? settingsEntry;

      for (final file in archive.files) {
        if (!file.isFile) continue;
        final name = file.name;
        if (name.contains('..') ||
            name.startsWith('/') ||
            name.contains('\\')) {
          throw const BackupException(
            'Este arquivo não é um backup válido do Prumo.',
            'entrada insegura no ZIP',
          );
        }
        if (name == manifestEntryName) {
          manifestEntry = file;
        } else if (name == dbEntryName) {
          dbEntry = file;
        } else if (name == settingsEntryName) {
          settingsEntry = file;
        }
      }

      if (manifestEntry == null || dbEntry == null || settingsEntry == null) {
        throw const BackupException(
          'Este arquivo não é um backup válido do Prumo (conteúdo incompleto).',
        );
      }

      // Valida manifesto.json
      final dynamic manifestDecoded;
      try {
        manifestDecoded = jsonDecode(utf8.decode(manifestEntry.content as List<int>));
      } catch (_) {
        throw const BackupException(
          'O manifesto deste backup está corrompido.',
        );
      }
      if (manifestDecoded is! Map<String, dynamic>) {
        throw const BackupException(
          'Este arquivo não é um backup válido do Prumo.',
        );
      }
      final manifest = BackupManifest.fromJson(manifestDecoded);
      validateSchemaVersion(
        backupSchemaVersion: manifest.schemaVersion,
        appSchemaVersion: appSchemaVersion,
      );

      // Valida settings.json
      final dynamic settingsDecoded;
      try {
        settingsDecoded = jsonDecode(utf8.decode(settingsEntry.content as List<int>));
      } catch (_) {
        throw const BackupException(
          'As configurações deste backup estão corrompidas.',
        );
      }
      if (settingsDecoded is! Map<String, dynamic>) {
        throw const BackupException(
          'As configurações deste backup são inválidas.',
        );
      }

      // Extrai banco e roda PRAGMA integrity_check em modo somente leitura.
      final extractedDbPath = p.join(stagingDir.path, dbEntryName);
      await File(extractedDbPath).writeAsBytes(
        dbEntry.content as List<int>,
        flush: true,
      );

      sqlite.Database? checkDb;
      try {
        checkDb = sqlite.sqlite3.open(
          extractedDbPath,
          mode: sqlite.OpenMode.readOnly,
        );
        final integrityRows = checkDb.select('PRAGMA integrity_check');
        final integrityOk = integrityRows.length == 1 &&
            (integrityRows.first.columnAt(0)?.toString().toLowerCase() == 'ok');
        if (!integrityOk) {
          throw const BackupException(
            'O banco de dados dentro deste backup está corrompido.',
          );
        }

        final userVersion = _scalarInt(checkDb, 'PRAGMA user_version');
        if (userVersion > appSchemaVersion) {
          throw const BackupException(
            'Este backup foi feito numa versão mais nova do Prumo. '
            'Atualize o app antes de restaurar.',
          );
        }

        if (!_tableExists(checkDb, 'tracks')) {
          throw const BackupException(
            'Este arquivo não contém uma biblioteca válida do Prumo.',
          );
        }
      } on BackupException {
        rethrow;
      } catch (_) {
        throw const BackupException(
          'O banco de dados dentro deste backup não pôde ser aberto ou está corrompido.',
        );
      } finally {
        checkDb?.close();
      }

      return InspectedBackup(
        manifest: manifest,
        stagingDir: stagingDir,
        extractedDbPath: extractedDbPath,
        settingsMap: settingsDecoded,
      );
    } catch (e, st) {
      try {
        if (await stagingDir.exists()) {
          await stagingDir.delete(recursive: true);
        }
      } catch (_) {}
      ProblemLogService.instance.record(
        source: 'backup_validate',
        error: e,
        stackTrace: st,
        context: 'Backup recusado na validação',
      );
      if (e is BackupException) rethrow;
      throw const BackupException(
        'Não foi possível validar o arquivo de backup.',
      );
    }
  }

  /// Executa a restauração segura com cópia de segurança (rollback automático).
  ///
  /// 1) Salva cópia consistente dos dados atuais em [rollbackDir].
  /// 2) Chama [prepareForRestore] (pausa player, para downloads, fecha banco atual).
  /// 3) Substitui o arquivo do banco e aplica as preferências permitidas.
  /// 4) Reabre via [openDatabase], valida leitura básica (`COUNT(*)`) e reconcilia
  ///    faixas baixadas cujo arquivo local não exista mais.
  /// 5) Em qualquer falha após o passo 2, restaura automaticamente a cópia de
  ///    segurança em [rollbackDir] e lança [BackupException].
  static Future<BackupRestoreResult> executeRestore({
    required AppDatabase currentDb,
    required SharedPreferences prefs,
    required InspectedBackup inspected,
    required Directory rollbackDir,
    required Future<void> Function() prepareForRestore,
    required Future<AppDatabase> Function() openDatabase,
  }) async {
    final dbFilePath = await resolveDatabaseFilePath(currentDb);

    // 1) Cria cópia de segurança dos dados atuais num diretório temporário e
    //    só substitui rollbackDir depois de concluída com sucesso.
    final tempRollback = await rollbackDir.parent.createTemp('prumo_rb_stage_');
    final stagedRbDb = p.join(tempRollback.path, dbEntryName);
    final stagedRbSettings = p.join(tempRollback.path, settingsEntryName);
    try {
      final escaped = stagedRbDb.replaceAll("'", "''");
      await currentDb.customStatement("VACUUM INTO '$escaped'");
      final currentSettings = extractAllowedSettings(prefs);
      await File(stagedRbSettings).writeAsString(
        jsonEncode(currentSettings),
        flush: true,
      );

      if (await rollbackDir.exists()) {
        await rollbackDir.delete(recursive: true);
      }
      await rollbackDir.create(recursive: true);
      await File(stagedRbDb).copy(p.join(rollbackDir.path, dbEntryName));
      await File(stagedRbSettings)
          .copy(p.join(rollbackDir.path, settingsEntryName));
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'backup_restore',
        error: e,
        stackTrace: st,
        context: 'Falha ao criar cópia de segurança antes de restaurar',
      );
      throw const BackupException(
        'Não foi possível criar a cópia de segurança dos dados atuais. '
        'Nada foi alterado.',
      );
    } finally {
      try {
        if (await tempRollback.exists()) {
          await tempRollback.delete(recursive: true);
        }
      } catch (_) {}
    }

    // 2) Encerra player, downloads, fluxos e fecha o banco atual.
    await prepareForRestore();

    AppDatabase? reopenedDb;
    try {
      // 3) Remove WAL/SHM antigos e substitui o banco + preferências.
      await _deleteSidecars(dbFilePath);
      await File(inspected.extractedDbPath).copy(dbFilePath);
      await applyAllowedSettings(prefs, inspected.settingsMap);

      // 4) Reabre o banco (rodando migrações do Drift se o backup for antigo)
      //    e valida uma leitura básica antes de liberar o app.
      reopenedDb = await openDatabase();
      final countRow = await reopenedDb
          .customSelect('SELECT COUNT(*) AS c FROM tracks')
          .getSingle();
      final verifiedTrackCount = countRow.read<int>('c');

      // 5) Reconcilia faixas cujo arquivo local não existe neste aparelho.
      final recon = await reconcileMissingFilesAfterRestore(reopenedDb);

      return BackupRestoreResult(
        database: reopenedDb,
        manifest: inspected.manifest,
        verifiedTrackCount: verifiedTrackCount,
        revertedToOnlineCount: recon.revertedToOnline,
        missingLocalCount: recon.missingLocal,
      );
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'backup_restore',
        error: e,
        stackTrace: st,
        context: 'Falha durante restauração; aplicando rollback automático',
      );

      // Rollback automático para os dados anteriores.
      try {
        await reopenedDb?.close();
      } catch (_) {}
      try {
        await _deleteSidecars(dbFilePath);
        final rbDbFile = File(p.join(rollbackDir.path, dbEntryName));
        if (await rbDbFile.exists()) {
          await rbDbFile.copy(dbFilePath);
        }
        final rbSettingsFile = File(p.join(rollbackDir.path, settingsEntryName));
        if (await rbSettingsFile.exists()) {
          final decoded = jsonDecode(await rbSettingsFile.readAsString());
          if (decoded is Map<String, dynamic>) {
            await applyAllowedSettings(prefs, decoded);
          }
        }
      } catch (rbErr, rbSt) {
        ProblemLogService.instance.record(
          source: 'backup_rollback',
          error: rbErr,
          stackTrace: rbSt,
          context: 'Erro secundário ao restaurar cópia de segurança',
        );
      }

      if (e is BackupException) rethrow;
      throw const BackupException(
        'Ocorreu um erro ao restaurar o backup. '
        'Seus dados anteriores foram mantidos automaticamente.',
      );
    }
  }

  /// Reconcilia faixas `source = 'local'` cujo arquivo não existe mais no disco:
  /// - Se tiverem `onlineId`, voltam a ser online (`youtube` ou `soundcloud`),
  ///   preservando favoritos, playlists e contagens.
  /// - Se forem puramente locais, limpa `coverPath` inexistente para evitar erro
  ///   na interface até o usuário rodar "Reescanear tudo".
  static Future<({int revertedToOnline, int missingLocal})>
      reconcileMissingFilesAfterRestore(AppDatabase db) async {
    var revertedToOnline = 0;
    var missingLocal = 0;

    final localRows = await (db.select(db.tracks)
          ..where((t) => t.source.equals('local')))
        .get();

    for (final row in localRows) {
      final exists = await File(row.path).exists();
      if (exists) continue;

      final coverExists =
          row.coverPath != null && await File(row.coverPath!).exists();

      final onlineId = row.onlineId;
      if (onlineId != null && onlineId.isNotEmpty) {
        final provider = (row.pageUrl?.contains('soundcloud.com') ?? false)
            ? 'soundcloud'
            : 'youtube';
        final onlinePath = 'online:$provider:$onlineId';

        // Evita conflito de UNIQUE(path) se já existir outra linha com esse onlinePath.
        final conflict = await (db.select(db.tracks)
              ..where((t) => t.path.equals(onlinePath)))
            .getSingleOrNull();
        final targetPath =
            (conflict == null || conflict.id == row.id) ? onlinePath : row.path;

        await (db.update(db.tracks)..where((t) => t.id.equals(row.id))).write(
          TracksCompanion(
            source: Value(provider),
            path: Value(targetPath),
            coverPath: coverExists ? Value(row.coverPath) : const Value(null),
          ),
        );
        revertedToOnline++;
      } else {
        if (!coverExists && row.coverPath != null) {
          await (db.update(db.tracks)..where((t) => t.id.equals(row.id))).write(
            const TracksCompanion(coverPath: Value(null)),
          );
        }
        missingLocal++;
      }
    }

    return (
      revertedToOnline: revertedToOnline,
      missingLocal: missingLocal,
    );
  }

  static Future<void> _deleteSidecars(String dbFilePath) async {
    for (final suffix in const ['-wal', '-shm', '-journal']) {
      final sidecar = File('$dbFilePath$suffix');
      try {
        if (await sidecar.exists()) {
          await sidecar.delete();
        }
      } catch (_) {}
    }
  }

  static bool _tableExists(sqlite.Database db, String tableName) {
    final rows = db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      [tableName],
    );
    return rows.isNotEmpty;
  }

  static int _scalarInt(sqlite.Database db, String sql) {
    final rows = db.select(sql);
    if (rows.isEmpty) return 0;
    final val = rows.first.columnAt(0);
    return val is int ? val : int.tryParse(val?.toString() ?? '') ?? 0;
  }
}
