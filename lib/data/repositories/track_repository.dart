import 'package:drift/drift.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/format.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';
import '../online/online_title_cleaner.dart';

/// Expressão SQL para o artista de agrupamento:
/// `album_artist` (se não vazio) -> `artist` (se não vazio) -> "Artista desconhecido".
const _artistGroupExpr =
    "COALESCE(NULLIF(TRIM(album_artist), ''), NULLIF(TRIM(artist), ''), '${AppStrings.unknownArtist}')";

/// Acesso reativo às faixas e consultas agrupadas no SQLite (drift).
class TrackRepository {
  TrackRepository(this._db);

  final AppDatabase _db;

  /// Stream ordenado de todas as faixas (usado sob demanda ou em testes).
  Stream<List<domain.Track>> watchAll({bool localOnly = false}) {
    final query = _db.select(_db.tracks)
      ..orderBy([
        (t) => OrderingTerm.asc(t.artist),
        (t) => OrderingTerm.asc(t.album),
        (t) => OrderingTerm.asc(t.discNumber),
        (t) => OrderingTerm.asc(t.trackNumber),
        (t) => OrderingTerm.asc(t.title),
      ]);
    if (localOnly) {
      query.where((t) => t.source.equals('local'));
    }
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  /// Busca todas as faixas uma vez (ex.: botão "Tocar tudo").
  Future<List<domain.Track>> getAll({bool localOnly = false}) async {
    final query = _db.select(_db.tracks)
      ..orderBy([
        (t) => OrderingTerm.asc(t.artist),
        (t) => OrderingTerm.asc(t.album),
        (t) => OrderingTerm.asc(t.discNumber),
        (t) => OrderingTerm.asc(t.trackNumber),
        (t) => OrderingTerm.asc(t.title),
      ]);
    if (localOnly) {
      query.where((t) => t.source.equals('local'));
    }
    final rows = await query.get();
    return rows.map(_toDomain).toList();
  }

  /// Totais de artistas e faixas via SQL agrupado.
  Stream<LibraryStats> watchLibraryStats({bool localOnly = false}) {
    final where = localOnly ? "WHERE source = 'local'" : '';
    return _db
        .customSelect(
          'SELECT COUNT(*) AS track_count, '
          'COUNT(DISTINCT $_artistGroupExpr) AS artist_count '
          'FROM tracks $where',
          readsFrom: {_db.tracks},
        )
        .watchSingle()
        .map(
          (row) => LibraryStats(
            artistCount: row.read<int>('artist_count'),
            trackCount: row.read<int>('track_count'),
          ),
        );
  }

  /// Lista de artistas agrupados por `album_artist` (com fallback) e contagem.
  /// Ordenação alfabética sem diferenciar maiúsculas nem acentos.
  Stream<List<ArtistSummary>> watchArtists({bool localOnly = false}) {
    final where = localOnly ? "WHERE source = 'local'" : '';
    return _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, COUNT(*) AS cnt '
          'FROM tracks $where '
          'GROUP BY artist_group',
          readsFrom: {_db.tracks},
        )
        .watch()
        .map((rows) {
          final list = rows
              .map(
                (r) => ArtistSummary(
                  name: r.read<String>('artist_group'),
                  trackCount: r.read<int>('cnt'),
                ),
              )
              .toList();
          list.sort(
            (a, b) => normalizeForSearch(a.name)
                .compareTo(normalizeForSearch(b.name)),
          );
          return list;
        });
  }

  /// Álbuns de um artista específico (carregados sob demanda ao expandir).
  /// Ordenados por ano (quando houver) e depois por nome.
  Stream<List<AlbumSummary>> watchAlbumsByArtist(
    String artistGroup, {
    bool localOnly = false,
  }) {
    final localClause = localOnly ? "AND source = 'local'" : '';
    return _db
        .customSelect(
          'SELECT album, COUNT(*) AS cnt, MIN(year) AS yr, '
          'MAX(cover_path) AS cover, MAX(dominant_color) AS dom_color, '
          'MAX(codec) AS codec '
          'FROM tracks '
          'WHERE $_artistGroupExpr = ? $localClause '
          'GROUP BY album',
          variables: [Variable.withString(artistGroup)],
          readsFrom: {_db.tracks},
        )
        .watch()
        .map((rows) {
          final list = rows
              .map(
                (r) => AlbumSummary(
                  artistGroup: artistGroup,
                  album: r.read<String>('album'),
                  trackCount: r.read<int>('cnt'),
                  year: r.readNullable<int>('yr'),
                  coverPath: r.readNullable<String>('cover'),
                  dominantColor: r.readNullable<int>('dom_color'),
                  codec: r.read<String>('codec'),
                ),
              )
              .toList();
          list.sort((a, b) {
            if (a.year != null && b.year != null && a.year != b.year) {
              return a.year!.compareTo(b.year!);
            }
            if (a.year != null && b.year == null) return -1;
            if (a.year == null && b.year != null) return 1;
            return normalizeForSearch(a.album)
                .compareTo(normalizeForSearch(b.album));
          });
          return list;
        });
  }

  /// Faixas de um álbum, ordenadas por disco e número da faixa.
  Stream<List<domain.Track>> watchAlbumTracks(
    String artistGroup,
    String album, {
    bool localOnly = false,
  }) {
    final localClause = localOnly ? "AND source = 'local'" : '';
    return _db
        .customSelect(
          'SELECT * FROM tracks '
          'WHERE $_artistGroupExpr = ? AND album = ? $localClause '
          'ORDER BY COALESCE(disc_number, 1) ASC, '
          'COALESCE(track_number, 999999) ASC, title COLLATE NOCASE ASC',
          variables: [
            Variable.withString(artistGroup),
            Variable.withString(album),
          ],
          readsFrom: {_db.tracks},
        )
        .watch()
        .map((rows) => rows.map(_rowToDomain).toList());
  }

  /// Faixas marcadas como favoritas.
  Stream<List<domain.Track>> watchFavorites({bool localOnly = false}) {
    final query = _db.select(_db.tracks)
      ..where((t) {
        final fav = t.isFavorite.equals(true);
        return localOnly ? fav & t.source.equals('local') : fav;
      })
      ..orderBy([
        (t) => OrderingTerm.asc(t.artist),
        (t) => OrderingTerm.asc(t.album),
        (t) => OrderingTerm.asc(t.title),
      ]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  /// Busca sem diferenciar maiúsculas nem acentos, agrupada em Artistas,
  /// Álbuns e Faixas.
  Future<LibrarySearchResults> searchLibrary(
    String rawQuery, {
    bool localOnly = false,
  }) async {
    final q = normalizeForSearch(rawQuery.trim());
    if (q.isEmpty) return const LibrarySearchResults();

    final tracks = await getAll(localOnly: localOnly);
    final artistCounts = <String, int>{};
    final albumMap = <String, _AlbumAcc>{};
    final matchedTracks = <domain.Track>[];

    for (final t in tracks) {
      final group = _artistGroupOf(t);
      if (normalizeForSearch(group).contains(q)) {
        artistCounts[group] = (artistCounts[group] ?? 0) + 1;
      }

      final albumNorm = normalizeForSearch(t.album);
      if (albumNorm.contains(q) || normalizeForSearch(group).contains(q)) {
        final key = '$group\u0000${t.album}';
        final acc = albumMap.putIfAbsent(
          key,
          () => _AlbumAcc(
            artistGroup: group,
            album: t.album,
            year: t.year,
            coverPath: t.coverPath,
            dominantColor: t.dominantColor,
            codec: t.codec,
          ),
        );
        acc.count++;
        acc.coverPath ??= t.coverPath;
        acc.dominantColor ??= t.dominantColor;
      }

      if (normalizeForSearch(t.title).contains(q) ||
          normalizeForSearch(t.artist).contains(q) ||
          albumNorm.contains(q)) {
        matchedTracks.add(t);
      }
    }

    final artists = artistCounts.entries
        .map((e) => ArtistSummary(name: e.key, trackCount: e.value))
        .toList()
      ..sort(
        (a, b) =>
            normalizeForSearch(a.name).compareTo(normalizeForSearch(b.name)),
      );

    final albums = albumMap.values
        .map(
          (a) => AlbumSummary(
            artistGroup: a.artistGroup,
            album: a.album,
            trackCount: a.count,
            year: a.year,
            coverPath: a.coverPath,
            dominantColor: a.dominantColor,
            codec: a.codec,
          ),
        )
        .toList()
      ..sort(
        (a, b) =>
            normalizeForSearch(a.album).compareTo(normalizeForSearch(b.album)),
      );

    return LibrarySearchResults(
      artists: artists,
      albums: albums,
      tracks: matchedTracks,
    );
  }

  /// Stream de uma faixa específica (usado na tela Tocando para refletir
  /// contagem de plays e favorito em tempo real).
  Stream<domain.Track?> watchById(int id) {
    final query = _db.select(_db.tracks)..where((t) => t.id.equals(id));
    return query
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toDomain(row));
  }

  Future<List<domain.Track>> getByIds(List<int> ids) async {
    if (ids.isEmpty) return const [];
    final rows =
        await (_db.select(_db.tracks)..where((t) => t.id.isIn(ids))).get();
    final byId = {for (final r in rows) r.id: _toDomain(r)};
    return [for (final id in ids) ?byId[id]];
  }

  Future<domain.Track?> getById(int id) async {
    final row = await (_db.select(_db.tracks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  /// Insere ou atualiza faixas pelo caminho, preservando `playCount`,
  /// `isFavorite`, `addedAt` e quaisquer metadados editados manualmente.
  Future<void> upsertBatch(List<TracksCompanion> items) async {
    if (items.isEmpty) return;
    await _db.transaction(() async {
      for (final item in items) {
        final path = item.path.value;
        final existing = await (_db.select(_db.tracks)
              ..where((t) => t.path.equals(path)))
            .getSingleOrNull();
        if (existing == null) {
          await _db.into(_db.tracks).insert(item);
        } else if (!existing.metadataEdited) {
          await (_db.update(_db.tracks)..where((t) => t.id.equals(existing.id)))
              .write(
            item.copyWith(
              playCount: const Value.absent(),
              lastfmPlayCount: const Value.absent(),
              isFavorite: const Value.absent(),
              addedAt: const Value.absent(),
              metadataEdited: const Value.absent(),
            ),
          );
        }
      }
    });
  }

  /// Registra uma pasta escaneada (ignora se já existir).
  Future<void> addMusicFolder(String path) async {
    await _db.into(_db.musicFolders).insert(
          MusicFoldersCompanion.insert(path: path),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Lista reativa das pastas adicionadas pelo usuário.
  Stream<List<MusicFolderEntry>> watchMusicFolders() {
    final query = _db.select(_db.musicFolders)
      ..orderBy([(f) => OrderingTerm.asc(f.path)]);
    return query.watch().map(
          (rows) => rows
              .map((r) => MusicFolderEntry(id: r.id, path: r.path))
              .toList(),
        );
  }

  Future<List<MusicFolderEntry>> getMusicFolders() async {
    final rows = await (_db.select(_db.musicFolders)
          ..orderBy([(f) => OrderingTerm.asc(f.path)]))
        .get();
    return rows.map((r) => MusicFolderEntry(id: r.id, path: r.path)).toList();
  }

  /// Remove uma pasta e apenas os registros das faixas dela no banco.
  /// Nunca apaga arquivos reais do aparelho.
  Future<void> removeMusicFolder(int folderId, String folderPath) async {
    final normalized = folderPath.endsWith('/') || folderPath.endsWith('\\')
        ? folderPath
        : '$folderPath/';
    await _db.transaction(() async {
      await (_db.delete(_db.musicFolders)
            ..where((f) => f.id.equals(folderId)))
          .go();
      await _db.customUpdate(
        'DELETE FROM tracks WHERE path = ? OR path LIKE ?',
        variables: [
          Variable.withString(folderPath),
          Variable.withString('$normalized%'),
        ],
        updates: {_db.tracks},
      );
    });
  }

  /// Salva edições manuais de Propriedades no banco, marcando
  /// `metadataEdited = true` para que reescaneamentos nunca apaguem a edição.
  Future<domain.Track?> updateTrackMetadata({
    required int id,
    required String title,
    required String artist,
    required String album,
    String? albumArtist,
    int? year,
    int? trackNumber,
    int? discNumber,
    bool updateCover = false,
    String? coverPath,
    int? dominantColor,
  }) async {
    final companion = TracksCompanion(
      title: Value(title),
      artist: Value(artist),
      album: Value(album),
      albumArtist: Value(albumArtist),
      year: Value(year),
      trackNumber: Value(trackNumber),
      discNumber: Value(discNumber),
      coverPath: updateCover ? Value(coverPath) : const Value.absent(),
      dominantColor: updateCover ? Value(dominantColor) : const Value.absent(),
      metadataEdited: const Value(true),
    );
    await (_db.update(_db.tracks)..where((t) => t.id.equals(id)))
        .write(companion);
    return getById(id);
  }

  /// Incrementa o contador total e grava um evento em `play_events`
  /// (usado pela playlist automática "Mais tocadas no mês").
  Future<void> incrementPlayCount(int trackId) async {
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE tracks SET play_count = play_count + 1 WHERE id = ?',
        variables: [Variable.withInt(trackId)],
        updates: {_db.tracks},
      );
      await _db.into(_db.playEvents).insert(
            PlayEventsCompanion.insert(trackId: trackId),
          );
    });
  }

  Future<void> setFavorite(int trackId, bool favorite) async {
    await (_db.update(_db.tracks)..where((t) => t.id.equals(trackId))).write(
      TracksCompanion(isFavorite: Value(favorite)),
    );
  }

  Future<void> updateDurationIfMissing(int trackId, int durationMs) async {
    if (durationMs <= 0) return;
    await (_db.update(_db.tracks)
          ..where((t) => t.id.equals(trackId) & t.durationMs.equals(0)))
        .write(TracksCompanion(durationMs: Value(durationMs)));
  }

  /// Soma de plays de um artista ("suas vezes" na Biografia).
  /// Usa `lastfm_play_count` quando [useImported] for true, senão `play_count`.
  Future<int> getArtistTotalPlays(
    String artistName, {
    bool useImported = false,
  }) async {
    final col = useImported ? 'lastfm_play_count' : 'play_count';
    final lower = artistName.trim().toLowerCase();
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM($col), 0) AS total FROM tracks '
          'WHERE LOWER(TRIM(artist)) = ? OR LOWER(TRIM(COALESCE(album_artist, \'\'))) = ?',
          variables: [Variable.withString(lower), Variable.withString(lower)],
        )
        .getSingle();
    return row.read<int>('total');
  }

  /// Soma de plays de um álbum específico ("suas vezes" no cartão de Álbum).
  Future<int> getAlbumTotalPlays(
    String artistName,
    String albumName, {
    bool useImported = false,
  }) async {
    final col = useImported ? 'lastfm_play_count' : 'play_count';
    final lowerArtist = artistName.trim().toLowerCase();
    final lowerAlbum = albumName.trim().toLowerCase();
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM($col), 0) AS total FROM tracks '
          'WHERE (LOWER(TRIM(artist)) = ? OR LOWER(TRIM(COALESCE(album_artist, \'\'))) = ?) '
          'AND LOWER(TRIM(album)) = ?',
          variables: [
            Variable.withString(lowerArtist),
            Variable.withString(lowerArtist),
            Variable.withString(lowerAlbum),
          ],
        )
        .getSingle();
    return row.read<int>('total');
  }

  /// Sobrescreve `lastfm_play_count` em lote sem alterar `play_count` local.
  /// Repetível com segurança (nunca soma duas vezes).
  Future<int> setImportedLastfmCounts(Map<int, int> countsByTrackId) async {
    if (countsByTrackId.isEmpty) return 0;
    await _db.transaction(() async {
      for (final entry in countsByTrackId.entries) {
        await (_db.update(_db.tracks)..where((t) => t.id.equals(entry.key)))
            .write(TracksCompanion(lastfmPlayCount: Value(entry.value)));
      }
    });
    return countsByTrackId.length;
  }

  /// Duração total (ms) das faixas escutadas nas últimas 24 horas (a partir
  /// de `play_events`), usado para o limite de 16h em 24h.
  Future<int> getListeningDurationMsLast24h({DateTime? now}) async {
    final ref = now ?? DateTime.now();
    final cutoffSec =
        ref.subtract(const Duration(hours: 24)).millisecondsSinceEpoch ~/ 1000;
    final row = await _db
        .customSelect(
          'SELECT COALESCE(SUM(t.duration_ms), 0) AS total_ms '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          'WHERE pe.played_at >= ?',
          variables: [Variable.withInt(cutoffSec)],
        )
        .getSingle();
    return row.read<int>('total_ms');
  }

  /// Retorna uma capa e cor dominante local de um álbum desse artista (para o
  /// fundo desfocado quando a Biografia é aberta pela lista de artistas).
  Future<({String? coverPath, int? dominantColor})> getArtistCoverAndColor(
    String artistName,
  ) async {
    final lower = artistName.trim().toLowerCase();
    final row = await _db
        .customSelect(
          'SELECT cover_path, dominant_color FROM tracks '
          'WHERE (LOWER(TRIM(artist)) = ? OR LOWER(TRIM(COALESCE(album_artist, \'\'))) = ?) '
          'AND cover_path IS NOT NULL LIMIT 1',
          variables: [Variable.withString(lower), Variable.withString(lower)],
        )
        .getSingleOrNull();
    if (row == null) return (coverPath: null, dominantColor: null);
    return (
      coverPath: row.readNullable<String>('cover_path'),
      dominantColor: row.readNullable<int>('dominant_color'),
    );
  }

  /// Verifica se um artista (ex.: de "PARECIDOS") existe na biblioteca local,
  /// retornando o nome exato cadastrado ou `null`.
  Future<String?> findLibraryArtistName(String candidateName) async {
    final lower = candidateName.trim().toLowerCase();
    if (lower.isEmpty) return null;
    final row = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group FROM tracks '
          'WHERE LOWER($_artistGroupExpr) = ? OR LOWER(TRIM(artist)) = ? LIMIT 1',
          variables: [Variable.withString(lower), Variable.withString(lower)],
        )
        .getSingleOrNull();
    return row?.read<String>('artist_group');
  }

  /// Salva (ou atualiza) uma faixa online no banco SQLite quando o usuário
  /// favorita ou adiciona a uma playlist, retornando a faixa com `id > 0`.
  Future<domain.Track> upsertOnlineTrack(
    domain.Track track, {
    bool? isFavorite,
  }) async {
    final syntheticPath = 'online://${track.source}/${track.onlineId ?? track.id}';
    final existing = await (_db.select(_db.tracks)
          ..where((t) => t.path.equals(syntheticPath)))
        .getSingleOrNull();

    if (existing != null) {
      if (isFavorite != null && existing.isFavorite != isFavorite) {
        await (_db.update(_db.tracks)..where((t) => t.id.equals(existing.id)))
            .write(TracksCompanion(isFavorite: Value(isFavorite)));
      }
      final updated = await getById(existing.id);
      return updated ?? _toDomain(existing);
    }

    final insertedId = await _db.into(_db.tracks).insert(
          TracksCompanion(
            path: Value(syntheticPath),
            title: Value(track.title),
            artist: Value(track.artist),
            album: Value(track.album),
            durationMs: Value(track.durationMs),
            codec: Value(track.codec),
            coverPath: Value(track.coverPath),
            isFavorite: Value(isFavorite ?? track.isFavorite),
            source: Value(track.source),
            onlineId: Value(track.onlineId),
            pageUrl: Value(track.pageUrl),
            thumbnailUrl: Value(track.thumbnailUrl),
          ),
        );
    final saved = await getById(insertedId);
    return saved ?? track.copyWith(id: insertedId, path: syntheticPath);
  }

  /// Promove uma faixa online baixada para faixa LOCAL (`source = 'local'`)
  /// apontando para [localPath], preservando `id`, favoritos, playlists e
  /// contagens de execução sem nunca duplicar linhas na Biblioteca.
  Future<domain.Track> promoteDownloadedTrack({
    required String localPath,
    required String source,
    required String onlineId,
    required String title,
    required String artist,
    required String album,
    required int durationMs,
    required String codec,
    int? bitrate,
    int? sampleRate,
    String? coverPath,
    int? dominantColor,
    bool metadataEdited = false,
  }) async {
    final syntheticPath = 'online://$source/$onlineId';

    // 1. Verifica se o arquivo local já está cadastrado pelo caminho exato.
    final byLocalPath = await (_db.select(_db.tracks)
          ..where((t) => t.path.equals(localPath)))
        .getSingleOrNull();

    // 2. Verifica se existe a faixa online correspondente (favorita ou em playlist).
    final byOnline = await (_db.select(_db.tracks)
          ..where((t) =>
              t.path.equals(syntheticPath) |
              (t.source.equals(source) & t.onlineId.equals(onlineId))))
        .getSingleOrNull();

    if (byOnline != null && byLocalPath == null) {
      await (_db.update(_db.tracks)..where((t) => t.id.equals(byOnline.id)))
          .write(
        TracksCompanion(
          path: Value(localPath),
          source: const Value('local'),
          title: Value(byOnline.metadataEdited ? byOnline.title : title),
          artist: Value(byOnline.metadataEdited ? byOnline.artist : artist),
          album: Value(byOnline.metadataEdited ? byOnline.album : album),
          durationMs: Value(durationMs > 0 ? durationMs : byOnline.durationMs),
          codec: Value(codec),
          bitrate: Value(bitrate ?? byOnline.bitrate),
          sampleRate: Value(sampleRate ?? byOnline.sampleRate),
          coverPath: Value(coverPath ?? byOnline.coverPath),
          dominantColor: Value(dominantColor ?? byOnline.dominantColor),
          metadataEdited: Value(byOnline.metadataEdited || metadataEdited),
        ),
      );
      return (await getById(byOnline.id))!;
    }

    if (byLocalPath != null) {
      await (_db.update(_db.tracks)..where((t) => t.id.equals(byLocalPath.id)))
          .write(
        TracksCompanion(
          durationMs:
              Value(durationMs > 0 ? durationMs : byLocalPath.durationMs),
          codec: Value(codec),
          bitrate: Value(bitrate ?? byLocalPath.bitrate),
          sampleRate: Value(sampleRate ?? byLocalPath.sampleRate),
          coverPath: Value(coverPath ?? byLocalPath.coverPath),
          dominantColor: Value(dominantColor ?? byLocalPath.dominantColor),
          metadataEdited: Value(byLocalPath.metadataEdited || metadataEdited),
        ),
      );
      return (await getById(byLocalPath.id))!;
    }

    final insertedId = await _db.into(_db.tracks).insert(
          TracksCompanion(
            path: Value(localPath),
            title: Value(title),
            artist: Value(artist),
            album: Value(album),
            durationMs: Value(durationMs),
            codec: Value(codec),
            bitrate: Value(bitrate),
            sampleRate: Value(sampleRate),
            coverPath: Value(coverPath),
            dominantColor: Value(dominantColor),
            source: const Value('local'),
            onlineId: Value(onlineId),
            metadataEdited: Value(metadataEdited),
          ),
        );
    return (await getById(insertedId))!;
  }

  /// Stream das chaves (`youtube:<id>`, `soundcloud:<id>`) de faixas online
  /// favoritadas na Biblioteca (para manter o coração atualizado no Explorar).
  Stream<Set<String>> watchFavoriteOnlineKeys() {
    final query = _db.select(_db.tracks)
      ..where((t) =>
          t.isFavorite.equals(true) &
          t.source.isNotValue('local') &
          t.onlineId.isNotNull());
    return query.watch().map((rows) {
      return {
        for (final r in rows)
          if (r.onlineId != null && r.onlineId!.isNotEmpty)
            '${r.source}:${r.onlineId}',
      };
    });
  }

  /// Seleciona até [limit] artistas para as recomendações do Explorar:
  /// 1) mais ouvidos nos últimos 30 dias (`play_events`),
  /// 2) mais ouvidos de todo o período,
  /// 3) artistas com mais faixas locais na Biblioteca.
  Future<List<String>> getTopArtistsForRecommendations({int limit = 3}) async {
    final cutoff30d =
        DateTime.now().subtract(const Duration(days: 30)).millisecondsSinceEpoch ~/
            1000;

    final recentRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, COUNT(pe.id) AS cnt '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          'WHERE pe.played_at >= ? '
          'GROUP BY artist_group '
          'ORDER BY cnt DESC LIMIT ?',
          variables: [Variable.withInt(cutoff30d), Variable.withInt(limit * 2)],
        )
        .get();

    final allTimeRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, COUNT(pe.id) AS cnt '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          'GROUP BY artist_group '
          'ORDER BY cnt DESC LIMIT ?',
          variables: [Variable.withInt(limit * 2)],
        )
        .get();

    final mostTracksRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, COUNT(id) AS cnt '
          'FROM tracks WHERE source = \'local\' '
          'GROUP BY artist_group '
          'ORDER BY cnt DESC LIMIT ?',
          variables: [Variable.withInt(limit * 2)],
        )
        .get();

    return OnlineTitleCleaner.pickRecommendationArtists(
      recent30Days: [for (final r in recentRows) r.read<String>('artist_group')],
      allTime: [for (final r in allTimeRows) r.read<String>('artist_group')],
      mostTracks: [for (final r in mostTracksRows) r.read<String>('artist_group')],
      maxCount: limit,
    );
  }

  static String _artistGroupOf(domain.Track t) {
    final aa = t.albumArtist?.trim() ?? '';
    if (aa.isNotEmpty) return aa;
    final a = t.artist.trim();
    if (a.isNotEmpty) return a;
    return AppStrings.unknownArtist;
  }

  static domain.Track _toDomain(Track row) => domain.Track(
        id: row.id,
        path: row.path,
        title: row.title,
        artist: row.artist,
        albumArtist: row.albumArtist,
        album: row.album,
        year: row.year,
        trackNumber: row.trackNumber,
        discNumber: row.discNumber,
        durationMs: row.durationMs,
        codec: row.codec,
        bitrate: row.bitrate,
        sampleRate: row.sampleRate,
        rgTrackGainDb: row.rgTrackGainDb,
        rgTrackPeak: row.rgTrackPeak,
        rgAlbumGainDb: row.rgAlbumGainDb,
        rgAlbumPeak: row.rgAlbumPeak,
        bpm: row.bpm,
        musicalKey: row.musicalKey,
        coverPath: row.coverPath,
        dominantColor: row.dominantColor,
        playCount: row.playCount,
        lastfmPlayCount: row.lastfmPlayCount,
        isFavorite: row.isFavorite,
        source: row.source,
        onlineId: row.onlineId,
        pageUrl: row.pageUrl,
        thumbnailUrl: row.thumbnailUrl,
        metadataEdited: row.metadataEdited,
        addedAt: row.addedAt,
      );

  static domain.Track _rowToDomain(QueryRow row) => domain.Track(
        id: row.read<int>('id'),
        path: row.read<String>('path'),
        title: row.read<String>('title'),
        artist: row.read<String>('artist'),
        albumArtist: row.readNullable<String>('album_artist'),
        album: row.read<String>('album'),
        year: row.readNullable<int>('year'),
        trackNumber: row.readNullable<int>('track_number'),
        discNumber: row.readNullable<int>('disc_number'),
        durationMs: row.read<int>('duration_ms'),
        codec: row.read<String>('codec'),
        bitrate: row.readNullable<int>('bitrate'),
        sampleRate: row.readNullable<int>('sample_rate'),
        rgTrackGainDb: row.readNullable<double>('rg_track_gain_db'),
        rgTrackPeak: row.readNullable<double>('rg_track_peak'),
        rgAlbumGainDb: row.readNullable<double>('rg_album_gain_db'),
        rgAlbumPeak: row.readNullable<double>('rg_album_peak'),
        bpm: row.readNullable<double>('bpm'),
        musicalKey: row.readNullable<String>('musical_key'),
        coverPath: row.readNullable<String>('cover_path'),
        dominantColor: row.readNullable<int>('dominant_color'),
        playCount: row.read<int>('play_count'),
        lastfmPlayCount: row.read<int>('lastfm_play_count'),
        isFavorite: row.read<bool>('is_favorite'),
        source: row.read<String>('source'),
        onlineId: row.readNullable<String>('online_id'),
        pageUrl: row.readNullable<String>('page_url'),
        thumbnailUrl: row.readNullable<String>('thumbnail_url'),
        metadataEdited: row.read<bool>('metadata_edited'),
        addedAt: row.readNullable<DateTime>('added_at'),
      );
}

class _AlbumAcc {
  _AlbumAcc({
    required this.artistGroup,
    required this.album,
    required this.year,
    required this.coverPath,
    required this.dominantColor,
    required this.codec,
  });

  final String artistGroup;
  final String album;
  final int? year;
  String? coverPath;
  int? dominantColor;
  final String codec;
  int count = 0;
}
