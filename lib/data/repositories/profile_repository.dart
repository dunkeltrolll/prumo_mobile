import 'package:drift/drift.dart';

import '../../core/l10n/app_strings.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/profile_models.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';

const _artistGroupExpr =
    "COALESCE(NULLIF(TRIM(t.album_artist), ''), NULLIF(TRIM(t.artist), ''), '${AppStrings.unknownArtist}')";

/// Consultas SQL agrupadas 100% locais para a aba Perfil.
class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  /// Stream leve que emite sempre que `play_events` ou `tracks` (curtidas) mudam,
  /// permitindo atualizar o Perfil sem carregar eventos na memória.
  Stream<int> watchPlayEventsVersion() {
    return _db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM play_events) + '
          '(SELECT COUNT(*) FROM tracks WHERE is_favorite = 1) AS v',
          readsFrom: {_db.playEvents, _db.tracks},
        )
        .watchSingle()
        .map((r) => r.read<int>('v'));
  }

  Future<ProfileSummary> getSummary({DateTime? now}) async {
    final ref = now ?? DateTime.now();

    final aggRow = await _db
        .customSelect(
          'SELECT COUNT(pe.id) AS total_plays, '
          'COUNT(DISTINCT $_artistGroupExpr) AS distinct_artists, '
          'COUNT(DISTINCT t.album) AS distinct_albums, '
          'COUNT(DISTINCT pe.track_id) AS distinct_tracks, '
          'MIN(pe.played_at) AS first_played_at '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id',
        )
        .getSingle();

    final likesRow = await _db
        .customSelect(
          'SELECT COUNT(*) AS likes FROM tracks WHERE is_favorite = 1',
        )
        .getSingle();

    final totalPlays = aggRow.read<int>('total_plays');
    final firstPlayedAt = aggRow.readNullable<DateTime>('first_played_at');
    final likesCount = likesRow.read<int>('likes');

    var avgPerDay = 0;
    if (totalPlays > 0 && firstPlayedAt != null) {
      final days = ref.difference(firstPlayedAt).inDays + 1;
      final safeDays = days < 1 ? 1 : days;
      avgPerDay = (totalPlays / safeDays).round();
      if (avgPerDay == 0) avgPerDay = 1;
    }

    return ProfileSummary(
      totalPlays: totalPlays,
      distinctArtists: aggRow.read<int>('distinct_artists'),
      distinctAlbums: aggRow.read<int>('distinct_albums'),
      distinctTracks: aggRow.read<int>('distinct_tracks'),
      likesCount: likesCount,
      firstPlayedAt: firstPlayedAt,
      avgPerDay: avgPerDay,
    );
  }

  /// Contagem de execuções por mês nos últimos 12 meses (mês atual por último).
  Future<List<MonthlyPlays>> getLast12Months({DateTime? now}) async {
    final ref = now ?? DateTime.now();
    // Primeiro dia de 11 meses atrás (totalizando 12 meses até o atual).
    final startMonth = DateTime(ref.year, ref.month - 11, 1);
    final startSec = startMonth.millisecondsSinceEpoch ~/ 1000;

    final rows = await _db
        .customSelect(
          "SELECT strftime('%Y-%m', played_at, 'unixepoch', 'localtime') AS ym, "
          'COUNT(*) AS cnt '
          'FROM play_events '
          'WHERE played_at >= ? '
          'GROUP BY ym',
          variables: [Variable.withInt(startSec)],
        )
        .get();

    final byYm = <String, int>{
      for (final r in rows)
        if (r.readNullable<String>('ym') != null)
          r.read<String>('ym'): r.read<int>('cnt'),
    };

    final result = <MonthlyPlays>[];
    for (var i = 0; i < 12; i++) {
      final dt = DateTime(startMonth.year, startMonth.month + i, 1);
      final ym = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      result.add(
        MonthlyPlays(
          year: dt.year,
          month: dt.month,
          count: byYm[ym] ?? 0,
          isCurrentMonth: dt.year == ref.year && dt.month == ref.month,
        ),
      );
    }
    return result;
  }

  /// Top 10 Artistas, Álbuns e Faixas no período escolhido.
  /// Quando [period] é `allTime` e [useImported] é true, usa `lastfm_play_count`.
  Future<PeriodFavorites> getPeriodFavorites(
    ProfilePeriod period, {
    DateTime? now,
    bool useImported = false,
  }) async {
    if (period == ProfilePeriod.allTime && useImported) {
      return _getImportedAllTimeFavorites();
    }

    final cutoff = profilePeriodCutoff(period, now: now);
    final whereClause = cutoff != null ? 'WHERE pe.played_at >= ?' : '';
    final vars = cutoff != null
        ? [Variable.withInt(cutoff.millisecondsSinceEpoch ~/ 1000)]
        : const <Variable>[];

    // Top 10 Artistas (com foto do cache local `artist_bios` se existir).
    final artistRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, '
          'COUNT(pe.id) AS cnt, '
          'MAX(ab.image_url) AS img '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          'LEFT JOIN artist_bios ab ON ab.artist_key = LOWER($_artistGroupExpr) '
          '$whereClause '
          'GROUP BY artist_group '
          'ORDER BY cnt DESC, artist_group COLLATE NOCASE ASC '
          'LIMIT 10',
          variables: vars,
        )
        .get();

    final artists = artistRows
        .map(
          (r) => TopArtistItem(
            name: r.read<String>('artist_group'),
            playCount: r.read<int>('cnt'),
            imageUrl: r.readNullable<String>('img'),
          ),
        )
        .toList();

    // Top 10 Álbuns.
    final albumRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, '
          't.album AS album_name, '
          'COUNT(pe.id) AS cnt, '
          'COUNT(DISTINCT t.id) AS track_cnt, '
          'MIN(t.year) AS yr, '
          'MAX(t.cover_path) AS cover, '
          'MAX(t.dominant_color) AS dom_color, '
          'MAX(t.codec) AS codec '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          '$whereClause '
          'GROUP BY artist_group, t.album '
          'ORDER BY cnt DESC, t.album COLLATE NOCASE ASC '
          'LIMIT 10',
          variables: vars,
        )
        .get();

    final albums = albumRows
        .map(
          (r) => TopAlbumItem(
            albumSummary: AlbumSummary(
              artistGroup: r.read<String>('artist_group'),
              album: r.read<String>('album_name'),
              trackCount: r.read<int>('track_cnt'),
              year: r.readNullable<int>('yr'),
              coverPath: r.readNullable<String>('cover'),
              dominantColor: r.readNullable<int>('dom_color'),
              codec: r.read<String>('codec'),
            ),
            playCount: r.read<int>('cnt'),
          ),
        )
        .toList();

    // Top 10 Faixas.
    final trackRows = await _db
        .customSelect(
          'SELECT t.*, COUNT(pe.id) AS period_plays '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          '$whereClause '
          'GROUP BY pe.track_id '
          'ORDER BY period_plays DESC, t.title COLLATE NOCASE ASC '
          'LIMIT 10',
          variables: vars,
        )
        .get();

    final tracks = trackRows
        .map(
          (r) => TopTrackItem(
            track: _rowToTrack(r),
            playCount: r.read<int>('period_plays'),
          ),
        )
        .toList();

    return PeriodFavorites(artists: artists, albums: albums, tracks: tracks);
  }

  /// Rankings "Sempre" usando a contagem importada do Last.fm (`lastfm_play_count`).
  Future<PeriodFavorites> _getImportedAllTimeFavorites() async {
    final artistRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, '
          'SUM(t.lastfm_play_count) AS cnt, '
          'MAX(ab.image_url) AS img '
          'FROM tracks t '
          'LEFT JOIN artist_bios ab ON ab.artist_key = LOWER($_artistGroupExpr) '
          'WHERE t.lastfm_play_count > 0 '
          'GROUP BY artist_group '
          'ORDER BY cnt DESC, artist_group COLLATE NOCASE ASC '
          'LIMIT 10',
        )
        .get();

    final artists = artistRows
        .map(
          (r) => TopArtistItem(
            name: r.read<String>('artist_group'),
            playCount: r.read<int>('cnt'),
            imageUrl: r.readNullable<String>('img'),
          ),
        )
        .toList();

    final albumRows = await _db
        .customSelect(
          'SELECT $_artistGroupExpr AS artist_group, '
          't.album AS album_name, '
          'SUM(t.lastfm_play_count) AS cnt, '
          'COUNT(t.id) AS track_cnt, '
          'MIN(t.year) AS yr, '
          'MAX(t.cover_path) AS cover, '
          'MAX(t.dominant_color) AS dom_color, '
          'MAX(t.codec) AS codec '
          'FROM tracks t '
          'WHERE t.lastfm_play_count > 0 '
          'GROUP BY artist_group, t.album '
          'ORDER BY cnt DESC, t.album COLLATE NOCASE ASC '
          'LIMIT 10',
        )
        .get();

    final albums = albumRows
        .map(
          (r) => TopAlbumItem(
            albumSummary: AlbumSummary(
              artistGroup: r.read<String>('artist_group'),
              album: r.read<String>('album_name'),
              trackCount: r.read<int>('track_cnt'),
              year: r.readNullable<int>('yr'),
              coverPath: r.readNullable<String>('cover'),
              dominantColor: r.readNullable<int>('dom_color'),
              codec: r.read<String>('codec'),
            ),
            playCount: r.read<int>('cnt'),
          ),
        )
        .toList();

    final trackRows = await _db
        .customSelect(
          'SELECT * FROM tracks WHERE lastfm_play_count > 0 '
          'ORDER BY lastfm_play_count DESC, title COLLATE NOCASE ASC '
          'LIMIT 10',
        )
        .get();

    final tracks = trackRows
        .map(
          (r) => TopTrackItem(
            track: _rowToTrack(r),
            playCount: r.read<int>('lastfm_play_count'),
          ),
        )
        .toList();

    return PeriodFavorites(artists: artists, albums: albums, tracks: tracks);
  }

  /// Lote paginado de execuções recentes ("Últimas faixas").
  Future<List<RecentPlayItem>> getRecentPlays({
    required int limit,
    required int offset,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT pe.id AS event_id, pe.played_at AS event_played_at, t.* '
          'FROM play_events pe '
          'INNER JOIN tracks t ON t.id = pe.track_id '
          'ORDER BY pe.played_at DESC, pe.id DESC '
          'LIMIT ? OFFSET ?',
          variables: [Variable.withInt(limit), Variable.withInt(offset)],
        )
        .get();

    return rows
        .map(
          (r) => RecentPlayItem(
            eventId: r.read<int>('event_id'),
            track: _rowToTrack(r),
            playedAt: r.read<DateTime>('event_played_at'),
          ),
        )
        .toList();
  }

  static domain.Track _rowToTrack(QueryRow row) => domain.Track(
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
