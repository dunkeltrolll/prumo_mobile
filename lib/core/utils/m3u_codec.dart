import '../../domain/models/track.dart';

/// Utilitário puro para exportar e importar playlists no formato padrão `.m3u` / `.m3u8`.
abstract final class M3uCodec {
  /// Serializa [tracks] para conteúdo M3U estendido (`#EXTM3U` + `#EXTINF`).
  static String encode(List<Track> tracks) {
    final buf = StringBuffer('#EXTM3U\n');
    for (final t in tracks) {
      final secs = (t.durationMs / 1000).round();
      buf.writeln('#EXTINF:$secs,${t.artist} - ${t.title}');
      buf.writeln(t.path);
    }
    return buf.toString();
  }

  /// Extrai os caminhos/nomes de arquivo de um texto `.m3u`/`.m3u8`,
  /// ignorando linhas vazias e comentários `#`.
  static List<String> decodePaths(String rawContent) {
    final out = <String>[];
    for (final raw in rawContent.split(RegExp(r'\r?\n'))) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      out.add(line);
    }
    return out;
  }

  /// Faz correspondência das entradas de um `.m3u` com [libraryTracks] por
  /// caminho exato ou pelo nome do arquivo (caso importado de outro aparelho/PC).
  static List<Track> matchLibraryTracks(
    List<String> m3uEntries,
    List<Track> libraryTracks,
  ) {
    if (m3uEntries.isEmpty || libraryTracks.isEmpty) return const [];
    final byPath = <String, Track>{};
    final byBasename = <String, Track>{};
    for (final t in libraryTracks) {
      byPath[t.path.toLowerCase()] = t;
      final base = _basename(t.path).toLowerCase();
      if (base.isNotEmpty) {
        byBasename.putIfAbsent(base, () => t);
      }
    }

    final matched = <Track>[];
    for (final entry in m3uEntries) {
      final normalized = entry.replaceAll('\\', '/');
      final exact = byPath[entry.toLowerCase()] ?? byPath[normalized.toLowerCase()];
      if (exact != null) {
        matched.add(exact);
        continue;
      }
      final base = _basename(normalized).toLowerCase();
      final byName = byBasename[base];
      if (byName != null) {
        matched.add(byName);
      }
    }
    return matched;
  }

  static String _basename(String path) {
    final clean = path.replaceAll('\\', '/');
    final idx = clean.lastIndexOf('/');
    return idx >= 0 ? clean.substring(idx + 1) : clean;
  }
}
