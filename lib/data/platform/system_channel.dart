import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Canal nativo Android para otimização de bateria e clique na notificação
/// de mídia (conectado ao `MainActivity`).
abstract final class SystemChannel {
  static const _channel = MethodChannel('com.prumo.prumo_mobile/system');
  static final _notificationClickController =
      StreamController<void>.broadcast();
  static bool _initialized = false;

  /// Emite um evento quando o usuário toca no cartão de mídia da notificação.
  static Stream<void> get mediaNotificationClicks =>
      _notificationClickController.stream;

  static void init() {
    if (_initialized) return;
    _initialized = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onMediaNotificationClick') {
        if (!_notificationClickController.isClosed) {
          _notificationClickController.add(null);
        }
      }
    });
  }

  /// Retorna `true` se o app está liberado das restrições de bateria do Android.
  static Future<bool> isIgnoringBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;
    try {
      final res =
          await _channel.invokeMethod<bool>('isIgnoringBatteryOptimizations');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Abre o diálogo do sistema para permitir uso sem restrição de bateria
  /// (com fallback para a lista de otimização de bateria).
  static Future<bool> requestIgnoreBatteryOptimizations() async {
    if (!Platform.isAndroid) return true;
    try {
      final res = await _channel
          .invokeMethod<bool>('requestIgnoreBatteryOptimizations');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Abre diretamente a tela de configurações de otimização de bateria.
  static Future<bool> openBatteryOptimizationSettings() async {
    if (!Platform.isAndroid) return true;
    try {
      final res =
          await _channel.invokeMethod<bool>('openBatteryOptimizationSettings');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Consulta o estado atual da rede Android (`hasInternet`, `isWifi`).
  static Future<({bool hasInternet, bool isWifi})> getNetworkState() async {
    if (!Platform.isAndroid) {
      return (hasInternet: true, isWifi: true);
    }
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getNetworkState',
      );
      if (raw == null) return (hasInternet: true, isWifi: false);
      return (
        hasInternet: (raw['hasInternet'] as bool?) ?? true,
        isWifi: (raw['isWifi'] as bool?) ?? false,
      );
    } catch (_) {
      return (hasInternet: true, isWifi: false);
    }
  }

  /// Abre o menu de compartilhamento nativo do Android com texto simples.
  static Future<bool> shareText(String text) async {
    if (!Platform.isAndroid || text.trim().isEmpty) return false;
    try {
      final res = await _channel.invokeMethod<bool>(
        'shareText',
        <String, dynamic>{'text': text},
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Atualiza o widget 4x1 da tela inicial do Android com a faixa atual.
  static Future<void> updateHomeWidget({
    required String title,
    required String artist,
    String? coverPath,
    required bool isPlaying,
  }) async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<bool>('updateHomeWidget', <String, dynamic>{
        'title': title,
        'artist': artist,
        'coverPath': coverPath ?? '',
        'isPlaying': isPlaying,
      });
    } catch (_) {}
  }

  /// Consome o sinal de que o app foi aberto (cold start) tocando no cartão de mídia.
  static Future<bool> consumePendingMediaNotificationClick() async {
    if (!Platform.isAndroid) return false;
    try {
      final res = await _channel
          .invokeMethod<bool>('consumePendingMediaNotificationClick');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
