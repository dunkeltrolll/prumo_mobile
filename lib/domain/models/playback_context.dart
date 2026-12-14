import '../../core/l10n/app_strings.dart';
import 'lyrics.dart';
import 'track.dart';

/// Origem da fila em reprodução (exibida no cabeçalho do player em tela cheia).
enum PlaybackContextType {
  album,
  playlist,
  artist,
  favorites,
  library,
  search,
  explore,
}

/// Contexto de reprodução guardado junto da fila (sem alterar o banco de dados).
class PlaybackContext {
  const PlaybackContext({
    required this.type,
    this.name,
  });

  const PlaybackContext.library()
      : type = PlaybackContextType.library,
        name = null;

  const PlaybackContext.favorites()
      : type = PlaybackContextType.favorites,
        name = null;

  const PlaybackContext.explore([this.name])
      : type = PlaybackContextType.explore;

  const PlaybackContext.album(String albumName)
      : type = PlaybackContextType.album,
        name = albumName;

  const PlaybackContext.playlist(String playlistName)
      : type = PlaybackContextType.playlist,
        name = playlistName;

  const PlaybackContext.artist(String artistName)
      : type = PlaybackContextType.artist,
        name = artistName;

  const PlaybackContext.search([this.name])
      : type = PlaybackContextType.search;

  final PlaybackContextType type;
  final String? name;

  /// Primeira linha do cabeçalho ("Tocando do álbum", "Tocando da playlist", etc.).
  String get headerLabel => switch (type) {
        PlaybackContextType.album => AppStrings.playingFromAlbum,
        PlaybackContextType.playlist => AppStrings.playingFromPlaylist,
        PlaybackContextType.artist => AppStrings.playingFromArtist,
        PlaybackContextType.favorites => AppStrings.playingFromFavorites,
        PlaybackContextType.library => AppStrings.playingFromLibrary,
        PlaybackContextType.search => AppStrings.playingFromSearch,
        PlaybackContextType.explore => AppStrings.playingFromExplore,
      };

  /// Segunda linha em negrito (ou `null` quando não há nome específico,
  /// evitando exibir uma segunda linha vazia).
  String? get subtitle {
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  Map<String, String?> toMap() => {
        'type': type.name,
        'name': subtitle,
      };

  /// Restaura com segurança; filas antigas sem contexto voltam para "da Biblioteca".
  static PlaybackContext fromStored(String? typeName, String? name) {
    if (typeName == null || typeName.isEmpty) {
      return const PlaybackContext.library();
    }
    final matched = PlaybackContextType.values.firstWhere(
      (t) => t.name == typeName,
      orElse: () => PlaybackContextType.library,
    );
    final trimmed = name?.trim();
    return PlaybackContext(
      type: matched,
      name: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PlaybackContext && other.type == type && other.name == name;

  @override
  int get hashCode => Object.hash(type, name);
}

/// Regras puras do player em tela cheia (testáveis sem Flutter/áudio).
abstract final class FullPlayerRules {
  /// Decide se o botão de play deve exibir o spinner de carregamento.
  ///
  /// - Faixas LOCAIS nunca mostram spinner.
  /// - Faixas ONLINE mostram spinner enquanto resolvem o link ou fazem buffer
  ///   antes de começar a tocar.
  static bool shouldShowPlaySpinner({
    required bool isOnlineTrack,
    required bool isResolvingOnline,
    required bool isBuffering,
    required bool isPlaying,
  }) {
    if (!isOnlineTrack) return false;
    return isResolvingOnline || (isBuffering && !isPlaying);
  }

  /// Monta o texto seguro para compartilhamento no Android:
  /// apenas "Título - Artista" (e a URL da página se for faixa online com http/https).
  /// Nunca inclui caminhos de arquivo nem dados do aparelho.
  static String buildShareText(Track track) {
    final base = '${track.title} - ${track.artist}';
    if (!track.isOnline) return base;
    final page = track.pageUrl?.trim();
    if (page != null &&
        (page.startsWith('https://') || page.startsWith('http://'))) {
      return '$base\n$page';
    }
    return base;
  }

  /// Seleciona ~4 linhas de prévia da letra ao redor da linha ativa
  /// (ou as primeiras 4 linhas se não for sincronizada).
  static ({List<String> lines, int activeLocalIndex}) buildLyricPreview({
    required List<LrcLine> syncedLines,
    required String? plainText,
    required int activeSyncedIndex,
    int maxLines = 4,
  }) {
    if (syncedLines.isNotEmpty) {
      final nonEmpty = <({int origIdx, String text})>[];
      for (var i = 0; i < syncedLines.length; i++) {
        final t = syncedLines[i].text.trim();
        if (t.isNotEmpty) nonEmpty.add((origIdx: i, text: t));
      }
      if (nonEmpty.isEmpty) {
        return (lines: const [], activeLocalIndex: -1);
      }

      var activePos = 0;
      if (activeSyncedIndex >= 0) {
        for (var i = 0; i < nonEmpty.length; i++) {
          if (nonEmpty[i].origIdx <= activeSyncedIndex) {
            activePos = i;
          } else {
            break;
          }
        }
      }

      final start = (activePos - 1).clamp(
        0,
        (nonEmpty.length - maxLines).clamp(0, nonEmpty.length),
      );
      final end = (start + maxLines).clamp(0, nonEmpty.length);
      final slice = nonEmpty.sublist(start, end).map((e) => e.text).toList();
      final localActive = activeSyncedIndex >= 0 ? (activePos - start) : -1;
      return (
        lines: slice,
        activeLocalIndex:
            (localActive >= 0 && localActive < slice.length) ? localActive : -1,
      );
    }

    final plain = plainText?.trim();
    if (plain == null || plain.isEmpty) {
      return (lines: const [], activeLocalIndex: -1);
    }
    final rawLines = plain
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(maxLines)
        .toList();
    return (lines: rawLines, activeLocalIndex: -1);
  }
}
