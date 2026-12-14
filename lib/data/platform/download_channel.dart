import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Canal nativo Android para o serviço em primeiro plano de downloads
/// (`PrumoDownloadService` com `dataSync`) e gravação via `MediaStore`.
abstract final class DownloadChannel {
  static const _channel = MethodChannel('com.prumo.prumo_mobile/downloads');
  static final _timeoutController = StreamController<void>.broadcast();
  static bool _initialized = false;

  /// Emite evento caso o Android 15+ acione `onTimeout` do serviço `dataSync`.
  static Stream<void> get serviceTimeouts => _timeoutController.stream;

  static void init() {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onDownloadServiceTimeout') {
        if (!_timeoutController.isClosed) {
          _timeoutController.add(null);
        }
      }
    });
  }

  static Future<bool> startOrUpdateForeground({
    required String title,
    required int progress,
  }) async {
    if (!Platform.isAndroid) return true;
    try {
      final ok = await _channel.invokeMethod<bool>('startOrUpdateForeground', {
        'title': title,
        'progress': progress,
      });
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stopForeground() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('stopForeground');
    } catch (_) {}
  }

  /// Retorna bytes livres no armazenamento compartilhado, ou `-1` se indisponível.
  static Future<int> getAvailableBytes() async {
    if (!Platform.isAndroid) return 1 << 30;
    try {
      final bytes = await _channel.invokeMethod<num>('getAvailableBytes');
      return bytes?.toInt() ?? -1;
    } catch (_) {
      return -1;
    }
  }

  static Future<String> getDownloadsRootPath() async {
    if (!Platform.isAndroid) return 'Music/Prumo Downloads';
    try {
      final path = await _channel.invokeMethod<String>('getDownloadsRootPath');
      return path ?? '/storage/emulated/0/Music/Prumo Downloads';
    } catch (_) {
      return '/storage/emulated/0/Music/Prumo Downloads';
    }
  }

  static Future<({String savedPath, String displayName, String rootFolder})>
      saveToMusicDownloads({
    required String tempPath,
    required String artistFolder,
    required String fileName,
    required String mimeType,
    required String title,
    required String artist,
    required String album,
  }) async {
    final raw = await _channel.invokeMapMethod<String, dynamic>(
      'saveToMusicDownloads',
      {
        'tempPath': tempPath,
        'artistFolder': artistFolder,
        'fileName': fileName,
        'mimeType': mimeType,
        'title': title,
        'artist': artist,
        'album': album,
      },
    );
    if (raw == null || (raw['savedPath'] as String?) == null) {
      throw const FormatException('Falha ao salvar arquivo na pasta Música.');
    }
    return (
      savedPath: raw['savedPath'] as String,
      displayName: (raw['displayName'] as String?) ?? fileName,
      rootFolder: (raw['rootFolder'] as String?) ??
          '/storage/emulated/0/Music/Prumo Downloads',
    );
  }
}
