import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'format.dart';

/// Funções puras de protocolo e regras do Last.fm (assinatura MD5, elegibilidade,
/// limite de 16h/24h, backoff exponencial e chave de casamento para importação).
abstract final class LastfmUtils {
  /// Duração mínima para scrobble / "tocando agora" (30 segundos).
  static const int minScrobbleDurationMs = 30000;

  /// Limite máximo de escuta em 24h (16 horas) quando a proteção está ligada.
  static const int maxListeningMsIn24h = 16 * 60 * 60 * 1000;

  /// Calcula a assinatura `api_sig` oficial do Last.fm:
  /// concatena pares `chave + valor` ordenados alfabeticamente (excluindo
  /// `format` e `callback`), anexa [apiSecret] e aplica MD5 em UTF-8.
  static String buildApiSig(Map<String, String> params, String apiSecret) {
    final keys = params.keys
        .where((k) => k != 'format' && k != 'callback')
        .toList()
      ..sort();
    final sb = StringBuffer();
    for (final k in keys) {
      sb.write(k);
      sb.write(params[k]);
    }
    sb.write(apiSecret);
    return md5.convert(utf8.encode(sb.toString())).toString();
  }

  /// Retorna `true` se a faixa tiver 30 segundos ou mais de duração.
  static bool isEligibleForScrobble(int durationMs) =>
      durationMs >= minScrobbleDurationMs;

  /// Retorna `true` se o tempo total escutado nas últimas 24h atingiu 16 horas.
  static bool hasExceeded16hLimit(int listeningMsLast24h) =>
      listeningMsLast24h >= maxListeningMsIn24h;

  /// Chave normalizada (sem maiúsculas nem acentos) para associar faixas do
  /// Last.fm (`user.getTopTracks`) às faixas da biblioteca local.
  static String trackMatchKey(String artist, String title) =>
      '${normalizeForSearch(artist.trim())}::${normalizeForSearch(title.trim())}';

  /// Espera crescente após falha no reenvio da fila offline:
  /// 1ª falha: 30 s, 2ª: 2 min, 3ª: 10 min, 4ª+: 30 min.
  static Duration retryBackoff(int consecutiveFailures) {
    if (consecutiveFailures <= 1) return const Duration(seconds: 30);
    if (consecutiveFailures == 2) return const Duration(minutes: 2);
    if (consecutiveFailures == 3) return const Duration(minutes: 10);
    return const Duration(minutes: 30);
  }
}
