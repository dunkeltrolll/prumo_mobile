import 'package:flutter/services.dart';

/// Ponte nativa com o Storage Access Framework (SAF) do Android para exportar
/// e escolher arquivos `.prumobackup` sem pedir permissão ampla de armazenamento.
abstract final class BackupChannel {
  static const _channel = MethodChannel('com.prumo.prumo_mobile/backup');

  /// Abre o seletor do Android (`ACTION_CREATE_DOCUMENT`) e copia [tempPath]
  /// para o destino escolhido pelo usuário.
  /// Retorna a quantidade de bytes gravados, ou `null` se o usuário cancelou.
  static Future<int?> exportWithSaf({
    required String tempPath,
    required String suggestedName,
  }) async {
    final raw = await _channel.invokeMapMethod<String, dynamic>(
      'exportWithSaf',
      <String, dynamic>{
        'tempPath': tempPath,
        'suggestedName': suggestedName,
      },
    );
    if (raw == null || raw['cancelled'] == true) return null;
    final bytes = raw['bytes'];
    return bytes is num ? bytes.toInt() : 0;
  }

  /// Abre o seletor do Android (`ACTION_OPEN_DOCUMENT`) e copia o arquivo
  /// escolhido para [destTempPath] na pasta temporária privada do app.
  /// Retorna [destTempPath], ou `null` se o usuário cancelou.
  static Future<String?> pickBackupWithSaf({
    required String destTempPath,
  }) async {
    final raw = await _channel.invokeMapMethod<String, dynamic>(
      'pickBackupWithSaf',
      <String, dynamic>{'destTempPath': destTempPath},
    );
    if (raw == null || raw['cancelled'] == true) return null;
    return raw['path'] as String?;
  }
}
