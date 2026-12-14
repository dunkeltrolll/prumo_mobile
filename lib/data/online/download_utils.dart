import 'online_source.dart';

/// Utilitários puros para nomes seguros de arquivo e interpretação de links
/// do YouTube / YouTube Music / SoundCloud.
abstract final class DownloadUtils {
  static final _invalidChars = RegExp(r'[\\/:*?"<>|\x00-\x1F]');
  static final _multiSpace = RegExp(r'\s{2,}');

  /// Remove caracteres inválidos em sistemas de arquivos Android/Windows,
  /// colapsa espaços e garante um nome limpo e seguro.
  static String sanitizeFileName(
    String raw, {
    String fallback = 'Desconhecido',
    int maxLen = 80,
  }) {
    var cleaned = raw
        .replaceAll(_invalidChars, ' ')
        .replaceAll(_multiSpace, ' ')
        .trim();
    // Remove pontos no início/fim (evita arquivos ocultos ou nomes inválidos).
    cleaned = cleaned.replaceAll(RegExp(r'^\.+|\.+$'), '').trim();
    if (cleaned.isEmpty) return fallback;
    if (cleaned.length > maxLen) {
      cleaned = cleaned.substring(0, maxLen).trim();
    }
    return cleaned.isEmpty ? fallback : cleaned;
  }

  /// Monta o nome final no formato `"Artista - Título.<ext>"`.
  static String buildDownloadFileName({
    required String artist,
    required String title,
    required String extension,
  }) {
    final safeArtist = sanitizeFileName(artist, maxLen: 45);
    final safeTitle = sanitizeFileName(title, fallback: 'Faixa', maxLen: 65);
    final cleanExt = extension.replaceFirst(RegExp(r'^\.+'), '').toLowerCase();
    return '$safeArtist - $safeTitle.${cleanExt.isEmpty ? 'm4a' : cleanExt}';
  }

  /// Interpreta um link colado pelo usuário para identificar a fonte
  /// (`youtube` ou `soundcloud`) e o identificador/URL normalizado.
  static ({OnlineProvider provider, String target})? parseOnlineLink(
    String rawUrl,
  ) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;

    final host = uri.host.toLowerCase();

    // YouTube / YouTube Music / youtu.be
    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      final seg = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
      if (_isValidYoutubeId(seg)) {
        return (provider: OnlineProvider.youtube, target: seg);
      }
      return null;
    }

    if (host == 'youtube.com' ||
        host.endsWith('.youtube.com')) {
      final v = uri.queryParameters['v'];
      if (v != null && _isValidYoutubeId(v)) {
        return (provider: OnlineProvider.youtube, target: v);
      }
      if (uri.pathSegments.length >= 2 &&
          (uri.pathSegments[0] == 'shorts' || uri.pathSegments[0] == 'embed')) {
        final id = uri.pathSegments[1];
        if (_isValidYoutubeId(id)) {
          return (provider: OnlineProvider.youtube, target: id);
        }
      }
      return null;
    }

    // SoundCloud
    if (host == 'soundcloud.com' || host.endsWith('.soundcloud.com')) {
      if (uri.pathSegments.isNotEmpty) {
        return (provider: OnlineProvider.soundcloud, target: trimmed);
      }
    }

    return null;
  }

  static bool _isValidYoutubeId(String id) =>
      RegExp(r'^[a-zA-Z0-9_\-]{11}$').hasMatch(id);
}
