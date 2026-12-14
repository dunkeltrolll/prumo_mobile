import 'package:drift/drift.dart';

import '../../domain/models/library_models.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';

/// Acesso reativo às playlists do usuário e às playlists automáticas.
class PlaylistRepository {
  PlaylistRepository(this._db);

  final AppDatabase _db;

  /// Playlists criadas pelo usuário com contagem de faixas, descrição e capa
  /// (foto personalizada ou, como fallback, capa da primeira faixa da playlist).
  Stream<List<PlaylistSummary>> watchUserPlaylists() {
    return _db
        .customSelect(
          'SELECT p.id, p.name, p.description, '
          'COALESCE(p.cover_path, ('
          '  SELECT t.cover_path FROM playlist_tracks pt2 '
          '  INNER JOIN tracks t ON t.id = pt2.track_id '
          '  WHERE pt2.playlist_id = p.id AND t.cover_path IS NOT NULL '
          '  ORDER BY pt2.position ASC, pt2.id ASC LIMIT 1'
          ')) AS effective_cover, '
          'COUNT(pt.id) AS cnt '
          'FROM playlists p '
          'LEFT JOIN playlist_tracks pt ON pt.playlist_id = p.id '
          'GROUP BY p.id '
          'ORDER BY p.name COLLATE NOCASE ASC',
          readsFrom: {_db.playlists, _db.playlistTracks, _db.tracks},
        )
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => PlaylistSummary(
                  id: r.read<int>('id'),
                  name: r.read<String>('name'),
                  trackCount: r.read<int>('cnt'),
                  description: r.readNullable<String>('description'),
                  coverPath: r.readNullable<String>('effective_cover'),
                ),
              )
              .toList(),
        );
  }

  /// Verifica se [trackId] já está presente na playlist [playlistId].
  Future<bool> containsTrack(int playlistId, int trackId) async {
    final row = await _db
        .customSelect(
          'SELECT 1 AS hit FROM playlist_tracks '
          'WHERE playlist_id = ? AND track_id = ? LIMIT 1',
          variables: [
            Variable.withInt(playlistId),
            Variable.withInt(trackId),
          ],
        )
        .getSingleOrNull();
    return row != null;
  }

  /// Busca uma playlist do usuário pelo nome exato (para navegação do player).
  Future<PlaylistSummary?> findUserPlaylistByName(String name) async {
    final row = await _db
        .customSelect(
          'SELECT p.id, p.name, p.description, p.cover_path, COUNT(pt.id) AS cnt '
          'FROM playlists p '
          'LEFT JOIN playlist_tracks pt ON pt.playlist_id = p.id '
          'WHERE LOWER(TRIM(p.name)) = LOWER(TRIM(?)) '
          'GROUP BY p.id LIMIT 1',
          variables: [Variable.withString(name)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    return PlaylistSummary(
      id: row.read<int>('id'),
      name: row.read<String>('name'),
      trackCount: row.read<int>('cnt'),
      description: row.readNullable<String>('description'),
      coverPath: row.readNullable<String>('cover_path'),
    );
  }

  /// Atualiza nome, descrição e capa personalizada de uma playlist.
  Future<void> updatePlaylistDetails({
    required int id,
    required String name,
    String? description,
    String? coverPath,
    bool updateCover = false,
  }) async {
    final trimmedDesc = description?.trim();
    await (_db.update(_db.playlists)..where((p) => p.id.equals(id))).write(
      PlaylistsCompanion(
        name: Value(name.trim()),
        description: Value(
          (trimmedDesc == null || trimmedDesc.isEmpty) ? null : trimmedDesc,
        ),
        coverPath: updateCover ? Value(coverPath) : const Value.absent(),
      ),
    );
  }

  Future<int> createPlaylist(String name) async {
    return _db.into(_db.playlists).insert(
          PlaylistsCompanion.insert(name: name.trim()),
        );
  }

  Future<void> renamePlaylist(int id, String newName) async {
    await (_db.update(_db.playlists)..where((p) => p.id.equals(id))).write(
      PlaylistsCompanion(name: Value(newName.trim())),
    );
  }

  Future<void> deletePlaylist(int id) async {
    await (_db.delete(_db.playlists)..where((p) => p.id.equals(id))).go();
  }

  Future<void> addTrack(int playlistId, int trackId) async {
    final row = await _db
        .customSelect(
          'SELECT COALESCE(MAX(position), -1) AS max_pos '
          'FROM playlist_tracks WHERE playlist_id = ?',
          variables: [Variable.withInt(playlistId)],
        )
        .getSingle();
    final nextPos = row.read<int>('max_pos') + 1;
    await _db.into(_db.playlistTracks).insert(
          PlaylistTracksCompanion.insert(
            playlistId: playlistId,
            trackId: trackId,
            position: nextPos,
          ),
        );
  }

  Future<void> removeTrack(int playlistId, int trackId) async {
    await (_db.delete(_db.playlistTracks)
          ..where(
            (pt) =>
                pt.playlistId.equals(playlistId) & pt.trackId.equals(trackId),
          ))
        .go();
  }

  /// Atualiza a ordem das faixas de uma playlist (usado em "Ordenar para Mix").
  Future<void> reorderTracks(int playlistId, List<int> orderedTrackIds) async {
    if (orderedTrackIds.isEmpty) return;
    await _db.transaction(() async {
      await (_db.delete(_db.playlistTracks)
            ..where((pt) => pt.playlistId.equals(playlistId)))
          .go();
      for (var i = 0; i < orderedTrackIds.length; i++) {
        await _db.into(_db.playlistTracks).insert(
              PlaylistTracksCompanion.insert(
                playlistId: playlistId,
                trackId: orderedTrackIds[i],
                position: i,
              ),
            );
      }
    });
  }

  /// Faixas de uma playlist do usuário na ordem salva.
  Stream<List<domain.Track>> watchPlaylistTracks(int playlistId) {
    return _db
        .customSelect(
          'SELECT t.* FROM tracks t '
          'INNER JOIN playlist_tracks pt ON pt.track_id = t.id '
          'WHERE pt.playlist_id = ? '
          'ORDER BY pt.position ASC, pt.id ASC',
          variables: [Variable.withInt(playlistId)],
          readsFrom: {_db.tracks, _db.playlistTracks},
        )
        .watch()
        .map((rows) => rows.map(_rowToDomain).toList());
  }

  /// Faixas de uma playlist automática (10-playlists.png).
  Stream<List<domain.Track>> watchAutoPlaylistTracks(AutoPlaylistKind kind) {
    return switch (kind) {
      AutoPlaylistKind.mostPlayed => _db
          .customSelect(
            'SELECT * FROM tracks WHERE play_count > 0 '
            'ORDER BY play_count DESC, title COLLATE NOCASE ASC',
            readsFrom: {_db.tracks},
          )
          .watch()
          .map((rows) => rows.map(_rowToDomain).toList()),
      AutoPlaylistKind.mostPlayedMonth => _watchMostPlayedMonth(),
      AutoPlaylistKind.recentlyPlayed => _db
          .customSelect(
            'SELECT t.*, MAX(pe.played_at) AS last_played '
            'FROM tracks t '
            'INNER JOIN play_events pe ON pe.track_id = t.id '
            'GROUP BY t.id '
            'ORDER BY last_played DESC LIMIT 50',
            readsFrom: {_db.tracks, _db.playEvents},
          )
          .watch()
          .map((rows) => rows.map(_rowToDomain).toList()),
      AutoPlaylistKind.recentlyAdded => _db
          .customSelect(
            'SELECT * FROM tracks ORDER BY added_at DESC, id DESC LIMIT 100',
            readsFrom: {_db.tracks},
          )
          .watch()
          .map((rows) => rows.map(_rowToDomain).toList()),
      AutoPlaylistKind.neverPlayed => _db
          .customSelect(
            'SELECT * FROM tracks WHERE play_count = 0 '
            'ORDER BY artist COLLATE NOCASE ASC, album COLLATE NOCASE ASC, '
            'COALESCE(disc_number, 1) ASC, COALESCE(track_number, 999999) ASC, '
            'title COLLATE NOCASE ASC',
            readsFrom: {_db.tracks},
          )
          .watch()
          .map((rows) => rows.map(_rowToDomain).toList()),
      AutoPlaylistKind.favorites => _db
          .customSelect(
            'SELECT * FROM tracks WHERE is_favorite = 1 '
            'ORDER BY artist COLLATE NOCASE ASC, album COLLATE NOCASE ASC, '
            'title COLLATE NOCASE ASC',
            readsFrom: {_db.tracks},
          )
          .watch()
          .map((rows) => rows.map(_rowToDomain).toList()),
    };
  }

  Stream<List<domain.Track>> _watchMostPlayedMonth() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    final cutoffSeconds = cutoff.millisecondsSinceEpoch ~/ 1000;
    return _db
        .customSelect(
          'SELECT t.*, COUNT(pe.id) AS month_plays '
          'FROM tracks t '
          'INNER JOIN play_events pe ON pe.track_id = t.id '
          'WHERE pe.played_at >= ? '
          'GROUP BY t.id '
          'ORDER BY month_plays DESC, t.play_count DESC, t.title COLLATE NOCASE ASC',
          variables: [Variable.withInt(cutoffSeconds)],
          readsFrom: {_db.tracks, _db.playEvents},
        )
        .watch()
        .map((rows) => rows.map(_rowToDomain).toList());
  }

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
