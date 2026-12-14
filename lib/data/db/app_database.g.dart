// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $TracksTable extends Tracks with TableInfo<$TracksTable, Track> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumArtistMeta = const VerificationMeta(
    'albumArtist',
  );
  @override
  late final GeneratedColumn<String> albumArtist = GeneratedColumn<String>(
    'album_artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  @override
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discNumberMeta = const VerificationMeta(
    'discNumber',
  );
  @override
  late final GeneratedColumn<int> discNumber = GeneratedColumn<int>(
    'disc_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  @override
  late final GeneratedColumn<String> codec = GeneratedColumn<String>(
    'codec',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bitrateMeta = const VerificationMeta(
    'bitrate',
  );
  @override
  late final GeneratedColumn<int> bitrate = GeneratedColumn<int>(
    'bitrate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sampleRateMeta = const VerificationMeta(
    'sampleRate',
  );
  @override
  late final GeneratedColumn<int> sampleRate = GeneratedColumn<int>(
    'sample_rate',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rgTrackGainDbMeta = const VerificationMeta(
    'rgTrackGainDb',
  );
  @override
  late final GeneratedColumn<double> rgTrackGainDb = GeneratedColumn<double>(
    'rg_track_gain_db',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rgTrackPeakMeta = const VerificationMeta(
    'rgTrackPeak',
  );
  @override
  late final GeneratedColumn<double> rgTrackPeak = GeneratedColumn<double>(
    'rg_track_peak',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rgAlbumGainDbMeta = const VerificationMeta(
    'rgAlbumGainDb',
  );
  @override
  late final GeneratedColumn<double> rgAlbumGainDb = GeneratedColumn<double>(
    'rg_album_gain_db',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rgAlbumPeakMeta = const VerificationMeta(
    'rgAlbumPeak',
  );
  @override
  late final GeneratedColumn<double> rgAlbumPeak = GeneratedColumn<double>(
    'rg_album_peak',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  @override
  late final GeneratedColumn<double> bpm = GeneratedColumn<double>(
    'bpm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _musicalKeyMeta = const VerificationMeta(
    'musicalKey',
  );
  @override
  late final GeneratedColumn<String> musicalKey = GeneratedColumn<String>(
    'musical_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dominantColorMeta = const VerificationMeta(
    'dominantColor',
  );
  @override
  late final GeneratedColumn<int> dominantColor = GeneratedColumn<int>(
    'dominant_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playCountMeta = const VerificationMeta(
    'playCount',
  );
  @override
  late final GeneratedColumn<int> playCount = GeneratedColumn<int>(
    'play_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastfmPlayCountMeta = const VerificationMeta(
    'lastfmPlayCount',
  );
  @override
  late final GeneratedColumn<int> lastfmPlayCount = GeneratedColumn<int>(
    'lastfm_play_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _onlineIdMeta = const VerificationMeta(
    'onlineId',
  );
  @override
  late final GeneratedColumn<String> onlineId = GeneratedColumn<String>(
    'online_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageUrlMeta = const VerificationMeta(
    'pageUrl',
  );
  @override
  late final GeneratedColumn<String> pageUrl = GeneratedColumn<String>(
    'page_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataEditedMeta = const VerificationMeta(
    'metadataEdited',
  );
  @override
  late final GeneratedColumn<bool> metadataEdited = GeneratedColumn<bool>(
    'metadata_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("metadata_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    title,
    artist,
    albumArtist,
    album,
    year,
    trackNumber,
    discNumber,
    durationMs,
    codec,
    bitrate,
    sampleRate,
    rgTrackGainDb,
    rgTrackPeak,
    rgAlbumGainDb,
    rgAlbumPeak,
    bpm,
    musicalKey,
    coverPath,
    dominantColor,
    playCount,
    lastfmPlayCount,
    isFavorite,
    source,
    onlineId,
    pageUrl,
    thumbnailUrl,
    metadataEdited,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Track> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('album_artist')) {
      context.handle(
        _albumArtistMeta,
        albumArtist.isAcceptableOrUnknown(
          data['album_artist']!,
          _albumArtistMeta,
        ),
      );
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    } else if (isInserting) {
      context.missing(_albumMeta);
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('disc_number')) {
      context.handle(
        _discNumberMeta,
        discNumber.isAcceptableOrUnknown(data['disc_number']!, _discNumberMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('codec')) {
      context.handle(
        _codecMeta,
        codec.isAcceptableOrUnknown(data['codec']!, _codecMeta),
      );
    } else if (isInserting) {
      context.missing(_codecMeta);
    }
    if (data.containsKey('bitrate')) {
      context.handle(
        _bitrateMeta,
        bitrate.isAcceptableOrUnknown(data['bitrate']!, _bitrateMeta),
      );
    }
    if (data.containsKey('sample_rate')) {
      context.handle(
        _sampleRateMeta,
        sampleRate.isAcceptableOrUnknown(data['sample_rate']!, _sampleRateMeta),
      );
    }
    if (data.containsKey('rg_track_gain_db')) {
      context.handle(
        _rgTrackGainDbMeta,
        rgTrackGainDb.isAcceptableOrUnknown(
          data['rg_track_gain_db']!,
          _rgTrackGainDbMeta,
        ),
      );
    }
    if (data.containsKey('rg_track_peak')) {
      context.handle(
        _rgTrackPeakMeta,
        rgTrackPeak.isAcceptableOrUnknown(
          data['rg_track_peak']!,
          _rgTrackPeakMeta,
        ),
      );
    }
    if (data.containsKey('rg_album_gain_db')) {
      context.handle(
        _rgAlbumGainDbMeta,
        rgAlbumGainDb.isAcceptableOrUnknown(
          data['rg_album_gain_db']!,
          _rgAlbumGainDbMeta,
        ),
      );
    }
    if (data.containsKey('rg_album_peak')) {
      context.handle(
        _rgAlbumPeakMeta,
        rgAlbumPeak.isAcceptableOrUnknown(
          data['rg_album_peak']!,
          _rgAlbumPeakMeta,
        ),
      );
    }
    if (data.containsKey('bpm')) {
      context.handle(
        _bpmMeta,
        bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta),
      );
    }
    if (data.containsKey('musical_key')) {
      context.handle(
        _musicalKeyMeta,
        musicalKey.isAcceptableOrUnknown(data['musical_key']!, _musicalKeyMeta),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('dominant_color')) {
      context.handle(
        _dominantColorMeta,
        dominantColor.isAcceptableOrUnknown(
          data['dominant_color']!,
          _dominantColorMeta,
        ),
      );
    }
    if (data.containsKey('play_count')) {
      context.handle(
        _playCountMeta,
        playCount.isAcceptableOrUnknown(data['play_count']!, _playCountMeta),
      );
    }
    if (data.containsKey('lastfm_play_count')) {
      context.handle(
        _lastfmPlayCountMeta,
        lastfmPlayCount.isAcceptableOrUnknown(
          data['lastfm_play_count']!,
          _lastfmPlayCountMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('online_id')) {
      context.handle(
        _onlineIdMeta,
        onlineId.isAcceptableOrUnknown(data['online_id']!, _onlineIdMeta),
      );
    }
    if (data.containsKey('page_url')) {
      context.handle(
        _pageUrlMeta,
        pageUrl.isAcceptableOrUnknown(data['page_url']!, _pageUrlMeta),
      );
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('metadata_edited')) {
      context.handle(
        _metadataEditedMeta,
        metadataEdited.isAcceptableOrUnknown(
          data['metadata_edited']!,
          _metadataEditedMeta,
        ),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Track map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Track(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      albumArtist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_artist'],
      ),
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      discNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_number'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      codec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codec'],
      )!,
      bitrate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate'],
      ),
      sampleRate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sample_rate'],
      ),
      rgTrackGainDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rg_track_gain_db'],
      ),
      rgTrackPeak: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rg_track_peak'],
      ),
      rgAlbumGainDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rg_album_gain_db'],
      ),
      rgAlbumPeak: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rg_album_peak'],
      ),
      bpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bpm'],
      ),
      musicalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}musical_key'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      dominantColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dominant_color'],
      ),
      playCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}play_count'],
      )!,
      lastfmPlayCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lastfm_play_count'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      onlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}online_id'],
      ),
      pageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_url'],
      ),
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      metadataEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}metadata_edited'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }
}

class Track extends DataClass implements Insertable<Track> {
  final int id;
  final String path;
  final String title;
  final String artist;
  final String? albumArtist;
  final String album;
  final int? year;
  final int? trackNumber;
  final int? discNumber;
  final int durationMs;
  final String codec;
  final int? bitrate;
  final int? sampleRate;
  final double? rgTrackGainDb;
  final double? rgTrackPeak;
  final double? rgAlbumGainDb;
  final double? rgAlbumPeak;
  final double? bpm;
  final String? musicalKey;
  final String? coverPath;
  final int? dominantColor;
  final int playCount;
  final int lastfmPlayCount;
  final bool isFavorite;
  final String source;
  final String? onlineId;
  final String? pageUrl;
  final String? thumbnailUrl;
  final bool metadataEdited;
  final DateTime addedAt;
  const Track({
    required this.id,
    required this.path,
    required this.title,
    required this.artist,
    this.albumArtist,
    required this.album,
    this.year,
    this.trackNumber,
    this.discNumber,
    required this.durationMs,
    required this.codec,
    this.bitrate,
    this.sampleRate,
    this.rgTrackGainDb,
    this.rgTrackPeak,
    this.rgAlbumGainDb,
    this.rgAlbumPeak,
    this.bpm,
    this.musicalKey,
    this.coverPath,
    this.dominantColor,
    required this.playCount,
    required this.lastfmPlayCount,
    required this.isFavorite,
    required this.source,
    this.onlineId,
    this.pageUrl,
    this.thumbnailUrl,
    required this.metadataEdited,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    if (!nullToAbsent || albumArtist != null) {
      map['album_artist'] = Variable<String>(albumArtist);
    }
    map['album'] = Variable<String>(album);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || discNumber != null) {
      map['disc_number'] = Variable<int>(discNumber);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['codec'] = Variable<String>(codec);
    if (!nullToAbsent || bitrate != null) {
      map['bitrate'] = Variable<int>(bitrate);
    }
    if (!nullToAbsent || sampleRate != null) {
      map['sample_rate'] = Variable<int>(sampleRate);
    }
    if (!nullToAbsent || rgTrackGainDb != null) {
      map['rg_track_gain_db'] = Variable<double>(rgTrackGainDb);
    }
    if (!nullToAbsent || rgTrackPeak != null) {
      map['rg_track_peak'] = Variable<double>(rgTrackPeak);
    }
    if (!nullToAbsent || rgAlbumGainDb != null) {
      map['rg_album_gain_db'] = Variable<double>(rgAlbumGainDb);
    }
    if (!nullToAbsent || rgAlbumPeak != null) {
      map['rg_album_peak'] = Variable<double>(rgAlbumPeak);
    }
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<double>(bpm);
    }
    if (!nullToAbsent || musicalKey != null) {
      map['musical_key'] = Variable<String>(musicalKey);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    if (!nullToAbsent || dominantColor != null) {
      map['dominant_color'] = Variable<int>(dominantColor);
    }
    map['play_count'] = Variable<int>(playCount);
    map['lastfm_play_count'] = Variable<int>(lastfmPlayCount);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || onlineId != null) {
      map['online_id'] = Variable<String>(onlineId);
    }
    if (!nullToAbsent || pageUrl != null) {
      map['page_url'] = Variable<String>(pageUrl);
    }
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    map['metadata_edited'] = Variable<bool>(metadataEdited);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      id: Value(id),
      path: Value(path),
      title: Value(title),
      artist: Value(artist),
      albumArtist: albumArtist == null && nullToAbsent
          ? const Value.absent()
          : Value(albumArtist),
      album: Value(album),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      discNumber: discNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(discNumber),
      durationMs: Value(durationMs),
      codec: Value(codec),
      bitrate: bitrate == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrate),
      sampleRate: sampleRate == null && nullToAbsent
          ? const Value.absent()
          : Value(sampleRate),
      rgTrackGainDb: rgTrackGainDb == null && nullToAbsent
          ? const Value.absent()
          : Value(rgTrackGainDb),
      rgTrackPeak: rgTrackPeak == null && nullToAbsent
          ? const Value.absent()
          : Value(rgTrackPeak),
      rgAlbumGainDb: rgAlbumGainDb == null && nullToAbsent
          ? const Value.absent()
          : Value(rgAlbumGainDb),
      rgAlbumPeak: rgAlbumPeak == null && nullToAbsent
          ? const Value.absent()
          : Value(rgAlbumPeak),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      musicalKey: musicalKey == null && nullToAbsent
          ? const Value.absent()
          : Value(musicalKey),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      dominantColor: dominantColor == null && nullToAbsent
          ? const Value.absent()
          : Value(dominantColor),
      playCount: Value(playCount),
      lastfmPlayCount: Value(lastfmPlayCount),
      isFavorite: Value(isFavorite),
      source: Value(source),
      onlineId: onlineId == null && nullToAbsent
          ? const Value.absent()
          : Value(onlineId),
      pageUrl: pageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(pageUrl),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      metadataEdited: Value(metadataEdited),
      addedAt: Value(addedAt),
    );
  }

  factory Track.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Track(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      albumArtist: serializer.fromJson<String?>(json['albumArtist']),
      album: serializer.fromJson<String>(json['album']),
      year: serializer.fromJson<int?>(json['year']),
      trackNumber: serializer.fromJson<int?>(json['trackNumber']),
      discNumber: serializer.fromJson<int?>(json['discNumber']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      codec: serializer.fromJson<String>(json['codec']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
      sampleRate: serializer.fromJson<int?>(json['sampleRate']),
      rgTrackGainDb: serializer.fromJson<double?>(json['rgTrackGainDb']),
      rgTrackPeak: serializer.fromJson<double?>(json['rgTrackPeak']),
      rgAlbumGainDb: serializer.fromJson<double?>(json['rgAlbumGainDb']),
      rgAlbumPeak: serializer.fromJson<double?>(json['rgAlbumPeak']),
      bpm: serializer.fromJson<double?>(json['bpm']),
      musicalKey: serializer.fromJson<String?>(json['musicalKey']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      dominantColor: serializer.fromJson<int?>(json['dominantColor']),
      playCount: serializer.fromJson<int>(json['playCount']),
      lastfmPlayCount: serializer.fromJson<int>(json['lastfmPlayCount']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      source: serializer.fromJson<String>(json['source']),
      onlineId: serializer.fromJson<String?>(json['onlineId']),
      pageUrl: serializer.fromJson<String?>(json['pageUrl']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      metadataEdited: serializer.fromJson<bool>(json['metadataEdited']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'albumArtist': serializer.toJson<String?>(albumArtist),
      'album': serializer.toJson<String>(album),
      'year': serializer.toJson<int?>(year),
      'trackNumber': serializer.toJson<int?>(trackNumber),
      'discNumber': serializer.toJson<int?>(discNumber),
      'durationMs': serializer.toJson<int>(durationMs),
      'codec': serializer.toJson<String>(codec),
      'bitrate': serializer.toJson<int?>(bitrate),
      'sampleRate': serializer.toJson<int?>(sampleRate),
      'rgTrackGainDb': serializer.toJson<double?>(rgTrackGainDb),
      'rgTrackPeak': serializer.toJson<double?>(rgTrackPeak),
      'rgAlbumGainDb': serializer.toJson<double?>(rgAlbumGainDb),
      'rgAlbumPeak': serializer.toJson<double?>(rgAlbumPeak),
      'bpm': serializer.toJson<double?>(bpm),
      'musicalKey': serializer.toJson<String?>(musicalKey),
      'coverPath': serializer.toJson<String?>(coverPath),
      'dominantColor': serializer.toJson<int?>(dominantColor),
      'playCount': serializer.toJson<int>(playCount),
      'lastfmPlayCount': serializer.toJson<int>(lastfmPlayCount),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'source': serializer.toJson<String>(source),
      'onlineId': serializer.toJson<String?>(onlineId),
      'pageUrl': serializer.toJson<String?>(pageUrl),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'metadataEdited': serializer.toJson<bool>(metadataEdited),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  Track copyWith({
    int? id,
    String? path,
    String? title,
    String? artist,
    Value<String?> albumArtist = const Value.absent(),
    String? album,
    Value<int?> year = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> discNumber = const Value.absent(),
    int? durationMs,
    String? codec,
    Value<int?> bitrate = const Value.absent(),
    Value<int?> sampleRate = const Value.absent(),
    Value<double?> rgTrackGainDb = const Value.absent(),
    Value<double?> rgTrackPeak = const Value.absent(),
    Value<double?> rgAlbumGainDb = const Value.absent(),
    Value<double?> rgAlbumPeak = const Value.absent(),
    Value<double?> bpm = const Value.absent(),
    Value<String?> musicalKey = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    Value<int?> dominantColor = const Value.absent(),
    int? playCount,
    int? lastfmPlayCount,
    bool? isFavorite,
    String? source,
    Value<String?> onlineId = const Value.absent(),
    Value<String?> pageUrl = const Value.absent(),
    Value<String?> thumbnailUrl = const Value.absent(),
    bool? metadataEdited,
    DateTime? addedAt,
  }) => Track(
    id: id ?? this.id,
    path: path ?? this.path,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    albumArtist: albumArtist.present ? albumArtist.value : this.albumArtist,
    album: album ?? this.album,
    year: year.present ? year.value : this.year,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    durationMs: durationMs ?? this.durationMs,
    codec: codec ?? this.codec,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
    sampleRate: sampleRate.present ? sampleRate.value : this.sampleRate,
    rgTrackGainDb: rgTrackGainDb.present
        ? rgTrackGainDb.value
        : this.rgTrackGainDb,
    rgTrackPeak: rgTrackPeak.present ? rgTrackPeak.value : this.rgTrackPeak,
    rgAlbumGainDb: rgAlbumGainDb.present
        ? rgAlbumGainDb.value
        : this.rgAlbumGainDb,
    rgAlbumPeak: rgAlbumPeak.present ? rgAlbumPeak.value : this.rgAlbumPeak,
    bpm: bpm.present ? bpm.value : this.bpm,
    musicalKey: musicalKey.present ? musicalKey.value : this.musicalKey,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    dominantColor: dominantColor.present
        ? dominantColor.value
        : this.dominantColor,
    playCount: playCount ?? this.playCount,
    lastfmPlayCount: lastfmPlayCount ?? this.lastfmPlayCount,
    isFavorite: isFavorite ?? this.isFavorite,
    source: source ?? this.source,
    onlineId: onlineId.present ? onlineId.value : this.onlineId,
    pageUrl: pageUrl.present ? pageUrl.value : this.pageUrl,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    metadataEdited: metadataEdited ?? this.metadataEdited,
    addedAt: addedAt ?? this.addedAt,
  );
  Track copyWithCompanion(TracksCompanion data) {
    return Track(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      albumArtist: data.albumArtist.present
          ? data.albumArtist.value
          : this.albumArtist,
      album: data.album.present ? data.album.value : this.album,
      year: data.year.present ? data.year.value : this.year,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      discNumber: data.discNumber.present
          ? data.discNumber.value
          : this.discNumber,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      codec: data.codec.present ? data.codec.value : this.codec,
      bitrate: data.bitrate.present ? data.bitrate.value : this.bitrate,
      sampleRate: data.sampleRate.present
          ? data.sampleRate.value
          : this.sampleRate,
      rgTrackGainDb: data.rgTrackGainDb.present
          ? data.rgTrackGainDb.value
          : this.rgTrackGainDb,
      rgTrackPeak: data.rgTrackPeak.present
          ? data.rgTrackPeak.value
          : this.rgTrackPeak,
      rgAlbumGainDb: data.rgAlbumGainDb.present
          ? data.rgAlbumGainDb.value
          : this.rgAlbumGainDb,
      rgAlbumPeak: data.rgAlbumPeak.present
          ? data.rgAlbumPeak.value
          : this.rgAlbumPeak,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      musicalKey: data.musicalKey.present
          ? data.musicalKey.value
          : this.musicalKey,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      dominantColor: data.dominantColor.present
          ? data.dominantColor.value
          : this.dominantColor,
      playCount: data.playCount.present ? data.playCount.value : this.playCount,
      lastfmPlayCount: data.lastfmPlayCount.present
          ? data.lastfmPlayCount.value
          : this.lastfmPlayCount,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      source: data.source.present ? data.source.value : this.source,
      onlineId: data.onlineId.present ? data.onlineId.value : this.onlineId,
      pageUrl: data.pageUrl.present ? data.pageUrl.value : this.pageUrl,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      metadataEdited: data.metadataEdited.present
          ? data.metadataEdited.value
          : this.metadataEdited,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Track(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('album: $album, ')
          ..write('year: $year, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('durationMs: $durationMs, ')
          ..write('codec: $codec, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('rgTrackGainDb: $rgTrackGainDb, ')
          ..write('rgTrackPeak: $rgTrackPeak, ')
          ..write('rgAlbumGainDb: $rgAlbumGainDb, ')
          ..write('rgAlbumPeak: $rgAlbumPeak, ')
          ..write('bpm: $bpm, ')
          ..write('musicalKey: $musicalKey, ')
          ..write('coverPath: $coverPath, ')
          ..write('dominantColor: $dominantColor, ')
          ..write('playCount: $playCount, ')
          ..write('lastfmPlayCount: $lastfmPlayCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('source: $source, ')
          ..write('onlineId: $onlineId, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('metadataEdited: $metadataEdited, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    path,
    title,
    artist,
    albumArtist,
    album,
    year,
    trackNumber,
    discNumber,
    durationMs,
    codec,
    bitrate,
    sampleRate,
    rgTrackGainDb,
    rgTrackPeak,
    rgAlbumGainDb,
    rgAlbumPeak,
    bpm,
    musicalKey,
    coverPath,
    dominantColor,
    playCount,
    lastfmPlayCount,
    isFavorite,
    source,
    onlineId,
    pageUrl,
    thumbnailUrl,
    metadataEdited,
    addedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Track &&
          other.id == this.id &&
          other.path == this.path &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.albumArtist == this.albumArtist &&
          other.album == this.album &&
          other.year == this.year &&
          other.trackNumber == this.trackNumber &&
          other.discNumber == this.discNumber &&
          other.durationMs == this.durationMs &&
          other.codec == this.codec &&
          other.bitrate == this.bitrate &&
          other.sampleRate == this.sampleRate &&
          other.rgTrackGainDb == this.rgTrackGainDb &&
          other.rgTrackPeak == this.rgTrackPeak &&
          other.rgAlbumGainDb == this.rgAlbumGainDb &&
          other.rgAlbumPeak == this.rgAlbumPeak &&
          other.bpm == this.bpm &&
          other.musicalKey == this.musicalKey &&
          other.coverPath == this.coverPath &&
          other.dominantColor == this.dominantColor &&
          other.playCount == this.playCount &&
          other.lastfmPlayCount == this.lastfmPlayCount &&
          other.isFavorite == this.isFavorite &&
          other.source == this.source &&
          other.onlineId == this.onlineId &&
          other.pageUrl == this.pageUrl &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.metadataEdited == this.metadataEdited &&
          other.addedAt == this.addedAt);
}

class TracksCompanion extends UpdateCompanion<Track> {
  final Value<int> id;
  final Value<String> path;
  final Value<String> title;
  final Value<String> artist;
  final Value<String?> albumArtist;
  final Value<String> album;
  final Value<int?> year;
  final Value<int?> trackNumber;
  final Value<int?> discNumber;
  final Value<int> durationMs;
  final Value<String> codec;
  final Value<int?> bitrate;
  final Value<int?> sampleRate;
  final Value<double?> rgTrackGainDb;
  final Value<double?> rgTrackPeak;
  final Value<double?> rgAlbumGainDb;
  final Value<double?> rgAlbumPeak;
  final Value<double?> bpm;
  final Value<String?> musicalKey;
  final Value<String?> coverPath;
  final Value<int?> dominantColor;
  final Value<int> playCount;
  final Value<int> lastfmPlayCount;
  final Value<bool> isFavorite;
  final Value<String> source;
  final Value<String?> onlineId;
  final Value<String?> pageUrl;
  final Value<String?> thumbnailUrl;
  final Value<bool> metadataEdited;
  final Value<DateTime> addedAt;
  const TracksCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.albumArtist = const Value.absent(),
    this.album = const Value.absent(),
    this.year = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.codec = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.rgTrackGainDb = const Value.absent(),
    this.rgTrackPeak = const Value.absent(),
    this.rgAlbumGainDb = const Value.absent(),
    this.rgAlbumPeak = const Value.absent(),
    this.bpm = const Value.absent(),
    this.musicalKey = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.dominantColor = const Value.absent(),
    this.playCount = const Value.absent(),
    this.lastfmPlayCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.source = const Value.absent(),
    this.onlineId = const Value.absent(),
    this.pageUrl = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.metadataEdited = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  TracksCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    required String title,
    required String artist,
    this.albumArtist = const Value.absent(),
    required String album,
    this.year = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.durationMs = const Value.absent(),
    required String codec,
    this.bitrate = const Value.absent(),
    this.sampleRate = const Value.absent(),
    this.rgTrackGainDb = const Value.absent(),
    this.rgTrackPeak = const Value.absent(),
    this.rgAlbumGainDb = const Value.absent(),
    this.rgAlbumPeak = const Value.absent(),
    this.bpm = const Value.absent(),
    this.musicalKey = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.dominantColor = const Value.absent(),
    this.playCount = const Value.absent(),
    this.lastfmPlayCount = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.source = const Value.absent(),
    this.onlineId = const Value.absent(),
    this.pageUrl = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.metadataEdited = const Value.absent(),
    this.addedAt = const Value.absent(),
  }) : path = Value(path),
       title = Value(title),
       artist = Value(artist),
       album = Value(album),
       codec = Value(codec);
  static Insertable<Track> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? albumArtist,
    Expression<String>? album,
    Expression<int>? year,
    Expression<int>? trackNumber,
    Expression<int>? discNumber,
    Expression<int>? durationMs,
    Expression<String>? codec,
    Expression<int>? bitrate,
    Expression<int>? sampleRate,
    Expression<double>? rgTrackGainDb,
    Expression<double>? rgTrackPeak,
    Expression<double>? rgAlbumGainDb,
    Expression<double>? rgAlbumPeak,
    Expression<double>? bpm,
    Expression<String>? musicalKey,
    Expression<String>? coverPath,
    Expression<int>? dominantColor,
    Expression<int>? playCount,
    Expression<int>? lastfmPlayCount,
    Expression<bool>? isFavorite,
    Expression<String>? source,
    Expression<String>? onlineId,
    Expression<String>? pageUrl,
    Expression<String>? thumbnailUrl,
    Expression<bool>? metadataEdited,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (albumArtist != null) 'album_artist': albumArtist,
      if (album != null) 'album': album,
      if (year != null) 'year': year,
      if (trackNumber != null) 'track_number': trackNumber,
      if (discNumber != null) 'disc_number': discNumber,
      if (durationMs != null) 'duration_ms': durationMs,
      if (codec != null) 'codec': codec,
      if (bitrate != null) 'bitrate': bitrate,
      if (sampleRate != null) 'sample_rate': sampleRate,
      if (rgTrackGainDb != null) 'rg_track_gain_db': rgTrackGainDb,
      if (rgTrackPeak != null) 'rg_track_peak': rgTrackPeak,
      if (rgAlbumGainDb != null) 'rg_album_gain_db': rgAlbumGainDb,
      if (rgAlbumPeak != null) 'rg_album_peak': rgAlbumPeak,
      if (bpm != null) 'bpm': bpm,
      if (musicalKey != null) 'musical_key': musicalKey,
      if (coverPath != null) 'cover_path': coverPath,
      if (dominantColor != null) 'dominant_color': dominantColor,
      if (playCount != null) 'play_count': playCount,
      if (lastfmPlayCount != null) 'lastfm_play_count': lastfmPlayCount,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (source != null) 'source': source,
      if (onlineId != null) 'online_id': onlineId,
      if (pageUrl != null) 'page_url': pageUrl,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (metadataEdited != null) 'metadata_edited': metadataEdited,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  TracksCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<String>? title,
    Value<String>? artist,
    Value<String?>? albumArtist,
    Value<String>? album,
    Value<int?>? year,
    Value<int?>? trackNumber,
    Value<int?>? discNumber,
    Value<int>? durationMs,
    Value<String>? codec,
    Value<int?>? bitrate,
    Value<int?>? sampleRate,
    Value<double?>? rgTrackGainDb,
    Value<double?>? rgTrackPeak,
    Value<double?>? rgAlbumGainDb,
    Value<double?>? rgAlbumPeak,
    Value<double?>? bpm,
    Value<String?>? musicalKey,
    Value<String?>? coverPath,
    Value<int?>? dominantColor,
    Value<int>? playCount,
    Value<int>? lastfmPlayCount,
    Value<bool>? isFavorite,
    Value<String>? source,
    Value<String?>? onlineId,
    Value<String?>? pageUrl,
    Value<String?>? thumbnailUrl,
    Value<bool>? metadataEdited,
    Value<DateTime>? addedAt,
  }) {
    return TracksCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      albumArtist: albumArtist ?? this.albumArtist,
      album: album ?? this.album,
      year: year ?? this.year,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      durationMs: durationMs ?? this.durationMs,
      codec: codec ?? this.codec,
      bitrate: bitrate ?? this.bitrate,
      sampleRate: sampleRate ?? this.sampleRate,
      rgTrackGainDb: rgTrackGainDb ?? this.rgTrackGainDb,
      rgTrackPeak: rgTrackPeak ?? this.rgTrackPeak,
      rgAlbumGainDb: rgAlbumGainDb ?? this.rgAlbumGainDb,
      rgAlbumPeak: rgAlbumPeak ?? this.rgAlbumPeak,
      bpm: bpm ?? this.bpm,
      musicalKey: musicalKey ?? this.musicalKey,
      coverPath: coverPath ?? this.coverPath,
      dominantColor: dominantColor ?? this.dominantColor,
      playCount: playCount ?? this.playCount,
      lastfmPlayCount: lastfmPlayCount ?? this.lastfmPlayCount,
      isFavorite: isFavorite ?? this.isFavorite,
      source: source ?? this.source,
      onlineId: onlineId ?? this.onlineId,
      pageUrl: pageUrl ?? this.pageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      metadataEdited: metadataEdited ?? this.metadataEdited,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (albumArtist.present) {
      map['album_artist'] = Variable<String>(albumArtist.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (discNumber.present) {
      map['disc_number'] = Variable<int>(discNumber.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (bitrate.present) {
      map['bitrate'] = Variable<int>(bitrate.value);
    }
    if (sampleRate.present) {
      map['sample_rate'] = Variable<int>(sampleRate.value);
    }
    if (rgTrackGainDb.present) {
      map['rg_track_gain_db'] = Variable<double>(rgTrackGainDb.value);
    }
    if (rgTrackPeak.present) {
      map['rg_track_peak'] = Variable<double>(rgTrackPeak.value);
    }
    if (rgAlbumGainDb.present) {
      map['rg_album_gain_db'] = Variable<double>(rgAlbumGainDb.value);
    }
    if (rgAlbumPeak.present) {
      map['rg_album_peak'] = Variable<double>(rgAlbumPeak.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<double>(bpm.value);
    }
    if (musicalKey.present) {
      map['musical_key'] = Variable<String>(musicalKey.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (dominantColor.present) {
      map['dominant_color'] = Variable<int>(dominantColor.value);
    }
    if (playCount.present) {
      map['play_count'] = Variable<int>(playCount.value);
    }
    if (lastfmPlayCount.present) {
      map['lastfm_play_count'] = Variable<int>(lastfmPlayCount.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (onlineId.present) {
      map['online_id'] = Variable<String>(onlineId.value);
    }
    if (pageUrl.present) {
      map['page_url'] = Variable<String>(pageUrl.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (metadataEdited.present) {
      map['metadata_edited'] = Variable<bool>(metadataEdited.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('albumArtist: $albumArtist, ')
          ..write('album: $album, ')
          ..write('year: $year, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('durationMs: $durationMs, ')
          ..write('codec: $codec, ')
          ..write('bitrate: $bitrate, ')
          ..write('sampleRate: $sampleRate, ')
          ..write('rgTrackGainDb: $rgTrackGainDb, ')
          ..write('rgTrackPeak: $rgTrackPeak, ')
          ..write('rgAlbumGainDb: $rgAlbumGainDb, ')
          ..write('rgAlbumPeak: $rgAlbumPeak, ')
          ..write('bpm: $bpm, ')
          ..write('musicalKey: $musicalKey, ')
          ..write('coverPath: $coverPath, ')
          ..write('dominantColor: $dominantColor, ')
          ..write('playCount: $playCount, ')
          ..write('lastfmPlayCount: $lastfmPlayCount, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('source: $source, ')
          ..write('onlineId: $onlineId, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('metadataEdited: $metadataEdited, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $PlaylistsTable extends Playlists
    with TableInfo<$PlaylistsTable, Playlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    coverPath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<Playlist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Playlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playlist(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlaylistsTable createAlias(String alias) {
    return $PlaylistsTable(attachedDatabase, alias);
  }
}

class Playlist extends DataClass implements Insertable<Playlist> {
  final int id;
  final String name;
  final String? description;
  final String? coverPath;
  final DateTime createdAt;
  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.coverPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      createdAt: Value(createdAt),
    );
  }

  factory Playlist.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playlist(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'coverPath': serializer.toJson<String?>(coverPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Playlist copyWith({
    int? id,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    DateTime? createdAt,
  }) => Playlist(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    createdAt: createdAt ?? this.createdAt,
  );
  Playlist copyWithCompanion(PlaylistsCompanion data) {
    return Playlist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playlist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverPath: $coverPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, description, coverPath, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playlist &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.coverPath == this.coverPath &&
          other.createdAt == this.createdAt);
}

class PlaylistsCompanion extends UpdateCompanion<Playlist> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> coverPath;
  final Value<DateTime> createdAt;
  const PlaylistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Playlist> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? coverPath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (coverPath != null) 'cover_path': coverPath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PlaylistsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? coverPath,
    Value<DateTime>? createdAt,
  }) {
    return PlaylistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverPath: coverPath ?? this.coverPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverPath: $coverPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlaylistTracksTable extends PlaylistTracks
    with TableInfo<$PlaylistTracksTable, PlaylistTrack> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, playlistId, trackId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_tracks';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistTrack> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistTrack map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistTrack(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PlaylistTracksTable createAlias(String alias) {
    return $PlaylistTracksTable(attachedDatabase, alias);
  }
}

class PlaylistTrack extends DataClass implements Insertable<PlaylistTrack> {
  final int id;
  final int playlistId;
  final int trackId;
  final int position;
  const PlaylistTrack({
    required this.id,
    required this.playlistId,
    required this.trackId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<int>(playlistId);
    map['track_id'] = Variable<int>(trackId);
    map['position'] = Variable<int>(position);
    return map;
  }

  PlaylistTracksCompanion toCompanion(bool nullToAbsent) {
    return PlaylistTracksCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      trackId: Value(trackId),
      position: Value(position),
    );
  }

  factory PlaylistTrack.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistTrack(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<int>(json['playlistId']),
      trackId: serializer.fromJson<int>(json['trackId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<int>(playlistId),
      'trackId': serializer.toJson<int>(trackId),
      'position': serializer.toJson<int>(position),
    };
  }

  PlaylistTrack copyWith({
    int? id,
    int? playlistId,
    int? trackId,
    int? position,
  }) => PlaylistTrack(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    trackId: trackId ?? this.trackId,
    position: position ?? this.position,
  );
  PlaylistTrack copyWithCompanion(PlaylistTracksCompanion data) {
    return PlaylistTrack(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTrack(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, playlistId, trackId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistTrack &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.trackId == this.trackId &&
          other.position == this.position);
}

class PlaylistTracksCompanion extends UpdateCompanion<PlaylistTrack> {
  final Value<int> id;
  final Value<int> playlistId;
  final Value<int> trackId;
  final Value<int> position;
  const PlaylistTracksCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.position = const Value.absent(),
  });
  PlaylistTracksCompanion.insert({
    this.id = const Value.absent(),
    required int playlistId,
    required int trackId,
    required int position,
  }) : playlistId = Value(playlistId),
       trackId = Value(trackId),
       position = Value(position);
  static Insertable<PlaylistTrack> custom({
    Expression<int>? id,
    Expression<int>? playlistId,
    Expression<int>? trackId,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (trackId != null) 'track_id': trackId,
      if (position != null) 'position': position,
    });
  }

  PlaylistTracksCompanion copyWith({
    Value<int>? id,
    Value<int>? playlistId,
    Value<int>? trackId,
    Value<int>? position,
  }) {
    return PlaylistTracksCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      trackId: trackId ?? this.trackId,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTracksCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $PlayEventsTable extends PlayEvents
    with TableInfo<$PlayEventsTable, PlayEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _playedAtMeta = const VerificationMeta(
    'playedAt',
  );
  @override
  late final GeneratedColumn<DateTime> playedAt = GeneratedColumn<DateTime>(
    'played_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, trackId, playedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'play_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('played_at')) {
      context.handle(
        _playedAtMeta,
        playedAt.isAcceptableOrUnknown(data['played_at']!, _playedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      playedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}played_at'],
      )!,
    );
  }

  @override
  $PlayEventsTable createAlias(String alias) {
    return $PlayEventsTable(attachedDatabase, alias);
  }
}

class PlayEvent extends DataClass implements Insertable<PlayEvent> {
  final int id;
  final int trackId;
  final DateTime playedAt;
  const PlayEvent({
    required this.id,
    required this.trackId,
    required this.playedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<int>(trackId);
    map['played_at'] = Variable<DateTime>(playedAt);
    return map;
  }

  PlayEventsCompanion toCompanion(bool nullToAbsent) {
    return PlayEventsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      playedAt: Value(playedAt),
    );
  }

  factory PlayEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayEvent(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<int>(json['trackId']),
      playedAt: serializer.fromJson<DateTime>(json['playedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<int>(trackId),
      'playedAt': serializer.toJson<DateTime>(playedAt),
    };
  }

  PlayEvent copyWith({int? id, int? trackId, DateTime? playedAt}) => PlayEvent(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    playedAt: playedAt ?? this.playedAt,
  );
  PlayEvent copyWithCompanion(PlayEventsCompanion data) {
    return PlayEvent(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      playedAt: data.playedAt.present ? data.playedAt.value : this.playedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayEvent(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, trackId, playedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayEvent &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.playedAt == this.playedAt);
}

class PlayEventsCompanion extends UpdateCompanion<PlayEvent> {
  final Value<int> id;
  final Value<int> trackId;
  final Value<DateTime> playedAt;
  const PlayEventsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.playedAt = const Value.absent(),
  });
  PlayEventsCompanion.insert({
    this.id = const Value.absent(),
    required int trackId,
    this.playedAt = const Value.absent(),
  }) : trackId = Value(trackId);
  static Insertable<PlayEvent> custom({
    Expression<int>? id,
    Expression<int>? trackId,
    Expression<DateTime>? playedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (playedAt != null) 'played_at': playedAt,
    });
  }

  PlayEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? trackId,
    Value<DateTime>? playedAt,
  }) {
    return PlayEventsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      playedAt: playedAt ?? this.playedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (playedAt.present) {
      map['played_at'] = Variable<DateTime>(playedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayEventsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('playedAt: $playedAt')
          ..write(')'))
        .toString();
  }
}

class $MusicFoldersTable extends MusicFolders
    with TableInfo<$MusicFoldersTable, MusicFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MusicFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, path, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'music_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<MusicFolder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MusicFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MusicFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $MusicFoldersTable createAlias(String alias) {
    return $MusicFoldersTable(attachedDatabase, alias);
  }
}

class MusicFolder extends DataClass implements Insertable<MusicFolder> {
  final int id;
  final String path;
  final DateTime addedAt;
  const MusicFolder({
    required this.id,
    required this.path,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  MusicFoldersCompanion toCompanion(bool nullToAbsent) {
    return MusicFoldersCompanion(
      id: Value(id),
      path: Value(path),
      addedAt: Value(addedAt),
    );
  }

  factory MusicFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MusicFolder(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  MusicFolder copyWith({int? id, String? path, DateTime? addedAt}) =>
      MusicFolder(
        id: id ?? this.id,
        path: path ?? this.path,
        addedAt: addedAt ?? this.addedAt,
      );
  MusicFolder copyWithCompanion(MusicFoldersCompanion data) {
    return MusicFolder(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MusicFolder(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, path, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MusicFolder &&
          other.id == this.id &&
          other.path == this.path &&
          other.addedAt == this.addedAt);
}

class MusicFoldersCompanion extends UpdateCompanion<MusicFolder> {
  final Value<int> id;
  final Value<String> path;
  final Value<DateTime> addedAt;
  const MusicFoldersCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  MusicFoldersCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    this.addedAt = const Value.absent(),
  }) : path = Value(path);
  static Insertable<MusicFolder> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  MusicFoldersCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<DateTime>? addedAt,
  }) {
    return MusicFoldersCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MusicFoldersCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

class $LyricsTable extends Lyrics with TableInfo<$LyricsTable, Lyric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LyricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _trackIdMeta = const VerificationMeta(
    'trackId',
  );
  @override
  late final GeneratedColumn<int> trackId = GeneratedColumn<int>(
    'track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _syncedLrcMeta = const VerificationMeta(
    'syncedLrc',
  );
  @override
  late final GeneratedColumn<String> syncedLrc = GeneratedColumn<String>(
    'synced_lrc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plainTextMeta = const VerificationMeta(
    'plainText',
  );
  @override
  late final GeneratedColumn<String> plainText = GeneratedColumn<String>(
    'plain_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _notFoundUntilMeta = const VerificationMeta(
    'notFoundUntil',
  );
  @override
  late final GeneratedColumn<DateTime> notFoundUntil =
      GeneratedColumn<DateTime>(
        'not_found_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    trackId,
    syncedLrc,
    plainText,
    source,
    fetchedAt,
    notFoundUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lyrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lyric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(
        _trackIdMeta,
        trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('synced_lrc')) {
      context.handle(
        _syncedLrcMeta,
        syncedLrc.isAcceptableOrUnknown(data['synced_lrc']!, _syncedLrcMeta),
      );
    }
    if (data.containsKey('plain_text')) {
      context.handle(
        _plainTextMeta,
        plainText.isAcceptableOrUnknown(data['plain_text']!, _plainTextMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    if (data.containsKey('not_found_until')) {
      context.handle(
        _notFoundUntilMeta,
        notFoundUntil.isAcceptableOrUnknown(
          data['not_found_until']!,
          _notFoundUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lyric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lyric(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      trackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_id'],
      )!,
      syncedLrc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synced_lrc'],
      ),
      plainText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plain_text'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
      notFoundUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}not_found_until'],
      ),
    );
  }

  @override
  $LyricsTable createAlias(String alias) {
    return $LyricsTable(attachedDatabase, alias);
  }
}

class Lyric extends DataClass implements Insertable<Lyric> {
  final int id;
  final int trackId;
  final String? syncedLrc;
  final String? plainText;
  final String source;
  final DateTime fetchedAt;
  final DateTime? notFoundUntil;
  const Lyric({
    required this.id,
    required this.trackId,
    this.syncedLrc,
    this.plainText,
    required this.source,
    required this.fetchedAt,
    this.notFoundUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['track_id'] = Variable<int>(trackId);
    if (!nullToAbsent || syncedLrc != null) {
      map['synced_lrc'] = Variable<String>(syncedLrc);
    }
    if (!nullToAbsent || plainText != null) {
      map['plain_text'] = Variable<String>(plainText);
    }
    map['source'] = Variable<String>(source);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    if (!nullToAbsent || notFoundUntil != null) {
      map['not_found_until'] = Variable<DateTime>(notFoundUntil);
    }
    return map;
  }

  LyricsCompanion toCompanion(bool nullToAbsent) {
    return LyricsCompanion(
      id: Value(id),
      trackId: Value(trackId),
      syncedLrc: syncedLrc == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedLrc),
      plainText: plainText == null && nullToAbsent
          ? const Value.absent()
          : Value(plainText),
      source: Value(source),
      fetchedAt: Value(fetchedAt),
      notFoundUntil: notFoundUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(notFoundUntil),
    );
  }

  factory Lyric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lyric(
      id: serializer.fromJson<int>(json['id']),
      trackId: serializer.fromJson<int>(json['trackId']),
      syncedLrc: serializer.fromJson<String?>(json['syncedLrc']),
      plainText: serializer.fromJson<String?>(json['plainText']),
      source: serializer.fromJson<String>(json['source']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
      notFoundUntil: serializer.fromJson<DateTime?>(json['notFoundUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'trackId': serializer.toJson<int>(trackId),
      'syncedLrc': serializer.toJson<String?>(syncedLrc),
      'plainText': serializer.toJson<String?>(plainText),
      'source': serializer.toJson<String>(source),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
      'notFoundUntil': serializer.toJson<DateTime?>(notFoundUntil),
    };
  }

  Lyric copyWith({
    int? id,
    int? trackId,
    Value<String?> syncedLrc = const Value.absent(),
    Value<String?> plainText = const Value.absent(),
    String? source,
    DateTime? fetchedAt,
    Value<DateTime?> notFoundUntil = const Value.absent(),
  }) => Lyric(
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    syncedLrc: syncedLrc.present ? syncedLrc.value : this.syncedLrc,
    plainText: plainText.present ? plainText.value : this.plainText,
    source: source ?? this.source,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    notFoundUntil: notFoundUntil.present
        ? notFoundUntil.value
        : this.notFoundUntil,
  );
  Lyric copyWithCompanion(LyricsCompanion data) {
    return Lyric(
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      syncedLrc: data.syncedLrc.present ? data.syncedLrc.value : this.syncedLrc,
      plainText: data.plainText.present ? data.plainText.value : this.plainText,
      source: data.source.present ? data.source.value : this.source,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      notFoundUntil: data.notFoundUntil.present
          ? data.notFoundUntil.value
          : this.notFoundUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lyric(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('syncedLrc: $syncedLrc, ')
          ..write('plainText: $plainText, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notFoundUntil: $notFoundUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    trackId,
    syncedLrc,
    plainText,
    source,
    fetchedAt,
    notFoundUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lyric &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.syncedLrc == this.syncedLrc &&
          other.plainText == this.plainText &&
          other.source == this.source &&
          other.fetchedAt == this.fetchedAt &&
          other.notFoundUntil == this.notFoundUntil);
}

class LyricsCompanion extends UpdateCompanion<Lyric> {
  final Value<int> id;
  final Value<int> trackId;
  final Value<String?> syncedLrc;
  final Value<String?> plainText;
  final Value<String> source;
  final Value<DateTime> fetchedAt;
  final Value<DateTime?> notFoundUntil;
  const LyricsCompanion({
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.syncedLrc = const Value.absent(),
    this.plainText = const Value.absent(),
    this.source = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.notFoundUntil = const Value.absent(),
  });
  LyricsCompanion.insert({
    this.id = const Value.absent(),
    required int trackId,
    this.syncedLrc = const Value.absent(),
    this.plainText = const Value.absent(),
    required String source,
    this.fetchedAt = const Value.absent(),
    this.notFoundUntil = const Value.absent(),
  }) : trackId = Value(trackId),
       source = Value(source);
  static Insertable<Lyric> custom({
    Expression<int>? id,
    Expression<int>? trackId,
    Expression<String>? syncedLrc,
    Expression<String>? plainText,
    Expression<String>? source,
    Expression<DateTime>? fetchedAt,
    Expression<DateTime>? notFoundUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (syncedLrc != null) 'synced_lrc': syncedLrc,
      if (plainText != null) 'plain_text': plainText,
      if (source != null) 'source': source,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (notFoundUntil != null) 'not_found_until': notFoundUntil,
    });
  }

  LyricsCompanion copyWith({
    Value<int>? id,
    Value<int>? trackId,
    Value<String?>? syncedLrc,
    Value<String?>? plainText,
    Value<String>? source,
    Value<DateTime>? fetchedAt,
    Value<DateTime?>? notFoundUntil,
  }) {
    return LyricsCompanion(
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      syncedLrc: syncedLrc ?? this.syncedLrc,
      plainText: plainText ?? this.plainText,
      source: source ?? this.source,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      notFoundUntil: notFoundUntil ?? this.notFoundUntil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<int>(trackId.value);
    }
    if (syncedLrc.present) {
      map['synced_lrc'] = Variable<String>(syncedLrc.value);
    }
    if (plainText.present) {
      map['plain_text'] = Variable<String>(plainText.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (notFoundUntil.present) {
      map['not_found_until'] = Variable<DateTime>(notFoundUntil.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LyricsCompanion(')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('syncedLrc: $syncedLrc, ')
          ..write('plainText: $plainText, ')
          ..write('source: $source, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notFoundUntil: $notFoundUntil')
          ..write(')'))
        .toString();
  }
}

class $ArtistBiosTable extends ArtistBios
    with TableInfo<$ArtistBiosTable, ArtistBio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtistBiosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _artistKeyMeta = const VerificationMeta(
    'artistKey',
  );
  @override
  late final GeneratedColumn<String> artistKey = GeneratedColumn<String>(
    'artist_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _artistNameMeta = const VerificationMeta(
    'artistName',
  );
  @override
  late final GeneratedColumn<String> artistName = GeneratedColumn<String>(
    'artist_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bioTextMeta = const VerificationMeta(
    'bioText',
  );
  @override
  late final GeneratedColumn<String> bioText = GeneratedColumn<String>(
    'bio_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translatedPtMeta = const VerificationMeta(
    'translatedPt',
  );
  @override
  late final GeneratedColumn<String> translatedPt = GeneratedColumn<String>(
    'translated_pt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translatedAtMeta = const VerificationMeta(
    'translatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> translatedAt = GeneratedColumn<DateTime>(
    'translated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _listenersMeta = const VerificationMeta(
    'listeners',
  );
  @override
  late final GeneratedColumn<int> listeners = GeneratedColumn<int>(
    'listeners',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playcountMeta = const VerificationMeta(
    'playcount',
  );
  @override
  late final GeneratedColumn<int> playcount = GeneratedColumn<int>(
    'playcount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _similarJsonMeta = const VerificationMeta(
    'similarJson',
  );
  @override
  late final GeneratedColumn<String> similarJson = GeneratedColumn<String>(
    'similar_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    artistKey,
    artistName,
    bioText,
    translatedPt,
    translatedAt,
    tagsJson,
    listeners,
    playcount,
    similarJson,
    imageUrl,
    source,
    sourceUrl,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artist_bios';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtistBio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('artist_key')) {
      context.handle(
        _artistKeyMeta,
        artistKey.isAcceptableOrUnknown(data['artist_key']!, _artistKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_artistKeyMeta);
    }
    if (data.containsKey('artist_name')) {
      context.handle(
        _artistNameMeta,
        artistName.isAcceptableOrUnknown(data['artist_name']!, _artistNameMeta),
      );
    } else if (isInserting) {
      context.missing(_artistNameMeta);
    }
    if (data.containsKey('bio_text')) {
      context.handle(
        _bioTextMeta,
        bioText.isAcceptableOrUnknown(data['bio_text']!, _bioTextMeta),
      );
    }
    if (data.containsKey('translated_pt')) {
      context.handle(
        _translatedPtMeta,
        translatedPt.isAcceptableOrUnknown(
          data['translated_pt']!,
          _translatedPtMeta,
        ),
      );
    }
    if (data.containsKey('translated_at')) {
      context.handle(
        _translatedAtMeta,
        translatedAt.isAcceptableOrUnknown(
          data['translated_at']!,
          _translatedAtMeta,
        ),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('listeners')) {
      context.handle(
        _listenersMeta,
        listeners.isAcceptableOrUnknown(data['listeners']!, _listenersMeta),
      );
    }
    if (data.containsKey('playcount')) {
      context.handle(
        _playcountMeta,
        playcount.isAcceptableOrUnknown(data['playcount']!, _playcountMeta),
      );
    }
    if (data.containsKey('similar_json')) {
      context.handle(
        _similarJsonMeta,
        similarJson.isAcceptableOrUnknown(
          data['similar_json']!,
          _similarJsonMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArtistBio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtistBio(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      artistKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_key'],
      )!,
      artistName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_name'],
      )!,
      bioText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bio_text'],
      ),
      translatedPt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translated_pt'],
      ),
      translatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}translated_at'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      listeners: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listeners'],
      ),
      playcount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playcount'],
      ),
      similarJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}similar_json'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ArtistBiosTable createAlias(String alias) {
    return $ArtistBiosTable(attachedDatabase, alias);
  }
}

class ArtistBio extends DataClass implements Insertable<ArtistBio> {
  final int id;
  final String artistKey;
  final String artistName;
  final String? bioText;
  final String? translatedPt;
  final DateTime? translatedAt;
  final String tagsJson;
  final int? listeners;
  final int? playcount;
  final String similarJson;
  final String? imageUrl;
  final String? source;
  final String? sourceUrl;
  final DateTime fetchedAt;
  const ArtistBio({
    required this.id,
    required this.artistKey,
    required this.artistName,
    this.bioText,
    this.translatedPt,
    this.translatedAt,
    required this.tagsJson,
    this.listeners,
    this.playcount,
    required this.similarJson,
    this.imageUrl,
    this.source,
    this.sourceUrl,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['artist_key'] = Variable<String>(artistKey);
    map['artist_name'] = Variable<String>(artistName);
    if (!nullToAbsent || bioText != null) {
      map['bio_text'] = Variable<String>(bioText);
    }
    if (!nullToAbsent || translatedPt != null) {
      map['translated_pt'] = Variable<String>(translatedPt);
    }
    if (!nullToAbsent || translatedAt != null) {
      map['translated_at'] = Variable<DateTime>(translatedAt);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || listeners != null) {
      map['listeners'] = Variable<int>(listeners);
    }
    if (!nullToAbsent || playcount != null) {
      map['playcount'] = Variable<int>(playcount);
    }
    map['similar_json'] = Variable<String>(similarJson);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ArtistBiosCompanion toCompanion(bool nullToAbsent) {
    return ArtistBiosCompanion(
      id: Value(id),
      artistKey: Value(artistKey),
      artistName: Value(artistName),
      bioText: bioText == null && nullToAbsent
          ? const Value.absent()
          : Value(bioText),
      translatedPt: translatedPt == null && nullToAbsent
          ? const Value.absent()
          : Value(translatedPt),
      translatedAt: translatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(translatedAt),
      tagsJson: Value(tagsJson),
      listeners: listeners == null && nullToAbsent
          ? const Value.absent()
          : Value(listeners),
      playcount: playcount == null && nullToAbsent
          ? const Value.absent()
          : Value(playcount),
      similarJson: Value(similarJson),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ArtistBio.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtistBio(
      id: serializer.fromJson<int>(json['id']),
      artistKey: serializer.fromJson<String>(json['artistKey']),
      artistName: serializer.fromJson<String>(json['artistName']),
      bioText: serializer.fromJson<String?>(json['bioText']),
      translatedPt: serializer.fromJson<String?>(json['translatedPt']),
      translatedAt: serializer.fromJson<DateTime?>(json['translatedAt']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      listeners: serializer.fromJson<int?>(json['listeners']),
      playcount: serializer.fromJson<int?>(json['playcount']),
      similarJson: serializer.fromJson<String>(json['similarJson']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      source: serializer.fromJson<String?>(json['source']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'artistKey': serializer.toJson<String>(artistKey),
      'artistName': serializer.toJson<String>(artistName),
      'bioText': serializer.toJson<String?>(bioText),
      'translatedPt': serializer.toJson<String?>(translatedPt),
      'translatedAt': serializer.toJson<DateTime?>(translatedAt),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'listeners': serializer.toJson<int?>(listeners),
      'playcount': serializer.toJson<int?>(playcount),
      'similarJson': serializer.toJson<String>(similarJson),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'source': serializer.toJson<String?>(source),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ArtistBio copyWith({
    int? id,
    String? artistKey,
    String? artistName,
    Value<String?> bioText = const Value.absent(),
    Value<String?> translatedPt = const Value.absent(),
    Value<DateTime?> translatedAt = const Value.absent(),
    String? tagsJson,
    Value<int?> listeners = const Value.absent(),
    Value<int?> playcount = const Value.absent(),
    String? similarJson,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    DateTime? fetchedAt,
  }) => ArtistBio(
    id: id ?? this.id,
    artistKey: artistKey ?? this.artistKey,
    artistName: artistName ?? this.artistName,
    bioText: bioText.present ? bioText.value : this.bioText,
    translatedPt: translatedPt.present ? translatedPt.value : this.translatedPt,
    translatedAt: translatedAt.present ? translatedAt.value : this.translatedAt,
    tagsJson: tagsJson ?? this.tagsJson,
    listeners: listeners.present ? listeners.value : this.listeners,
    playcount: playcount.present ? playcount.value : this.playcount,
    similarJson: similarJson ?? this.similarJson,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    source: source.present ? source.value : this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  ArtistBio copyWithCompanion(ArtistBiosCompanion data) {
    return ArtistBio(
      id: data.id.present ? data.id.value : this.id,
      artistKey: data.artistKey.present ? data.artistKey.value : this.artistKey,
      artistName: data.artistName.present
          ? data.artistName.value
          : this.artistName,
      bioText: data.bioText.present ? data.bioText.value : this.bioText,
      translatedPt: data.translatedPt.present
          ? data.translatedPt.value
          : this.translatedPt,
      translatedAt: data.translatedAt.present
          ? data.translatedAt.value
          : this.translatedAt,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      listeners: data.listeners.present ? data.listeners.value : this.listeners,
      playcount: data.playcount.present ? data.playcount.value : this.playcount,
      similarJson: data.similarJson.present
          ? data.similarJson.value
          : this.similarJson,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtistBio(')
          ..write('id: $id, ')
          ..write('artistKey: $artistKey, ')
          ..write('artistName: $artistName, ')
          ..write('bioText: $bioText, ')
          ..write('translatedPt: $translatedPt, ')
          ..write('translatedAt: $translatedAt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('listeners: $listeners, ')
          ..write('playcount: $playcount, ')
          ..write('similarJson: $similarJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    artistKey,
    artistName,
    bioText,
    translatedPt,
    translatedAt,
    tagsJson,
    listeners,
    playcount,
    similarJson,
    imageUrl,
    source,
    sourceUrl,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtistBio &&
          other.id == this.id &&
          other.artistKey == this.artistKey &&
          other.artistName == this.artistName &&
          other.bioText == this.bioText &&
          other.translatedPt == this.translatedPt &&
          other.translatedAt == this.translatedAt &&
          other.tagsJson == this.tagsJson &&
          other.listeners == this.listeners &&
          other.playcount == this.playcount &&
          other.similarJson == this.similarJson &&
          other.imageUrl == this.imageUrl &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.fetchedAt == this.fetchedAt);
}

class ArtistBiosCompanion extends UpdateCompanion<ArtistBio> {
  final Value<int> id;
  final Value<String> artistKey;
  final Value<String> artistName;
  final Value<String?> bioText;
  final Value<String?> translatedPt;
  final Value<DateTime?> translatedAt;
  final Value<String> tagsJson;
  final Value<int?> listeners;
  final Value<int?> playcount;
  final Value<String> similarJson;
  final Value<String?> imageUrl;
  final Value<String?> source;
  final Value<String?> sourceUrl;
  final Value<DateTime> fetchedAt;
  const ArtistBiosCompanion({
    this.id = const Value.absent(),
    this.artistKey = const Value.absent(),
    this.artistName = const Value.absent(),
    this.bioText = const Value.absent(),
    this.translatedPt = const Value.absent(),
    this.translatedAt = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.listeners = const Value.absent(),
    this.playcount = const Value.absent(),
    this.similarJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  ArtistBiosCompanion.insert({
    this.id = const Value.absent(),
    required String artistKey,
    required String artistName,
    this.bioText = const Value.absent(),
    this.translatedPt = const Value.absent(),
    this.translatedAt = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.listeners = const Value.absent(),
    this.playcount = const Value.absent(),
    this.similarJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  }) : artistKey = Value(artistKey),
       artistName = Value(artistName);
  static Insertable<ArtistBio> custom({
    Expression<int>? id,
    Expression<String>? artistKey,
    Expression<String>? artistName,
    Expression<String>? bioText,
    Expression<String>? translatedPt,
    Expression<DateTime>? translatedAt,
    Expression<String>? tagsJson,
    Expression<int>? listeners,
    Expression<int>? playcount,
    Expression<String>? similarJson,
    Expression<String>? imageUrl,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (artistKey != null) 'artist_key': artistKey,
      if (artistName != null) 'artist_name': artistName,
      if (bioText != null) 'bio_text': bioText,
      if (translatedPt != null) 'translated_pt': translatedPt,
      if (translatedAt != null) 'translated_at': translatedAt,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (listeners != null) 'listeners': listeners,
      if (playcount != null) 'playcount': playcount,
      if (similarJson != null) 'similar_json': similarJson,
      if (imageUrl != null) 'image_url': imageUrl,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  ArtistBiosCompanion copyWith({
    Value<int>? id,
    Value<String>? artistKey,
    Value<String>? artistName,
    Value<String?>? bioText,
    Value<String?>? translatedPt,
    Value<DateTime?>? translatedAt,
    Value<String>? tagsJson,
    Value<int?>? listeners,
    Value<int?>? playcount,
    Value<String>? similarJson,
    Value<String?>? imageUrl,
    Value<String?>? source,
    Value<String?>? sourceUrl,
    Value<DateTime>? fetchedAt,
  }) {
    return ArtistBiosCompanion(
      id: id ?? this.id,
      artistKey: artistKey ?? this.artistKey,
      artistName: artistName ?? this.artistName,
      bioText: bioText ?? this.bioText,
      translatedPt: translatedPt ?? this.translatedPt,
      translatedAt: translatedAt ?? this.translatedAt,
      tagsJson: tagsJson ?? this.tagsJson,
      listeners: listeners ?? this.listeners,
      playcount: playcount ?? this.playcount,
      similarJson: similarJson ?? this.similarJson,
      imageUrl: imageUrl ?? this.imageUrl,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (artistKey.present) {
      map['artist_key'] = Variable<String>(artistKey.value);
    }
    if (artistName.present) {
      map['artist_name'] = Variable<String>(artistName.value);
    }
    if (bioText.present) {
      map['bio_text'] = Variable<String>(bioText.value);
    }
    if (translatedPt.present) {
      map['translated_pt'] = Variable<String>(translatedPt.value);
    }
    if (translatedAt.present) {
      map['translated_at'] = Variable<DateTime>(translatedAt.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (listeners.present) {
      map['listeners'] = Variable<int>(listeners.value);
    }
    if (playcount.present) {
      map['playcount'] = Variable<int>(playcount.value);
    }
    if (similarJson.present) {
      map['similar_json'] = Variable<String>(similarJson.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistBiosCompanion(')
          ..write('id: $id, ')
          ..write('artistKey: $artistKey, ')
          ..write('artistName: $artistName, ')
          ..write('bioText: $bioText, ')
          ..write('translatedPt: $translatedPt, ')
          ..write('translatedAt: $translatedAt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('listeners: $listeners, ')
          ..write('playcount: $playcount, ')
          ..write('similarJson: $similarJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $AlbumInfosTable extends AlbumInfos
    with TableInfo<$AlbumInfosTable, AlbumInfo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumInfosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _albumKeyMeta = const VerificationMeta(
    'albumKey',
  );
  @override
  late final GeneratedColumn<String> albumKey = GeneratedColumn<String>(
    'album_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _artistNameMeta = const VerificationMeta(
    'artistName',
  );
  @override
  late final GeneratedColumn<String> artistName = GeneratedColumn<String>(
    'artist_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumNameMeta = const VerificationMeta(
    'albumName',
  );
  @override
  late final GeneratedColumn<String> albumName = GeneratedColumn<String>(
    'album_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translatedPtMeta = const VerificationMeta(
    'translatedPt',
  );
  @override
  late final GeneratedColumn<String> translatedPt = GeneratedColumn<String>(
    'translated_pt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _translatedAtMeta = const VerificationMeta(
    'translatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> translatedAt = GeneratedColumn<DateTime>(
    'translated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsJsonMeta = const VerificationMeta(
    'tagsJson',
  );
  @override
  late final GeneratedColumn<String> tagsJson = GeneratedColumn<String>(
    'tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _listenersMeta = const VerificationMeta(
    'listeners',
  );
  @override
  late final GeneratedColumn<int> listeners = GeneratedColumn<int>(
    'listeners',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playcountMeta = const VerificationMeta(
    'playcount',
  );
  @override
  late final GeneratedColumn<int> playcount = GeneratedColumn<int>(
    'playcount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceUrlMeta = const VerificationMeta(
    'sourceUrl',
  );
  @override
  late final GeneratedColumn<String> sourceUrl = GeneratedColumn<String>(
    'source_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    albumKey,
    artistName,
    albumName,
    summary,
    translatedPt,
    translatedAt,
    tagsJson,
    listeners,
    playcount,
    source,
    sourceUrl,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'album_infos';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlbumInfo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('album_key')) {
      context.handle(
        _albumKeyMeta,
        albumKey.isAcceptableOrUnknown(data['album_key']!, _albumKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_albumKeyMeta);
    }
    if (data.containsKey('artist_name')) {
      context.handle(
        _artistNameMeta,
        artistName.isAcceptableOrUnknown(data['artist_name']!, _artistNameMeta),
      );
    } else if (isInserting) {
      context.missing(_artistNameMeta);
    }
    if (data.containsKey('album_name')) {
      context.handle(
        _albumNameMeta,
        albumName.isAcceptableOrUnknown(data['album_name']!, _albumNameMeta),
      );
    } else if (isInserting) {
      context.missing(_albumNameMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    }
    if (data.containsKey('translated_pt')) {
      context.handle(
        _translatedPtMeta,
        translatedPt.isAcceptableOrUnknown(
          data['translated_pt']!,
          _translatedPtMeta,
        ),
      );
    }
    if (data.containsKey('translated_at')) {
      context.handle(
        _translatedAtMeta,
        translatedAt.isAcceptableOrUnknown(
          data['translated_at']!,
          _translatedAtMeta,
        ),
      );
    }
    if (data.containsKey('tags_json')) {
      context.handle(
        _tagsJsonMeta,
        tagsJson.isAcceptableOrUnknown(data['tags_json']!, _tagsJsonMeta),
      );
    }
    if (data.containsKey('listeners')) {
      context.handle(
        _listenersMeta,
        listeners.isAcceptableOrUnknown(data['listeners']!, _listenersMeta),
      );
    }
    if (data.containsKey('playcount')) {
      context.handle(
        _playcountMeta,
        playcount.isAcceptableOrUnknown(data['playcount']!, _playcountMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('source_url')) {
      context.handle(
        _sourceUrlMeta,
        sourceUrl.isAcceptableOrUnknown(data['source_url']!, _sourceUrlMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlbumInfo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumInfo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      albumKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_key'],
      )!,
      artistName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_name'],
      )!,
      albumName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_name'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      ),
      translatedPt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translated_pt'],
      ),
      translatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}translated_at'],
      ),
      tagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags_json'],
      )!,
      listeners: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listeners'],
      ),
      playcount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playcount'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      ),
      sourceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_url'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $AlbumInfosTable createAlias(String alias) {
    return $AlbumInfosTable(attachedDatabase, alias);
  }
}

class AlbumInfo extends DataClass implements Insertable<AlbumInfo> {
  final int id;
  final String albumKey;
  final String artistName;
  final String albumName;
  final String? summary;
  final String? translatedPt;
  final DateTime? translatedAt;
  final String tagsJson;
  final int? listeners;
  final int? playcount;
  final String? source;
  final String? sourceUrl;
  final DateTime fetchedAt;
  const AlbumInfo({
    required this.id,
    required this.albumKey,
    required this.artistName,
    required this.albumName,
    this.summary,
    this.translatedPt,
    this.translatedAt,
    required this.tagsJson,
    this.listeners,
    this.playcount,
    this.source,
    this.sourceUrl,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['album_key'] = Variable<String>(albumKey);
    map['artist_name'] = Variable<String>(artistName);
    map['album_name'] = Variable<String>(albumName);
    if (!nullToAbsent || summary != null) {
      map['summary'] = Variable<String>(summary);
    }
    if (!nullToAbsent || translatedPt != null) {
      map['translated_pt'] = Variable<String>(translatedPt);
    }
    if (!nullToAbsent || translatedAt != null) {
      map['translated_at'] = Variable<DateTime>(translatedAt);
    }
    map['tags_json'] = Variable<String>(tagsJson);
    if (!nullToAbsent || listeners != null) {
      map['listeners'] = Variable<int>(listeners);
    }
    if (!nullToAbsent || playcount != null) {
      map['playcount'] = Variable<int>(playcount);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || sourceUrl != null) {
      map['source_url'] = Variable<String>(sourceUrl);
    }
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  AlbumInfosCompanion toCompanion(bool nullToAbsent) {
    return AlbumInfosCompanion(
      id: Value(id),
      albumKey: Value(albumKey),
      artistName: Value(artistName),
      albumName: Value(albumName),
      summary: summary == null && nullToAbsent
          ? const Value.absent()
          : Value(summary),
      translatedPt: translatedPt == null && nullToAbsent
          ? const Value.absent()
          : Value(translatedPt),
      translatedAt: translatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(translatedAt),
      tagsJson: Value(tagsJson),
      listeners: listeners == null && nullToAbsent
          ? const Value.absent()
          : Value(listeners),
      playcount: playcount == null && nullToAbsent
          ? const Value.absent()
          : Value(playcount),
      source: source == null && nullToAbsent
          ? const Value.absent()
          : Value(source),
      sourceUrl: sourceUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceUrl),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AlbumInfo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumInfo(
      id: serializer.fromJson<int>(json['id']),
      albumKey: serializer.fromJson<String>(json['albumKey']),
      artistName: serializer.fromJson<String>(json['artistName']),
      albumName: serializer.fromJson<String>(json['albumName']),
      summary: serializer.fromJson<String?>(json['summary']),
      translatedPt: serializer.fromJson<String?>(json['translatedPt']),
      translatedAt: serializer.fromJson<DateTime?>(json['translatedAt']),
      tagsJson: serializer.fromJson<String>(json['tagsJson']),
      listeners: serializer.fromJson<int?>(json['listeners']),
      playcount: serializer.fromJson<int?>(json['playcount']),
      source: serializer.fromJson<String?>(json['source']),
      sourceUrl: serializer.fromJson<String?>(json['sourceUrl']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'albumKey': serializer.toJson<String>(albumKey),
      'artistName': serializer.toJson<String>(artistName),
      'albumName': serializer.toJson<String>(albumName),
      'summary': serializer.toJson<String?>(summary),
      'translatedPt': serializer.toJson<String?>(translatedPt),
      'translatedAt': serializer.toJson<DateTime?>(translatedAt),
      'tagsJson': serializer.toJson<String>(tagsJson),
      'listeners': serializer.toJson<int?>(listeners),
      'playcount': serializer.toJson<int?>(playcount),
      'source': serializer.toJson<String?>(source),
      'sourceUrl': serializer.toJson<String?>(sourceUrl),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AlbumInfo copyWith({
    int? id,
    String? albumKey,
    String? artistName,
    String? albumName,
    Value<String?> summary = const Value.absent(),
    Value<String?> translatedPt = const Value.absent(),
    Value<DateTime?> translatedAt = const Value.absent(),
    String? tagsJson,
    Value<int?> listeners = const Value.absent(),
    Value<int?> playcount = const Value.absent(),
    Value<String?> source = const Value.absent(),
    Value<String?> sourceUrl = const Value.absent(),
    DateTime? fetchedAt,
  }) => AlbumInfo(
    id: id ?? this.id,
    albumKey: albumKey ?? this.albumKey,
    artistName: artistName ?? this.artistName,
    albumName: albumName ?? this.albumName,
    summary: summary.present ? summary.value : this.summary,
    translatedPt: translatedPt.present ? translatedPt.value : this.translatedPt,
    translatedAt: translatedAt.present ? translatedAt.value : this.translatedAt,
    tagsJson: tagsJson ?? this.tagsJson,
    listeners: listeners.present ? listeners.value : this.listeners,
    playcount: playcount.present ? playcount.value : this.playcount,
    source: source.present ? source.value : this.source,
    sourceUrl: sourceUrl.present ? sourceUrl.value : this.sourceUrl,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AlbumInfo copyWithCompanion(AlbumInfosCompanion data) {
    return AlbumInfo(
      id: data.id.present ? data.id.value : this.id,
      albumKey: data.albumKey.present ? data.albumKey.value : this.albumKey,
      artistName: data.artistName.present
          ? data.artistName.value
          : this.artistName,
      albumName: data.albumName.present ? data.albumName.value : this.albumName,
      summary: data.summary.present ? data.summary.value : this.summary,
      translatedPt: data.translatedPt.present
          ? data.translatedPt.value
          : this.translatedPt,
      translatedAt: data.translatedAt.present
          ? data.translatedAt.value
          : this.translatedAt,
      tagsJson: data.tagsJson.present ? data.tagsJson.value : this.tagsJson,
      listeners: data.listeners.present ? data.listeners.value : this.listeners,
      playcount: data.playcount.present ? data.playcount.value : this.playcount,
      source: data.source.present ? data.source.value : this.source,
      sourceUrl: data.sourceUrl.present ? data.sourceUrl.value : this.sourceUrl,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumInfo(')
          ..write('id: $id, ')
          ..write('albumKey: $albumKey, ')
          ..write('artistName: $artistName, ')
          ..write('albumName: $albumName, ')
          ..write('summary: $summary, ')
          ..write('translatedPt: $translatedPt, ')
          ..write('translatedAt: $translatedAt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('listeners: $listeners, ')
          ..write('playcount: $playcount, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    albumKey,
    artistName,
    albumName,
    summary,
    translatedPt,
    translatedAt,
    tagsJson,
    listeners,
    playcount,
    source,
    sourceUrl,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumInfo &&
          other.id == this.id &&
          other.albumKey == this.albumKey &&
          other.artistName == this.artistName &&
          other.albumName == this.albumName &&
          other.summary == this.summary &&
          other.translatedPt == this.translatedPt &&
          other.translatedAt == this.translatedAt &&
          other.tagsJson == this.tagsJson &&
          other.listeners == this.listeners &&
          other.playcount == this.playcount &&
          other.source == this.source &&
          other.sourceUrl == this.sourceUrl &&
          other.fetchedAt == this.fetchedAt);
}

class AlbumInfosCompanion extends UpdateCompanion<AlbumInfo> {
  final Value<int> id;
  final Value<String> albumKey;
  final Value<String> artistName;
  final Value<String> albumName;
  final Value<String?> summary;
  final Value<String?> translatedPt;
  final Value<DateTime?> translatedAt;
  final Value<String> tagsJson;
  final Value<int?> listeners;
  final Value<int?> playcount;
  final Value<String?> source;
  final Value<String?> sourceUrl;
  final Value<DateTime> fetchedAt;
  const AlbumInfosCompanion({
    this.id = const Value.absent(),
    this.albumKey = const Value.absent(),
    this.artistName = const Value.absent(),
    this.albumName = const Value.absent(),
    this.summary = const Value.absent(),
    this.translatedPt = const Value.absent(),
    this.translatedAt = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.listeners = const Value.absent(),
    this.playcount = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  AlbumInfosCompanion.insert({
    this.id = const Value.absent(),
    required String albumKey,
    required String artistName,
    required String albumName,
    this.summary = const Value.absent(),
    this.translatedPt = const Value.absent(),
    this.translatedAt = const Value.absent(),
    this.tagsJson = const Value.absent(),
    this.listeners = const Value.absent(),
    this.playcount = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceUrl = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  }) : albumKey = Value(albumKey),
       artistName = Value(artistName),
       albumName = Value(albumName);
  static Insertable<AlbumInfo> custom({
    Expression<int>? id,
    Expression<String>? albumKey,
    Expression<String>? artistName,
    Expression<String>? albumName,
    Expression<String>? summary,
    Expression<String>? translatedPt,
    Expression<DateTime>? translatedAt,
    Expression<String>? tagsJson,
    Expression<int>? listeners,
    Expression<int>? playcount,
    Expression<String>? source,
    Expression<String>? sourceUrl,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (albumKey != null) 'album_key': albumKey,
      if (artistName != null) 'artist_name': artistName,
      if (albumName != null) 'album_name': albumName,
      if (summary != null) 'summary': summary,
      if (translatedPt != null) 'translated_pt': translatedPt,
      if (translatedAt != null) 'translated_at': translatedAt,
      if (tagsJson != null) 'tags_json': tagsJson,
      if (listeners != null) 'listeners': listeners,
      if (playcount != null) 'playcount': playcount,
      if (source != null) 'source': source,
      if (sourceUrl != null) 'source_url': sourceUrl,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  AlbumInfosCompanion copyWith({
    Value<int>? id,
    Value<String>? albumKey,
    Value<String>? artistName,
    Value<String>? albumName,
    Value<String?>? summary,
    Value<String?>? translatedPt,
    Value<DateTime?>? translatedAt,
    Value<String>? tagsJson,
    Value<int?>? listeners,
    Value<int?>? playcount,
    Value<String?>? source,
    Value<String?>? sourceUrl,
    Value<DateTime>? fetchedAt,
  }) {
    return AlbumInfosCompanion(
      id: id ?? this.id,
      albumKey: albumKey ?? this.albumKey,
      artistName: artistName ?? this.artistName,
      albumName: albumName ?? this.albumName,
      summary: summary ?? this.summary,
      translatedPt: translatedPt ?? this.translatedPt,
      translatedAt: translatedAt ?? this.translatedAt,
      tagsJson: tagsJson ?? this.tagsJson,
      listeners: listeners ?? this.listeners,
      playcount: playcount ?? this.playcount,
      source: source ?? this.source,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (albumKey.present) {
      map['album_key'] = Variable<String>(albumKey.value);
    }
    if (artistName.present) {
      map['artist_name'] = Variable<String>(artistName.value);
    }
    if (albumName.present) {
      map['album_name'] = Variable<String>(albumName.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (translatedPt.present) {
      map['translated_pt'] = Variable<String>(translatedPt.value);
    }
    if (translatedAt.present) {
      map['translated_at'] = Variable<DateTime>(translatedAt.value);
    }
    if (tagsJson.present) {
      map['tags_json'] = Variable<String>(tagsJson.value);
    }
    if (listeners.present) {
      map['listeners'] = Variable<int>(listeners.value);
    }
    if (playcount.present) {
      map['playcount'] = Variable<int>(playcount.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceUrl.present) {
      map['source_url'] = Variable<String>(sourceUrl.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumInfosCompanion(')
          ..write('id: $id, ')
          ..write('albumKey: $albumKey, ')
          ..write('artistName: $artistName, ')
          ..write('albumName: $albumName, ')
          ..write('summary: $summary, ')
          ..write('translatedPt: $translatedPt, ')
          ..write('translatedAt: $translatedAt, ')
          ..write('tagsJson: $tagsJson, ')
          ..write('listeners: $listeners, ')
          ..write('playcount: $playcount, ')
          ..write('source: $source, ')
          ..write('sourceUrl: $sourceUrl, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $ScrobbleQueueTable extends ScrobbleQueue
    with TableInfo<$ScrobbleQueueTable, ScrobbleQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScrobbleQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumMeta = const VerificationMeta('album');
  @override
  late final GeneratedColumn<String> album = GeneratedColumn<String>(
    'album',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecMeta = const VerificationMeta(
    'durationSec',
  );
  @override
  late final GeneratedColumn<int> durationSec = GeneratedColumn<int>(
    'duration_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampSecMeta = const VerificationMeta(
    'timestampSec',
  );
  @override
  late final GeneratedColumn<int> timestampSec = GeneratedColumn<int>(
    'timestamp_sec',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    artist,
    title,
    album,
    durationSec,
    timestampSec,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scrobble_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScrobbleQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('album')) {
      context.handle(
        _albumMeta,
        album.isAcceptableOrUnknown(data['album']!, _albumMeta),
      );
    } else if (isInserting) {
      context.missing(_albumMeta);
    }
    if (data.containsKey('duration_sec')) {
      context.handle(
        _durationSecMeta,
        durationSec.isAcceptableOrUnknown(
          data['duration_sec']!,
          _durationSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecMeta);
    }
    if (data.containsKey('timestamp_sec')) {
      context.handle(
        _timestampSecMeta,
        timestampSec.isAcceptableOrUnknown(
          data['timestamp_sec']!,
          _timestampSecMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timestampSecMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {artist, title, timestampSec},
  ];
  @override
  ScrobbleQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScrobbleQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      album: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album'],
      )!,
      durationSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_sec'],
      )!,
      timestampSec: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timestamp_sec'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ScrobbleQueueTable createAlias(String alias) {
    return $ScrobbleQueueTable(attachedDatabase, alias);
  }
}

class ScrobbleQueueData extends DataClass
    implements Insertable<ScrobbleQueueData> {
  final int id;
  final String artist;
  final String title;
  final String album;
  final int durationSec;
  final int timestampSec;
  final DateTime createdAt;
  const ScrobbleQueueData({
    required this.id,
    required this.artist,
    required this.title,
    required this.album,
    required this.durationSec,
    required this.timestampSec,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['artist'] = Variable<String>(artist);
    map['title'] = Variable<String>(title);
    map['album'] = Variable<String>(album);
    map['duration_sec'] = Variable<int>(durationSec);
    map['timestamp_sec'] = Variable<int>(timestampSec);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ScrobbleQueueCompanion toCompanion(bool nullToAbsent) {
    return ScrobbleQueueCompanion(
      id: Value(id),
      artist: Value(artist),
      title: Value(title),
      album: Value(album),
      durationSec: Value(durationSec),
      timestampSec: Value(timestampSec),
      createdAt: Value(createdAt),
    );
  }

  factory ScrobbleQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScrobbleQueueData(
      id: serializer.fromJson<int>(json['id']),
      artist: serializer.fromJson<String>(json['artist']),
      title: serializer.fromJson<String>(json['title']),
      album: serializer.fromJson<String>(json['album']),
      durationSec: serializer.fromJson<int>(json['durationSec']),
      timestampSec: serializer.fromJson<int>(json['timestampSec']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'artist': serializer.toJson<String>(artist),
      'title': serializer.toJson<String>(title),
      'album': serializer.toJson<String>(album),
      'durationSec': serializer.toJson<int>(durationSec),
      'timestampSec': serializer.toJson<int>(timestampSec),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ScrobbleQueueData copyWith({
    int? id,
    String? artist,
    String? title,
    String? album,
    int? durationSec,
    int? timestampSec,
    DateTime? createdAt,
  }) => ScrobbleQueueData(
    id: id ?? this.id,
    artist: artist ?? this.artist,
    title: title ?? this.title,
    album: album ?? this.album,
    durationSec: durationSec ?? this.durationSec,
    timestampSec: timestampSec ?? this.timestampSec,
    createdAt: createdAt ?? this.createdAt,
  );
  ScrobbleQueueData copyWithCompanion(ScrobbleQueueCompanion data) {
    return ScrobbleQueueData(
      id: data.id.present ? data.id.value : this.id,
      artist: data.artist.present ? data.artist.value : this.artist,
      title: data.title.present ? data.title.value : this.title,
      album: data.album.present ? data.album.value : this.album,
      durationSec: data.durationSec.present
          ? data.durationSec.value
          : this.durationSec,
      timestampSec: data.timestampSec.present
          ? data.timestampSec.value
          : this.timestampSec,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScrobbleQueueData(')
          ..write('id: $id, ')
          ..write('artist: $artist, ')
          ..write('title: $title, ')
          ..write('album: $album, ')
          ..write('durationSec: $durationSec, ')
          ..write('timestampSec: $timestampSec, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    artist,
    title,
    album,
    durationSec,
    timestampSec,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScrobbleQueueData &&
          other.id == this.id &&
          other.artist == this.artist &&
          other.title == this.title &&
          other.album == this.album &&
          other.durationSec == this.durationSec &&
          other.timestampSec == this.timestampSec &&
          other.createdAt == this.createdAt);
}

class ScrobbleQueueCompanion extends UpdateCompanion<ScrobbleQueueData> {
  final Value<int> id;
  final Value<String> artist;
  final Value<String> title;
  final Value<String> album;
  final Value<int> durationSec;
  final Value<int> timestampSec;
  final Value<DateTime> createdAt;
  const ScrobbleQueueCompanion({
    this.id = const Value.absent(),
    this.artist = const Value.absent(),
    this.title = const Value.absent(),
    this.album = const Value.absent(),
    this.durationSec = const Value.absent(),
    this.timestampSec = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ScrobbleQueueCompanion.insert({
    this.id = const Value.absent(),
    required String artist,
    required String title,
    required String album,
    required int durationSec,
    required int timestampSec,
    this.createdAt = const Value.absent(),
  }) : artist = Value(artist),
       title = Value(title),
       album = Value(album),
       durationSec = Value(durationSec),
       timestampSec = Value(timestampSec);
  static Insertable<ScrobbleQueueData> custom({
    Expression<int>? id,
    Expression<String>? artist,
    Expression<String>? title,
    Expression<String>? album,
    Expression<int>? durationSec,
    Expression<int>? timestampSec,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (artist != null) 'artist': artist,
      if (title != null) 'title': title,
      if (album != null) 'album': album,
      if (durationSec != null) 'duration_sec': durationSec,
      if (timestampSec != null) 'timestamp_sec': timestampSec,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ScrobbleQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? artist,
    Value<String>? title,
    Value<String>? album,
    Value<int>? durationSec,
    Value<int>? timestampSec,
    Value<DateTime>? createdAt,
  }) {
    return ScrobbleQueueCompanion(
      id: id ?? this.id,
      artist: artist ?? this.artist,
      title: title ?? this.title,
      album: album ?? this.album,
      durationSec: durationSec ?? this.durationSec,
      timestampSec: timestampSec ?? this.timestampSec,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (album.present) {
      map['album'] = Variable<String>(album.value);
    }
    if (durationSec.present) {
      map['duration_sec'] = Variable<int>(durationSec.value);
    }
    if (timestampSec.present) {
      map['timestamp_sec'] = Variable<int>(timestampSec.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScrobbleQueueCompanion(')
          ..write('id: $id, ')
          ..write('artist: $artist, ')
          ..write('title: $title, ')
          ..write('album: $album, ')
          ..write('durationSec: $durationSec, ')
          ..write('timestampSec: $timestampSec, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExploreCacheTable extends ExploreCache
    with TableInfo<$ExploreCacheTable, ExploreCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExploreCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, cacheKey, payloadJson, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'explore_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExploreCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExploreCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExploreCacheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $ExploreCacheTable createAlias(String alias) {
    return $ExploreCacheTable(attachedDatabase, alias);
  }
}

class ExploreCacheData extends DataClass
    implements Insertable<ExploreCacheData> {
  final int id;
  final String cacheKey;
  final String payloadJson;
  final DateTime fetchedAt;
  const ExploreCacheData({
    required this.id,
    required this.cacheKey,
    required this.payloadJson,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload_json'] = Variable<String>(payloadJson);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  ExploreCacheCompanion toCompanion(bool nullToAbsent) {
    return ExploreCacheCompanion(
      id: Value(id),
      cacheKey: Value(cacheKey),
      payloadJson: Value(payloadJson),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory ExploreCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExploreCacheData(
      id: serializer.fromJson<int>(json['id']),
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  ExploreCacheData copyWith({
    int? id,
    String? cacheKey,
    String? payloadJson,
    DateTime? fetchedAt,
  }) => ExploreCacheData(
    id: id ?? this.id,
    cacheKey: cacheKey ?? this.cacheKey,
    payloadJson: payloadJson ?? this.payloadJson,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  ExploreCacheData copyWithCompanion(ExploreCacheCompanion data) {
    return ExploreCacheData(
      id: data.id.present ? data.id.value : this.id,
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExploreCacheData(')
          ..write('id: $id, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cacheKey, payloadJson, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExploreCacheData &&
          other.id == this.id &&
          other.cacheKey == this.cacheKey &&
          other.payloadJson == this.payloadJson &&
          other.fetchedAt == this.fetchedAt);
}

class ExploreCacheCompanion extends UpdateCompanion<ExploreCacheData> {
  final Value<int> id;
  final Value<String> cacheKey;
  final Value<String> payloadJson;
  final Value<DateTime> fetchedAt;
  const ExploreCacheCompanion({
    this.id = const Value.absent(),
    this.cacheKey = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.fetchedAt = const Value.absent(),
  });
  ExploreCacheCompanion.insert({
    this.id = const Value.absent(),
    required String cacheKey,
    required String payloadJson,
    this.fetchedAt = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       payloadJson = Value(payloadJson);
  static Insertable<ExploreCacheData> custom({
    Expression<int>? id,
    Expression<String>? cacheKey,
    Expression<String>? payloadJson,
    Expression<DateTime>? fetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
    });
  }

  ExploreCacheCompanion copyWith({
    Value<int>? id,
    Value<String>? cacheKey,
    Value<String>? payloadJson,
    Value<DateTime>? fetchedAt,
  }) {
    return ExploreCacheCompanion(
      id: id ?? this.id,
      cacheKey: cacheKey ?? this.cacheKey,
      payloadJson: payloadJson ?? this.payloadJson,
      fetchedAt: fetchedAt ?? this.fetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExploreCacheCompanion(')
          ..write('id: $id, ')
          ..write('cacheKey: $cacheKey, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }
}

class $DownloadQueueTable extends DownloadQueue
    with TableInfo<$DownloadQueueTable, DownloadQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _onlineIdMeta = const VerificationMeta(
    'onlineId',
  );
  @override
  late final GeneratedColumn<String> onlineId = GeneratedColumn<String>(
    'online_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageUrlMeta = const VerificationMeta(
    'pageUrl',
  );
  @override
  late final GeneratedColumn<String> pageUrl = GeneratedColumn<String>(
    'page_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('queued'),
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    source,
    onlineId,
    pageUrl,
    title,
    artist,
    thumbnailUrl,
    durationMs,
    status,
    progress,
    errorMessage,
    localPath,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'download_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('online_id')) {
      context.handle(
        _onlineIdMeta,
        onlineId.isAcceptableOrUnknown(data['online_id']!, _onlineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_onlineIdMeta);
    }
    if (data.containsKey('page_url')) {
      context.handle(
        _pageUrlMeta,
        pageUrl.isAcceptableOrUnknown(data['page_url']!, _pageUrlMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DownloadQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadQueueData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      onlineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}online_id'],
      )!,
      pageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}page_url'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      )!,
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DownloadQueueTable createAlias(String alias) {
    return $DownloadQueueTable(attachedDatabase, alias);
  }
}

class DownloadQueueData extends DataClass
    implements Insertable<DownloadQueueData> {
  final int id;
  final String source;
  final String onlineId;
  final String? pageUrl;
  final String title;
  final String artist;
  final String? thumbnailUrl;
  final int durationMs;

  /// Status: `queued`, `downloading`, `completed`, `failed`, `cancelled`, `waiting_wifi`.
  final String status;
  final double progress;
  final String? errorMessage;
  final String? localPath;
  final DateTime createdAt;
  const DownloadQueueData({
    required this.id,
    required this.source,
    required this.onlineId,
    this.pageUrl,
    required this.title,
    required this.artist,
    this.thumbnailUrl,
    required this.durationMs,
    required this.status,
    required this.progress,
    this.errorMessage,
    this.localPath,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source'] = Variable<String>(source);
    map['online_id'] = Variable<String>(onlineId);
    if (!nullToAbsent || pageUrl != null) {
      map['page_url'] = Variable<String>(pageUrl);
    }
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    map['duration_ms'] = Variable<int>(durationMs);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    if (!nullToAbsent || localPath != null) {
      map['local_path'] = Variable<String>(localPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DownloadQueueCompanion toCompanion(bool nullToAbsent) {
    return DownloadQueueCompanion(
      id: Value(id),
      source: Value(source),
      onlineId: Value(onlineId),
      pageUrl: pageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(pageUrl),
      title: Value(title),
      artist: Value(artist),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
      durationMs: Value(durationMs),
      status: Value(status),
      progress: Value(progress),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      localPath: localPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localPath),
      createdAt: Value(createdAt),
    );
  }

  factory DownloadQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadQueueData(
      id: serializer.fromJson<int>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      onlineId: serializer.fromJson<String>(json['onlineId']),
      pageUrl: serializer.fromJson<String?>(json['pageUrl']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      localPath: serializer.fromJson<String?>(json['localPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'source': serializer.toJson<String>(source),
      'onlineId': serializer.toJson<String>(onlineId),
      'pageUrl': serializer.toJson<String?>(pageUrl),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
      'durationMs': serializer.toJson<int>(durationMs),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'localPath': serializer.toJson<String?>(localPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DownloadQueueData copyWith({
    int? id,
    String? source,
    String? onlineId,
    Value<String?> pageUrl = const Value.absent(),
    String? title,
    String? artist,
    Value<String?> thumbnailUrl = const Value.absent(),
    int? durationMs,
    String? status,
    double? progress,
    Value<String?> errorMessage = const Value.absent(),
    Value<String?> localPath = const Value.absent(),
    DateTime? createdAt,
  }) => DownloadQueueData(
    id: id ?? this.id,
    source: source ?? this.source,
    onlineId: onlineId ?? this.onlineId,
    pageUrl: pageUrl.present ? pageUrl.value : this.pageUrl,
    title: title ?? this.title,
    artist: artist ?? this.artist,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
    durationMs: durationMs ?? this.durationMs,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    localPath: localPath.present ? localPath.value : this.localPath,
    createdAt: createdAt ?? this.createdAt,
  );
  DownloadQueueData copyWithCompanion(DownloadQueueCompanion data) {
    return DownloadQueueData(
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      onlineId: data.onlineId.present ? data.onlineId.value : this.onlineId,
      pageUrl: data.pageUrl.present ? data.pageUrl.value : this.pageUrl,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadQueueData(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('onlineId: $onlineId, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('localPath: $localPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    source,
    onlineId,
    pageUrl,
    title,
    artist,
    thumbnailUrl,
    durationMs,
    status,
    progress,
    errorMessage,
    localPath,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadQueueData &&
          other.id == this.id &&
          other.source == this.source &&
          other.onlineId == this.onlineId &&
          other.pageUrl == this.pageUrl &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.durationMs == this.durationMs &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.errorMessage == this.errorMessage &&
          other.localPath == this.localPath &&
          other.createdAt == this.createdAt);
}

class DownloadQueueCompanion extends UpdateCompanion<DownloadQueueData> {
  final Value<int> id;
  final Value<String> source;
  final Value<String> onlineId;
  final Value<String?> pageUrl;
  final Value<String> title;
  final Value<String> artist;
  final Value<String?> thumbnailUrl;
  final Value<int> durationMs;
  final Value<String> status;
  final Value<double> progress;
  final Value<String?> errorMessage;
  final Value<String?> localPath;
  final Value<DateTime> createdAt;
  const DownloadQueueCompanion({
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.onlineId = const Value.absent(),
    this.pageUrl = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.localPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DownloadQueueCompanion.insert({
    this.id = const Value.absent(),
    required String source,
    required String onlineId,
    this.pageUrl = const Value.absent(),
    required String title,
    required String artist,
    this.thumbnailUrl = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.localPath = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : source = Value(source),
       onlineId = Value(onlineId),
       title = Value(title),
       artist = Value(artist);
  static Insertable<DownloadQueueData> custom({
    Expression<int>? id,
    Expression<String>? source,
    Expression<String>? onlineId,
    Expression<String>? pageUrl,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? thumbnailUrl,
    Expression<int>? durationMs,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<String>? errorMessage,
    Expression<String>? localPath,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (onlineId != null) 'online_id': onlineId,
      if (pageUrl != null) 'page_url': pageUrl,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (durationMs != null) 'duration_ms': durationMs,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (errorMessage != null) 'error_message': errorMessage,
      if (localPath != null) 'local_path': localPath,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DownloadQueueCompanion copyWith({
    Value<int>? id,
    Value<String>? source,
    Value<String>? onlineId,
    Value<String?>? pageUrl,
    Value<String>? title,
    Value<String>? artist,
    Value<String?>? thumbnailUrl,
    Value<int>? durationMs,
    Value<String>? status,
    Value<double>? progress,
    Value<String?>? errorMessage,
    Value<String?>? localPath,
    Value<DateTime>? createdAt,
  }) {
    return DownloadQueueCompanion(
      id: id ?? this.id,
      source: source ?? this.source,
      onlineId: onlineId ?? this.onlineId,
      pageUrl: pageUrl ?? this.pageUrl,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      durationMs: durationMs ?? this.durationMs,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      localPath: localPath ?? this.localPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (onlineId.present) {
      map['online_id'] = Variable<String>(onlineId.value);
    }
    if (pageUrl.present) {
      map['page_url'] = Variable<String>(pageUrl.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadQueueCompanion(')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('onlineId: $onlineId, ')
          ..write('pageUrl: $pageUrl, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('durationMs: $durationMs, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('localPath: $localPath, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlaylistMixConfigsTable extends PlaylistMixConfigs
    with TableInfo<$PlaylistMixConfigsTable, PlaylistMixConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistMixConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _defaultPresetMeta = const VerificationMeta(
    'defaultPreset',
  );
  @override
  late final GeneratedColumn<String> defaultPreset = GeneratedColumn<String>(
    'default_preset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('blend'),
  );
  static const VerificationMeta _defaultDurationMsMeta = const VerificationMeta(
    'defaultDurationMs',
  );
  @override
  late final GeneratedColumn<int> defaultDurationMs = GeneratedColumn<int>(
    'default_duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6000),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    playlistId,
    enabled,
    mode,
    defaultPreset,
    defaultDurationMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_mix_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistMixConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    }
    if (data.containsKey('default_preset')) {
      context.handle(
        _defaultPresetMeta,
        defaultPreset.isAcceptableOrUnknown(
          data['default_preset']!,
          _defaultPresetMeta,
        ),
      );
    }
    if (data.containsKey('default_duration_ms')) {
      context.handle(
        _defaultDurationMsMeta,
        defaultDurationMs.isAcceptableOrUnknown(
          data['default_duration_ms']!,
          _defaultDurationMsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {playlistId};
  @override
  PlaylistMixConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistMixConfig(
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      defaultPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_preset'],
      )!,
      defaultDurationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_duration_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlaylistMixConfigsTable createAlias(String alias) {
    return $PlaylistMixConfigsTable(attachedDatabase, alias);
  }
}

class PlaylistMixConfig extends DataClass
    implements Insertable<PlaylistMixConfig> {
  final int playlistId;
  final bool enabled;
  final String mode;
  final String defaultPreset;
  final int defaultDurationMs;
  final DateTime updatedAt;
  const PlaylistMixConfig({
    required this.playlistId,
    required this.enabled,
    required this.mode,
    required this.defaultPreset,
    required this.defaultDurationMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['playlist_id'] = Variable<int>(playlistId);
    map['enabled'] = Variable<bool>(enabled);
    map['mode'] = Variable<String>(mode);
    map['default_preset'] = Variable<String>(defaultPreset);
    map['default_duration_ms'] = Variable<int>(defaultDurationMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlaylistMixConfigsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistMixConfigsCompanion(
      playlistId: Value(playlistId),
      enabled: Value(enabled),
      mode: Value(mode),
      defaultPreset: Value(defaultPreset),
      defaultDurationMs: Value(defaultDurationMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlaylistMixConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistMixConfig(
      playlistId: serializer.fromJson<int>(json['playlistId']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      mode: serializer.fromJson<String>(json['mode']),
      defaultPreset: serializer.fromJson<String>(json['defaultPreset']),
      defaultDurationMs: serializer.fromJson<int>(json['defaultDurationMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'playlistId': serializer.toJson<int>(playlistId),
      'enabled': serializer.toJson<bool>(enabled),
      'mode': serializer.toJson<String>(mode),
      'defaultPreset': serializer.toJson<String>(defaultPreset),
      'defaultDurationMs': serializer.toJson<int>(defaultDurationMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlaylistMixConfig copyWith({
    int? playlistId,
    bool? enabled,
    String? mode,
    String? defaultPreset,
    int? defaultDurationMs,
    DateTime? updatedAt,
  }) => PlaylistMixConfig(
    playlistId: playlistId ?? this.playlistId,
    enabled: enabled ?? this.enabled,
    mode: mode ?? this.mode,
    defaultPreset: defaultPreset ?? this.defaultPreset,
    defaultDurationMs: defaultDurationMs ?? this.defaultDurationMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlaylistMixConfig copyWithCompanion(PlaylistMixConfigsCompanion data) {
    return PlaylistMixConfig(
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      mode: data.mode.present ? data.mode.value : this.mode,
      defaultPreset: data.defaultPreset.present
          ? data.defaultPreset.value
          : this.defaultPreset,
      defaultDurationMs: data.defaultDurationMs.present
          ? data.defaultDurationMs.value
          : this.defaultDurationMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistMixConfig(')
          ..write('playlistId: $playlistId, ')
          ..write('enabled: $enabled, ')
          ..write('mode: $mode, ')
          ..write('defaultPreset: $defaultPreset, ')
          ..write('defaultDurationMs: $defaultDurationMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    playlistId,
    enabled,
    mode,
    defaultPreset,
    defaultDurationMs,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistMixConfig &&
          other.playlistId == this.playlistId &&
          other.enabled == this.enabled &&
          other.mode == this.mode &&
          other.defaultPreset == this.defaultPreset &&
          other.defaultDurationMs == this.defaultDurationMs &&
          other.updatedAt == this.updatedAt);
}

class PlaylistMixConfigsCompanion extends UpdateCompanion<PlaylistMixConfig> {
  final Value<int> playlistId;
  final Value<bool> enabled;
  final Value<String> mode;
  final Value<String> defaultPreset;
  final Value<int> defaultDurationMs;
  final Value<DateTime> updatedAt;
  const PlaylistMixConfigsCompanion({
    this.playlistId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.mode = const Value.absent(),
    this.defaultPreset = const Value.absent(),
    this.defaultDurationMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlaylistMixConfigsCompanion.insert({
    this.playlistId = const Value.absent(),
    this.enabled = const Value.absent(),
    this.mode = const Value.absent(),
    this.defaultPreset = const Value.absent(),
    this.defaultDurationMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  static Insertable<PlaylistMixConfig> custom({
    Expression<int>? playlistId,
    Expression<bool>? enabled,
    Expression<String>? mode,
    Expression<String>? defaultPreset,
    Expression<int>? defaultDurationMs,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (playlistId != null) 'playlist_id': playlistId,
      if (enabled != null) 'enabled': enabled,
      if (mode != null) 'mode': mode,
      if (defaultPreset != null) 'default_preset': defaultPreset,
      if (defaultDurationMs != null) 'default_duration_ms': defaultDurationMs,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlaylistMixConfigsCompanion copyWith({
    Value<int>? playlistId,
    Value<bool>? enabled,
    Value<String>? mode,
    Value<String>? defaultPreset,
    Value<int>? defaultDurationMs,
    Value<DateTime>? updatedAt,
  }) {
    return PlaylistMixConfigsCompanion(
      playlistId: playlistId ?? this.playlistId,
      enabled: enabled ?? this.enabled,
      mode: mode ?? this.mode,
      defaultPreset: defaultPreset ?? this.defaultPreset,
      defaultDurationMs: defaultDurationMs ?? this.defaultDurationMs,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (defaultPreset.present) {
      map['default_preset'] = Variable<String>(defaultPreset.value);
    }
    if (defaultDurationMs.present) {
      map['default_duration_ms'] = Variable<int>(defaultDurationMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistMixConfigsCompanion(')
          ..write('playlistId: $playlistId, ')
          ..write('enabled: $enabled, ')
          ..write('mode: $mode, ')
          ..write('defaultPreset: $defaultPreset, ')
          ..write('defaultDurationMs: $defaultDurationMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PlaylistTransitionsTable extends PlaylistTransitions
    with TableInfo<$PlaylistTransitionsTable, PlaylistTransition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistTransitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<int> playlistId = GeneratedColumn<int>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES playlists (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fromTrackIdMeta = const VerificationMeta(
    'fromTrackId',
  );
  @override
  late final GeneratedColumn<int> fromTrackId = GeneratedColumn<int>(
    'from_track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _toTrackIdMeta = const VerificationMeta(
    'toTrackId',
  );
  @override
  late final GeneratedColumn<int> toTrackId = GeneratedColumn<int>(
    'to_track_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tracks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _presetMeta = const VerificationMeta('preset');
  @override
  late final GeneratedColumn<String> preset = GeneratedColumn<String>(
    'preset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('blend'),
  );
  static const VerificationMeta _volumeCurveMeta = const VerificationMeta(
    'volumeCurve',
  );
  @override
  late final GeneratedColumn<String> volumeCurve = GeneratedColumn<String>(
    'volume_curve',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('equalPower'),
  );
  static const VerificationMeta _eqModeMeta = const VerificationMeta('eqMode');
  @override
  late final GeneratedColumn<String> eqMode = GeneratedColumn<String>(
    'eq_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bassSwap'),
  );
  static const VerificationMeta _filterModeMeta = const VerificationMeta(
    'filterMode',
  );
  @override
  late final GeneratedColumn<String> filterMode = GeneratedColumn<String>(
    'filter_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(6000),
  );
  static const VerificationMeta _barsMeta = const VerificationMeta('bars');
  @override
  late final GeneratedColumn<int> bars = GeneratedColumn<int>(
    'bars',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cueOutMsMeta = const VerificationMeta(
    'cueOutMs',
  );
  @override
  late final GeneratedColumn<int> cueOutMs = GeneratedColumn<int>(
    'cue_out_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cueInMsMeta = const VerificationMeta(
    'cueInMs',
  );
  @override
  late final GeneratedColumn<int> cueInMs = GeneratedColumn<int>(
    'cue_in_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tempoMatchMeta = const VerificationMeta(
    'tempoMatch',
  );
  @override
  late final GeneratedColumn<bool> tempoMatch = GeneratedColumn<bool>(
    'tempo_match',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tempo_match" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playlistId,
    fromTrackId,
    toTrackId,
    preset,
    volumeCurve,
    eqMode,
    filterMode,
    durationMs,
    bars,
    cueOutMs,
    cueInMs,
    tempoMatch,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_transitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistTransition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('from_track_id')) {
      context.handle(
        _fromTrackIdMeta,
        fromTrackId.isAcceptableOrUnknown(
          data['from_track_id']!,
          _fromTrackIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromTrackIdMeta);
    }
    if (data.containsKey('to_track_id')) {
      context.handle(
        _toTrackIdMeta,
        toTrackId.isAcceptableOrUnknown(data['to_track_id']!, _toTrackIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toTrackIdMeta);
    }
    if (data.containsKey('preset')) {
      context.handle(
        _presetMeta,
        preset.isAcceptableOrUnknown(data['preset']!, _presetMeta),
      );
    }
    if (data.containsKey('volume_curve')) {
      context.handle(
        _volumeCurveMeta,
        volumeCurve.isAcceptableOrUnknown(
          data['volume_curve']!,
          _volumeCurveMeta,
        ),
      );
    }
    if (data.containsKey('eq_mode')) {
      context.handle(
        _eqModeMeta,
        eqMode.isAcceptableOrUnknown(data['eq_mode']!, _eqModeMeta),
      );
    }
    if (data.containsKey('filter_mode')) {
      context.handle(
        _filterModeMeta,
        filterMode.isAcceptableOrUnknown(data['filter_mode']!, _filterModeMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('bars')) {
      context.handle(
        _barsMeta,
        bars.isAcceptableOrUnknown(data['bars']!, _barsMeta),
      );
    }
    if (data.containsKey('cue_out_ms')) {
      context.handle(
        _cueOutMsMeta,
        cueOutMs.isAcceptableOrUnknown(data['cue_out_ms']!, _cueOutMsMeta),
      );
    }
    if (data.containsKey('cue_in_ms')) {
      context.handle(
        _cueInMsMeta,
        cueInMs.isAcceptableOrUnknown(data['cue_in_ms']!, _cueInMsMeta),
      );
    }
    if (data.containsKey('tempo_match')) {
      context.handle(
        _tempoMatchMeta,
        tempoMatch.isAcceptableOrUnknown(data['tempo_match']!, _tempoMatchMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {playlistId, fromTrackId, toTrackId},
  ];
  @override
  PlaylistTransition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistTransition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}playlist_id'],
      )!,
      fromTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_track_id'],
      )!,
      toTrackId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_track_id'],
      )!,
      preset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset'],
      )!,
      volumeCurve: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume_curve'],
      )!,
      eqMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eq_mode'],
      )!,
      filterMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}filter_mode'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      bars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bars'],
      ),
      cueOutMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cue_out_ms'],
      ),
      cueInMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cue_in_ms'],
      )!,
      tempoMatch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tempo_match'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlaylistTransitionsTable createAlias(String alias) {
    return $PlaylistTransitionsTable(attachedDatabase, alias);
  }
}

class PlaylistTransition extends DataClass
    implements Insertable<PlaylistTransition> {
  final int id;
  final int playlistId;
  final int fromTrackId;
  final int toTrackId;
  final String preset;
  final String volumeCurve;
  final String eqMode;
  final String filterMode;
  final int durationMs;
  final int? bars;
  final int? cueOutMs;
  final int cueInMs;
  final bool tempoMatch;
  final DateTime updatedAt;
  const PlaylistTransition({
    required this.id,
    required this.playlistId,
    required this.fromTrackId,
    required this.toTrackId,
    required this.preset,
    required this.volumeCurve,
    required this.eqMode,
    required this.filterMode,
    required this.durationMs,
    this.bars,
    this.cueOutMs,
    required this.cueInMs,
    required this.tempoMatch,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<int>(playlistId);
    map['from_track_id'] = Variable<int>(fromTrackId);
    map['to_track_id'] = Variable<int>(toTrackId);
    map['preset'] = Variable<String>(preset);
    map['volume_curve'] = Variable<String>(volumeCurve);
    map['eq_mode'] = Variable<String>(eqMode);
    map['filter_mode'] = Variable<String>(filterMode);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || bars != null) {
      map['bars'] = Variable<int>(bars);
    }
    if (!nullToAbsent || cueOutMs != null) {
      map['cue_out_ms'] = Variable<int>(cueOutMs);
    }
    map['cue_in_ms'] = Variable<int>(cueInMs);
    map['tempo_match'] = Variable<bool>(tempoMatch);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlaylistTransitionsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistTransitionsCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      fromTrackId: Value(fromTrackId),
      toTrackId: Value(toTrackId),
      preset: Value(preset),
      volumeCurve: Value(volumeCurve),
      eqMode: Value(eqMode),
      filterMode: Value(filterMode),
      durationMs: Value(durationMs),
      bars: bars == null && nullToAbsent ? const Value.absent() : Value(bars),
      cueOutMs: cueOutMs == null && nullToAbsent
          ? const Value.absent()
          : Value(cueOutMs),
      cueInMs: Value(cueInMs),
      tempoMatch: Value(tempoMatch),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlaylistTransition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistTransition(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<int>(json['playlistId']),
      fromTrackId: serializer.fromJson<int>(json['fromTrackId']),
      toTrackId: serializer.fromJson<int>(json['toTrackId']),
      preset: serializer.fromJson<String>(json['preset']),
      volumeCurve: serializer.fromJson<String>(json['volumeCurve']),
      eqMode: serializer.fromJson<String>(json['eqMode']),
      filterMode: serializer.fromJson<String>(json['filterMode']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      bars: serializer.fromJson<int?>(json['bars']),
      cueOutMs: serializer.fromJson<int?>(json['cueOutMs']),
      cueInMs: serializer.fromJson<int>(json['cueInMs']),
      tempoMatch: serializer.fromJson<bool>(json['tempoMatch']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<int>(playlistId),
      'fromTrackId': serializer.toJson<int>(fromTrackId),
      'toTrackId': serializer.toJson<int>(toTrackId),
      'preset': serializer.toJson<String>(preset),
      'volumeCurve': serializer.toJson<String>(volumeCurve),
      'eqMode': serializer.toJson<String>(eqMode),
      'filterMode': serializer.toJson<String>(filterMode),
      'durationMs': serializer.toJson<int>(durationMs),
      'bars': serializer.toJson<int?>(bars),
      'cueOutMs': serializer.toJson<int?>(cueOutMs),
      'cueInMs': serializer.toJson<int>(cueInMs),
      'tempoMatch': serializer.toJson<bool>(tempoMatch),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlaylistTransition copyWith({
    int? id,
    int? playlistId,
    int? fromTrackId,
    int? toTrackId,
    String? preset,
    String? volumeCurve,
    String? eqMode,
    String? filterMode,
    int? durationMs,
    Value<int?> bars = const Value.absent(),
    Value<int?> cueOutMs = const Value.absent(),
    int? cueInMs,
    bool? tempoMatch,
    DateTime? updatedAt,
  }) => PlaylistTransition(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    fromTrackId: fromTrackId ?? this.fromTrackId,
    toTrackId: toTrackId ?? this.toTrackId,
    preset: preset ?? this.preset,
    volumeCurve: volumeCurve ?? this.volumeCurve,
    eqMode: eqMode ?? this.eqMode,
    filterMode: filterMode ?? this.filterMode,
    durationMs: durationMs ?? this.durationMs,
    bars: bars.present ? bars.value : this.bars,
    cueOutMs: cueOutMs.present ? cueOutMs.value : this.cueOutMs,
    cueInMs: cueInMs ?? this.cueInMs,
    tempoMatch: tempoMatch ?? this.tempoMatch,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlaylistTransition copyWithCompanion(PlaylistTransitionsCompanion data) {
    return PlaylistTransition(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      fromTrackId: data.fromTrackId.present
          ? data.fromTrackId.value
          : this.fromTrackId,
      toTrackId: data.toTrackId.present ? data.toTrackId.value : this.toTrackId,
      preset: data.preset.present ? data.preset.value : this.preset,
      volumeCurve: data.volumeCurve.present
          ? data.volumeCurve.value
          : this.volumeCurve,
      eqMode: data.eqMode.present ? data.eqMode.value : this.eqMode,
      filterMode: data.filterMode.present
          ? data.filterMode.value
          : this.filterMode,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      bars: data.bars.present ? data.bars.value : this.bars,
      cueOutMs: data.cueOutMs.present ? data.cueOutMs.value : this.cueOutMs,
      cueInMs: data.cueInMs.present ? data.cueInMs.value : this.cueInMs,
      tempoMatch: data.tempoMatch.present
          ? data.tempoMatch.value
          : this.tempoMatch,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTransition(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('fromTrackId: $fromTrackId, ')
          ..write('toTrackId: $toTrackId, ')
          ..write('preset: $preset, ')
          ..write('volumeCurve: $volumeCurve, ')
          ..write('eqMode: $eqMode, ')
          ..write('filterMode: $filterMode, ')
          ..write('durationMs: $durationMs, ')
          ..write('bars: $bars, ')
          ..write('cueOutMs: $cueOutMs, ')
          ..write('cueInMs: $cueInMs, ')
          ..write('tempoMatch: $tempoMatch, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playlistId,
    fromTrackId,
    toTrackId,
    preset,
    volumeCurve,
    eqMode,
    filterMode,
    durationMs,
    bars,
    cueOutMs,
    cueInMs,
    tempoMatch,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistTransition &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.fromTrackId == this.fromTrackId &&
          other.toTrackId == this.toTrackId &&
          other.preset == this.preset &&
          other.volumeCurve == this.volumeCurve &&
          other.eqMode == this.eqMode &&
          other.filterMode == this.filterMode &&
          other.durationMs == this.durationMs &&
          other.bars == this.bars &&
          other.cueOutMs == this.cueOutMs &&
          other.cueInMs == this.cueInMs &&
          other.tempoMatch == this.tempoMatch &&
          other.updatedAt == this.updatedAt);
}

class PlaylistTransitionsCompanion extends UpdateCompanion<PlaylistTransition> {
  final Value<int> id;
  final Value<int> playlistId;
  final Value<int> fromTrackId;
  final Value<int> toTrackId;
  final Value<String> preset;
  final Value<String> volumeCurve;
  final Value<String> eqMode;
  final Value<String> filterMode;
  final Value<int> durationMs;
  final Value<int?> bars;
  final Value<int?> cueOutMs;
  final Value<int> cueInMs;
  final Value<bool> tempoMatch;
  final Value<DateTime> updatedAt;
  const PlaylistTransitionsCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.fromTrackId = const Value.absent(),
    this.toTrackId = const Value.absent(),
    this.preset = const Value.absent(),
    this.volumeCurve = const Value.absent(),
    this.eqMode = const Value.absent(),
    this.filterMode = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bars = const Value.absent(),
    this.cueOutMs = const Value.absent(),
    this.cueInMs = const Value.absent(),
    this.tempoMatch = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PlaylistTransitionsCompanion.insert({
    this.id = const Value.absent(),
    required int playlistId,
    required int fromTrackId,
    required int toTrackId,
    this.preset = const Value.absent(),
    this.volumeCurve = const Value.absent(),
    this.eqMode = const Value.absent(),
    this.filterMode = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bars = const Value.absent(),
    this.cueOutMs = const Value.absent(),
    this.cueInMs = const Value.absent(),
    this.tempoMatch = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : playlistId = Value(playlistId),
       fromTrackId = Value(fromTrackId),
       toTrackId = Value(toTrackId);
  static Insertable<PlaylistTransition> custom({
    Expression<int>? id,
    Expression<int>? playlistId,
    Expression<int>? fromTrackId,
    Expression<int>? toTrackId,
    Expression<String>? preset,
    Expression<String>? volumeCurve,
    Expression<String>? eqMode,
    Expression<String>? filterMode,
    Expression<int>? durationMs,
    Expression<int>? bars,
    Expression<int>? cueOutMs,
    Expression<int>? cueInMs,
    Expression<bool>? tempoMatch,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (fromTrackId != null) 'from_track_id': fromTrackId,
      if (toTrackId != null) 'to_track_id': toTrackId,
      if (preset != null) 'preset': preset,
      if (volumeCurve != null) 'volume_curve': volumeCurve,
      if (eqMode != null) 'eq_mode': eqMode,
      if (filterMode != null) 'filter_mode': filterMode,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bars != null) 'bars': bars,
      if (cueOutMs != null) 'cue_out_ms': cueOutMs,
      if (cueInMs != null) 'cue_in_ms': cueInMs,
      if (tempoMatch != null) 'tempo_match': tempoMatch,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PlaylistTransitionsCompanion copyWith({
    Value<int>? id,
    Value<int>? playlistId,
    Value<int>? fromTrackId,
    Value<int>? toTrackId,
    Value<String>? preset,
    Value<String>? volumeCurve,
    Value<String>? eqMode,
    Value<String>? filterMode,
    Value<int>? durationMs,
    Value<int?>? bars,
    Value<int?>? cueOutMs,
    Value<int>? cueInMs,
    Value<bool>? tempoMatch,
    Value<DateTime>? updatedAt,
  }) {
    return PlaylistTransitionsCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      fromTrackId: fromTrackId ?? this.fromTrackId,
      toTrackId: toTrackId ?? this.toTrackId,
      preset: preset ?? this.preset,
      volumeCurve: volumeCurve ?? this.volumeCurve,
      eqMode: eqMode ?? this.eqMode,
      filterMode: filterMode ?? this.filterMode,
      durationMs: durationMs ?? this.durationMs,
      bars: bars ?? this.bars,
      cueOutMs: cueOutMs ?? this.cueOutMs,
      cueInMs: cueInMs ?? this.cueInMs,
      tempoMatch: tempoMatch ?? this.tempoMatch,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<int>(playlistId.value);
    }
    if (fromTrackId.present) {
      map['from_track_id'] = Variable<int>(fromTrackId.value);
    }
    if (toTrackId.present) {
      map['to_track_id'] = Variable<int>(toTrackId.value);
    }
    if (preset.present) {
      map['preset'] = Variable<String>(preset.value);
    }
    if (volumeCurve.present) {
      map['volume_curve'] = Variable<String>(volumeCurve.value);
    }
    if (eqMode.present) {
      map['eq_mode'] = Variable<String>(eqMode.value);
    }
    if (filterMode.present) {
      map['filter_mode'] = Variable<String>(filterMode.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (bars.present) {
      map['bars'] = Variable<int>(bars.value);
    }
    if (cueOutMs.present) {
      map['cue_out_ms'] = Variable<int>(cueOutMs.value);
    }
    if (cueInMs.present) {
      map['cue_in_ms'] = Variable<int>(cueInMs.value);
    }
    if (tempoMatch.present) {
      map['tempo_match'] = Variable<bool>(tempoMatch.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistTransitionsCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('fromTrackId: $fromTrackId, ')
          ..write('toTrackId: $toTrackId, ')
          ..write('preset: $preset, ')
          ..write('volumeCurve: $volumeCurve, ')
          ..write('eqMode: $eqMode, ')
          ..write('filterMode: $filterMode, ')
          ..write('durationMs: $durationMs, ')
          ..write('bars: $bars, ')
          ..write('cueOutMs: $cueOutMs, ')
          ..write('cueInMs: $cueInMs, ')
          ..write('tempoMatch: $tempoMatch, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TracksTable tracks = $TracksTable(this);
  late final $PlaylistsTable playlists = $PlaylistsTable(this);
  late final $PlaylistTracksTable playlistTracks = $PlaylistTracksTable(this);
  late final $PlayEventsTable playEvents = $PlayEventsTable(this);
  late final $MusicFoldersTable musicFolders = $MusicFoldersTable(this);
  late final $LyricsTable lyrics = $LyricsTable(this);
  late final $ArtistBiosTable artistBios = $ArtistBiosTable(this);
  late final $AlbumInfosTable albumInfos = $AlbumInfosTable(this);
  late final $ScrobbleQueueTable scrobbleQueue = $ScrobbleQueueTable(this);
  late final $ExploreCacheTable exploreCache = $ExploreCacheTable(this);
  late final $DownloadQueueTable downloadQueue = $DownloadQueueTable(this);
  late final $PlaylistMixConfigsTable playlistMixConfigs =
      $PlaylistMixConfigsTable(this);
  late final $PlaylistTransitionsTable playlistTransitions =
      $PlaylistTransitionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    playlists,
    playlistTracks,
    playEvents,
    musicFolders,
    lyrics,
    artistBios,
    albumInfos,
    scrobbleQueue,
    exploreCache,
    downloadQueue,
    playlistMixConfigs,
    playlistTransitions,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_tracks', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('play_events', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lyrics', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_mix_configs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'playlists',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_transitions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_transitions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tracks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('playlist_transitions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  required String path,
  required String title,
  required String artist,
  Value<String?> albumArtist,
  required String album,
  Value<int?> year,
  Value<int?> trackNumber,
  Value<int?> discNumber,
  Value<int> durationMs,
  required String codec,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<double?> rgTrackGainDb,
  Value<double?> rgTrackPeak,
  Value<double?> rgAlbumGainDb,
  Value<double?> rgAlbumPeak,
  Value<double?> bpm,
  Value<String?> musicalKey,
  Value<String?> coverPath,
  Value<int?> dominantColor,
  Value<int> playCount,
  Value<int> lastfmPlayCount,
  Value<bool> isFavorite,
  Value<String> source,
  Value<String?> onlineId,
  Value<String?> pageUrl,
  Value<String?> thumbnailUrl,
  Value<bool> metadataEdited,
  Value<DateTime> addedAt,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<int> id,
  Value<String> path,
  Value<String> title,
  Value<String> artist,
  Value<String?> albumArtist,
  Value<String> album,
  Value<int?> year,
  Value<int?> trackNumber,
  Value<int?> discNumber,
  Value<int> durationMs,
  Value<String> codec,
  Value<int?> bitrate,
  Value<int?> sampleRate,
  Value<double?> rgTrackGainDb,
  Value<double?> rgTrackPeak,
  Value<double?> rgAlbumGainDb,
  Value<double?> rgAlbumPeak,
  Value<double?> bpm,
  Value<String?> musicalKey,
  Value<String?> coverPath,
  Value<int?> dominantColor,
  Value<int> playCount,
  Value<int> lastfmPlayCount,
  Value<bool> isFavorite,
  Value<String> source,
  Value<String?> onlineId,
  Value<String?> pageUrl,
  Value<String?> thumbnailUrl,
  Value<bool> metadataEdited,
  Value<DateTime> addedAt,
});

final class $$TracksTableReferences
    extends BaseReferences<_$AppDatabase, $TracksTable, Track> {
  $$TracksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaylistTracksTable, List<PlaylistTrack>>
  _playlistTracksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistTracks,
    aliasName: 'tracks__id__playlist_tracks__track_id',
  );

  $$PlaylistTracksTableProcessedTableManager get playlistTracksRefs {
    final manager = $$PlaylistTracksTableTableManager(
      $_db,
      $_db.playlistTracks,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistTracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlayEventsTable, List<PlayEvent>>
  _playEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playEvents,
    aliasName: 'tracks__id__play_events__track_id',
  );

  $$PlayEventsTableProcessedTableManager get playEventsRefs {
    final manager = $$PlayEventsTableTableManager(
      $_db,
      $_db.playEvents,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LyricsTable, List<Lyric>> _lyricsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.lyrics,
    aliasName: 'tracks__id__lyrics__track_id',
  );

  $$LyricsTableProcessedTableManager get lyricsRefs {
    final manager = $$LyricsTableTableManager(
      $_db,
      $_db.lyrics,
    ).filter((f) => f.trackId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lyricsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TracksTableFilterComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rgTrackGainDb => $composableBuilder(
    column: $table.rgTrackGainDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rgTrackPeak => $composableBuilder(
    column: $table.rgTrackPeak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rgAlbumGainDb => $composableBuilder(
    column: $table.rgAlbumGainDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rgAlbumPeak => $composableBuilder(
    column: $table.rgAlbumPeak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get musicalKey => $composableBuilder(
    column: $table.musicalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastfmPlayCount => $composableBuilder(
    column: $table.lastfmPlayCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onlineId => $composableBuilder(
    column: $table.onlineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get metadataEdited => $composableBuilder(
    column: $table.metadataEdited,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playlistTracksRefs(
    Expression<bool> Function($$PlaylistTracksTableFilterComposer f) f,
  ) {
    final $$PlaylistTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistTracks,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistTracksTableFilterComposer(
            $db: $db,
            $table: $db.playlistTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playEventsRefs(
    Expression<bool> Function($$PlayEventsTableFilterComposer f) f,
  ) {
    final $$PlayEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playEvents,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayEventsTableFilterComposer(
            $db: $db,
            $table: $db.playEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lyricsRefs(
    Expression<bool> Function($$LyricsTableFilterComposer f) f,
  ) {
    final $$LyricsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lyrics,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LyricsTableFilterComposer(
            $db: $db,
            $table: $db.lyrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableOrderingComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get codec => $composableBuilder(
    column: $table.codec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrate => $composableBuilder(
    column: $table.bitrate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rgTrackGainDb => $composableBuilder(
    column: $table.rgTrackGainDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rgTrackPeak => $composableBuilder(
    column: $table.rgTrackPeak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rgAlbumGainDb => $composableBuilder(
    column: $table.rgAlbumGainDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rgAlbumPeak => $composableBuilder(
    column: $table.rgAlbumPeak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bpm => $composableBuilder(
    column: $table.bpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get musicalKey => $composableBuilder(
    column: $table.musicalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playCount => $composableBuilder(
    column: $table.playCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastfmPlayCount => $composableBuilder(
    column: $table.lastfmPlayCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onlineId => $composableBuilder(
    column: $table.onlineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get metadataEdited => $composableBuilder(
    column: $table.metadataEdited,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get albumArtist => $composableBuilder(
    column: $table.albumArtist,
    builder: (column) => column,
  );

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get codec =>
      $composableBuilder(column: $table.codec, builder: (column) => column);

  GeneratedColumn<int> get bitrate =>
      $composableBuilder(column: $table.bitrate, builder: (column) => column);

  GeneratedColumn<int> get sampleRate => $composableBuilder(
    column: $table.sampleRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rgTrackGainDb => $composableBuilder(
    column: $table.rgTrackGainDb,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rgTrackPeak => $composableBuilder(
    column: $table.rgTrackPeak,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rgAlbumGainDb => $composableBuilder(
    column: $table.rgAlbumGainDb,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rgAlbumPeak => $composableBuilder(
    column: $table.rgAlbumPeak,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumn<String> get musicalKey => $composableBuilder(
    column: $table.musicalKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<int> get dominantColor => $composableBuilder(
    column: $table.dominantColor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get playCount =>
      $composableBuilder(column: $table.playCount, builder: (column) => column);

  GeneratedColumn<int> get lastfmPlayCount => $composableBuilder(
    column: $table.lastfmPlayCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get onlineId =>
      $composableBuilder(column: $table.onlineId, builder: (column) => column);

  GeneratedColumn<String> get pageUrl =>
      $composableBuilder(column: $table.pageUrl, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get metadataEdited => $composableBuilder(
    column: $table.metadataEdited,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  Expression<T> playlistTracksRefs<T extends Object>(
    Expression<T> Function($$PlaylistTracksTableAnnotationComposer a) f,
  ) {
    final $$PlaylistTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistTracks,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playEventsRefs<T extends Object>(
    Expression<T> Function($$PlayEventsTableAnnotationComposer a) f,
  ) {
    final $$PlayEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playEvents,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlayEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.playEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lyricsRefs<T extends Object>(
    Expression<T> Function($$LyricsTableAnnotationComposer a) f,
  ) {
    final $$LyricsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lyrics,
      getReferencedColumn: (t) => t.trackId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LyricsTableAnnotationComposer(
            $db: $db,
            $table: $db.lyrics,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TracksTable,
          Track,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (Track, $$TracksTableReferences),
          Track,
          PrefetchHooks Function({
            bool playlistTracksRefs,
            bool playEventsRefs,
            bool lyricsRefs,
          })
        > {
  $$TracksTableTableManager(_$AppDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String?> albumArtist = const Value.absent(),
                Value<String> album = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> codec = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<double?> rgTrackGainDb = const Value.absent(),
                Value<double?> rgTrackPeak = const Value.absent(),
                Value<double?> rgAlbumGainDb = const Value.absent(),
                Value<double?> rgAlbumPeak = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<String?> musicalKey = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<int?> dominantColor = const Value.absent(),
                Value<int> playCount = const Value.absent(),
                Value<int> lastfmPlayCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> onlineId = const Value.absent(),
                Value<String?> pageUrl = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<bool> metadataEdited = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => TracksCompanion(
                id: id,
                path: path,
                title: title,
                artist: artist,
                albumArtist: albumArtist,
                album: album,
                year: year,
                trackNumber: trackNumber,
                discNumber: discNumber,
                durationMs: durationMs,
                codec: codec,
                bitrate: bitrate,
                sampleRate: sampleRate,
                rgTrackGainDb: rgTrackGainDb,
                rgTrackPeak: rgTrackPeak,
                rgAlbumGainDb: rgAlbumGainDb,
                rgAlbumPeak: rgAlbumPeak,
                bpm: bpm,
                musicalKey: musicalKey,
                coverPath: coverPath,
                dominantColor: dominantColor,
                playCount: playCount,
                lastfmPlayCount: lastfmPlayCount,
                isFavorite: isFavorite,
                source: source,
                onlineId: onlineId,
                pageUrl: pageUrl,
                thumbnailUrl: thumbnailUrl,
                metadataEdited: metadataEdited,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                required String title,
                required String artist,
                Value<String?> albumArtist = const Value.absent(),
                required String album,
                Value<int?> year = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                required String codec,
                Value<int?> bitrate = const Value.absent(),
                Value<int?> sampleRate = const Value.absent(),
                Value<double?> rgTrackGainDb = const Value.absent(),
                Value<double?> rgTrackPeak = const Value.absent(),
                Value<double?> rgAlbumGainDb = const Value.absent(),
                Value<double?> rgAlbumPeak = const Value.absent(),
                Value<double?> bpm = const Value.absent(),
                Value<String?> musicalKey = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<int?> dominantColor = const Value.absent(),
                Value<int> playCount = const Value.absent(),
                Value<int> lastfmPlayCount = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> onlineId = const Value.absent(),
                Value<String?> pageUrl = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<bool> metadataEdited = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => TracksCompanion.insert(
                id: id,
                path: path,
                title: title,
                artist: artist,
                albumArtist: albumArtist,
                album: album,
                year: year,
                trackNumber: trackNumber,
                discNumber: discNumber,
                durationMs: durationMs,
                codec: codec,
                bitrate: bitrate,
                sampleRate: sampleRate,
                rgTrackGainDb: rgTrackGainDb,
                rgTrackPeak: rgTrackPeak,
                rgAlbumGainDb: rgAlbumGainDb,
                rgAlbumPeak: rgAlbumPeak,
                bpm: bpm,
                musicalKey: musicalKey,
                coverPath: coverPath,
                dominantColor: dominantColor,
                playCount: playCount,
                lastfmPlayCount: lastfmPlayCount,
                isFavorite: isFavorite,
                source: source,
                onlineId: onlineId,
                pageUrl: pageUrl,
                thumbnailUrl: thumbnailUrl,
                metadataEdited: metadataEdited,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TracksTable, Track>(table),
                  $$TracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                playlistTracksRefs = false,
                playEventsRefs = false,
                lyricsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playlistTracksRefs) db.playlistTracks,
                    if (playEventsRefs) db.playEvents,
                    if (lyricsRefs) db.lyrics,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playlistTracksRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          PlaylistTrack,
                          $PlaylistTracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._playlistTracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistTracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (playEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          PlayEvent,
                          $PlayEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._playEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(
                                db,
                                table,
                                p0,
                              ).playEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                      if (lyricsRefs)
                        await $_getPrefetchedDataByColumns<
                          Track,
                          $TracksTable,
                          Lyric,
                          $LyricsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TracksTableReferences
                              ._lyricsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TracksTableReferences(db, table, p0).lyricsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'track_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TracksTable,
      Track,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (Track, $$TracksTableReferences),
      Track,
      PrefetchHooks Function({
        bool playlistTracksRefs,
        bool playEventsRefs,
        bool lyricsRefs,
      })
    >;
typedef $$PlaylistsTableCreateCompanionBuilder = PlaylistsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> description,
  Value<String?> coverPath,
  Value<DateTime> createdAt,
});
typedef $$PlaylistsTableUpdateCompanionBuilder = PlaylistsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> description,
  Value<String?> coverPath,
  Value<DateTime> createdAt,
});

final class $$PlaylistsTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistsTable, Playlist> {
  $$PlaylistsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlaylistTracksTable, List<PlaylistTrack>>
  _playlistTracksRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.playlistTracks,
    aliasName: 'playlists__id__playlist_tracks__playlist_id',
  );

  $$PlaylistTracksTableProcessedTableManager get playlistTracksRefs {
    final manager = $$PlaylistTracksTableTableManager(
      $_db,
      $_db.playlistTracks,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_playlistTracksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlaylistMixConfigsTable, List<PlaylistMixConfig>>
  _playlistMixConfigsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playlistMixConfigs,
        aliasName: 'playlists__id__playlist_mix_configs__playlist_id',
      );

  $$PlaylistMixConfigsTableProcessedTableManager get playlistMixConfigsRefs {
    final manager = $$PlaylistMixConfigsTableTableManager(
      $_db,
      $_db.playlistMixConfigs,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playlistMixConfigsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlaylistTransitionsTable,
    List<PlaylistTransition>
  >
  _playlistTransitionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.playlistTransitions,
        aliasName: 'playlists__id__playlist_transitions__playlist_id',
      );

  $$PlaylistTransitionsTableProcessedTableManager get playlistTransitionsRefs {
    final manager = $$PlaylistTransitionsTableTableManager(
      $_db,
      $_db.playlistTransitions,
    ).filter((f) => f.playlistId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _playlistTransitionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlaylistsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> playlistTracksRefs(
    Expression<bool> Function($$PlaylistTracksTableFilterComposer f) f,
  ) {
    final $$PlaylistTracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistTracks,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistTracksTableFilterComposer(
            $db: $db,
            $table: $db.playlistTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playlistMixConfigsRefs(
    Expression<bool> Function($$PlaylistMixConfigsTableFilterComposer f) f,
  ) {
    final $$PlaylistMixConfigsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistMixConfigs,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistMixConfigsTableFilterComposer(
            $db: $db,
            $table: $db.playlistMixConfigs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> playlistTransitionsRefs(
    Expression<bool> Function($$PlaylistTransitionsTableFilterComposer f) f,
  ) {
    final $$PlaylistTransitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistTransitions,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistTransitionsTableFilterComposer(
            $db: $db,
            $table: $db.playlistTransitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlaylistsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> playlistTracksRefs<T extends Object>(
    Expression<T> Function($$PlaylistTracksTableAnnotationComposer a) f,
  ) {
    final $$PlaylistTracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.playlistTracks,
      getReferencedColumn: (t) => t.playlistId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistTracksTableAnnotationComposer(
            $db: $db,
            $table: $db.playlistTracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> playlistMixConfigsRefs<T extends Object>(
    Expression<T> Function($$PlaylistMixConfigsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistMixConfigsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.playlistMixConfigs,
          getReferencedColumn: (t) => t.playlistId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlaylistMixConfigsTableAnnotationComposer(
                $db: $db,
                $table: $db.playlistMixConfigs,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> playlistTransitionsRefs<T extends Object>(
    Expression<T> Function($$PlaylistTransitionsTableAnnotationComposer a) f,
  ) {
    final $$PlaylistTransitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.playlistTransitions,
          getReferencedColumn: (t) => t.playlistId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PlaylistTransitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.playlistTransitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$PlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistsTable,
          Playlist,
          $$PlaylistsTableFilterComposer,
          $$PlaylistsTableOrderingComposer,
          $$PlaylistsTableAnnotationComposer,
          $$PlaylistsTableCreateCompanionBuilder,
          $$PlaylistsTableUpdateCompanionBuilder,
          (Playlist, $$PlaylistsTableReferences),
          Playlist,
          PrefetchHooks Function({
            bool playlistTracksRefs,
            bool playlistMixConfigsRefs,
            bool playlistTransitionsRefs,
          })
        > {
  $$PlaylistsTableTableManager(_$AppDatabase db, $PlaylistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlaylistsCompanion(
                id: id,
                name: name,
                description: description,
                coverPath: coverPath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PlaylistsCompanion.insert(
                id: id,
                name: name,
                description: description,
                coverPath: coverPath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistsTable, Playlist>(table),
                  $$PlaylistsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                playlistTracksRefs = false,
                playlistMixConfigsRefs = false,
                playlistTransitionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (playlistTracksRefs) db.playlistTracks,
                    if (playlistMixConfigsRefs) db.playlistMixConfigs,
                    if (playlistTransitionsRefs) db.playlistTransitions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (playlistTracksRefs)
                        await $_getPrefetchedDataByColumns<
                          Playlist,
                          $PlaylistsTable,
                          PlaylistTrack,
                          $PlaylistTracksTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaylistsTableReferences
                              ._playlistTracksRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaylistsTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistTracksRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playlist_id',
                          typedResults: items,
                        ),
                      if (playlistMixConfigsRefs)
                        await $_getPrefetchedDataByColumns<
                          Playlist,
                          $PlaylistsTable,
                          PlaylistMixConfig,
                          $PlaylistMixConfigsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaylistsTableReferences
                              ._playlistMixConfigsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaylistsTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistMixConfigsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playlist_id',
                          typedResults: items,
                        ),
                      if (playlistTransitionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Playlist,
                          $PlaylistsTable,
                          PlaylistTransition,
                          $PlaylistTransitionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlaylistsTableReferences
                              ._playlistTransitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlaylistsTableReferences(
                                db,
                                table,
                                p0,
                              ).playlistTransitionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'playlist_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistsTable,
      Playlist,
      $$PlaylistsTableFilterComposer,
      $$PlaylistsTableOrderingComposer,
      $$PlaylistsTableAnnotationComposer,
      $$PlaylistsTableCreateCompanionBuilder,
      $$PlaylistsTableUpdateCompanionBuilder,
      (Playlist, $$PlaylistsTableReferences),
      Playlist,
      PrefetchHooks Function({
        bool playlistTracksRefs,
        bool playlistMixConfigsRefs,
        bool playlistTransitionsRefs,
      })
    >;
typedef $$PlaylistTracksTableCreateCompanionBuilder =
    PlaylistTracksCompanion Function({
      Value<int> id,
      required int playlistId,
      required int trackId,
      required int position,
    });
typedef $$PlaylistTracksTableUpdateCompanionBuilder =
    PlaylistTracksCompanion Function({
      Value<int> id,
      Value<int> playlistId,
      Value<int> trackId,
      Value<int> position,
    });

final class $$PlaylistTracksTableReferences
    extends BaseReferences<_$AppDatabase, $PlaylistTracksTable, PlaylistTrack> {
  $$PlaylistTracksTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) =>
      db.playlists.createAlias('playlist_tracks__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('playlist_tracks__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistTracksTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistTracksTable> {
  $$PlaylistTracksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTracksTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistTracksTable> {
  $$PlaylistTracksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTracksTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistTracksTable> {
  $$PlaylistTracksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistTracksTable,
          PlaylistTrack,
          $$PlaylistTracksTableFilterComposer,
          $$PlaylistTracksTableOrderingComposer,
          $$PlaylistTracksTableAnnotationComposer,
          $$PlaylistTracksTableCreateCompanionBuilder,
          $$PlaylistTracksTableUpdateCompanionBuilder,
          (PlaylistTrack, $$PlaylistTracksTableReferences),
          PlaylistTrack,
          PrefetchHooks Function({bool playlistId, bool trackId})
        > {
  $$PlaylistTracksTableTableManager(
    _$AppDatabase db,
    $PlaylistTracksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playlistId = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => PlaylistTracksCompanion(
                id: id,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playlistId,
                required int trackId,
                required int position,
              }) => PlaylistTracksCompanion.insert(
                id: id,
                playlistId: playlistId,
                trackId: trackId,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistTracksTable, PlaylistTrack>(table),
                  $$PlaylistTracksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false, trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (playlistId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playlistId,
                        referencedTable: $$PlaylistTracksTableReferences
                            ._playlistIdTable(db),
                        referencedColumn: $$PlaylistTracksTableReferences
                            ._playlistIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$PlaylistTracksTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$PlaylistTracksTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlaylistTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistTracksTable,
      PlaylistTrack,
      $$PlaylistTracksTableFilterComposer,
      $$PlaylistTracksTableOrderingComposer,
      $$PlaylistTracksTableAnnotationComposer,
      $$PlaylistTracksTableCreateCompanionBuilder,
      $$PlaylistTracksTableUpdateCompanionBuilder,
      (PlaylistTrack, $$PlaylistTracksTableReferences),
      PlaylistTrack,
      PrefetchHooks Function({bool playlistId, bool trackId})
    >;
typedef $$PlayEventsTableCreateCompanionBuilder = PlayEventsCompanion Function({
  Value<int> id,
  required int trackId,
  Value<DateTime> playedAt,
});
typedef $$PlayEventsTableUpdateCompanionBuilder = PlayEventsCompanion Function({
  Value<int> id,
  Value<int> trackId,
  Value<DateTime> playedAt,
});

final class $$PlayEventsTableReferences
    extends BaseReferences<_$AppDatabase, $PlayEventsTable, PlayEvent> {
  $$PlayEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('play_events__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlayEventsTableFilterComposer
    extends Composer<_$AppDatabase, $PlayEventsTable> {
  $$PlayEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayEventsTable> {
  $$PlayEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get playedAt => $composableBuilder(
    column: $table.playedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayEventsTable> {
  $$PlayEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get playedAt =>
      $composableBuilder(column: $table.playedAt, builder: (column) => column);

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlayEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayEventsTable,
          PlayEvent,
          $$PlayEventsTableFilterComposer,
          $$PlayEventsTableOrderingComposer,
          $$PlayEventsTableAnnotationComposer,
          $$PlayEventsTableCreateCompanionBuilder,
          $$PlayEventsTableUpdateCompanionBuilder,
          (PlayEvent, $$PlayEventsTableReferences),
          PlayEvent,
          PrefetchHooks Function({bool trackId})
        > {
  $$PlayEventsTableTableManager(_$AppDatabase db, $PlayEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<DateTime> playedAt = const Value.absent(),
              }) => PlayEventsCompanion(
                id: id,
                trackId: trackId,
                playedAt: playedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int trackId,
                Value<DateTime> playedAt = const Value.absent(),
              }) => PlayEventsCompanion.insert(
                id: id,
                trackId: trackId,
                playedAt: playedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayEventsTable, PlayEvent>(table),
                  $$PlayEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$PlayEventsTableReferences
                            ._trackIdTable(db),
                        referencedColumn: $$PlayEventsTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlayEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayEventsTable,
      PlayEvent,
      $$PlayEventsTableFilterComposer,
      $$PlayEventsTableOrderingComposer,
      $$PlayEventsTableAnnotationComposer,
      $$PlayEventsTableCreateCompanionBuilder,
      $$PlayEventsTableUpdateCompanionBuilder,
      (PlayEvent, $$PlayEventsTableReferences),
      PlayEvent,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$MusicFoldersTableCreateCompanionBuilder =
    MusicFoldersCompanion Function({
      Value<int> id,
      required String path,
      Value<DateTime> addedAt,
    });
typedef $$MusicFoldersTableUpdateCompanionBuilder =
    MusicFoldersCompanion Function({
      Value<int> id,
      Value<String> path,
      Value<DateTime> addedAt,
    });

class $$MusicFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $MusicFoldersTable> {
  $$MusicFoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MusicFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $MusicFoldersTable> {
  $$MusicFoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MusicFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MusicFoldersTable> {
  $$MusicFoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$MusicFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MusicFoldersTable,
          MusicFolder,
          $$MusicFoldersTableFilterComposer,
          $$MusicFoldersTableOrderingComposer,
          $$MusicFoldersTableAnnotationComposer,
          $$MusicFoldersTableCreateCompanionBuilder,
          $$MusicFoldersTableUpdateCompanionBuilder,
          (
            MusicFolder,
            BaseReferences<_$AppDatabase, $MusicFoldersTable, MusicFolder>,
          ),
          MusicFolder,
          PrefetchHooks Function()
        > {
  $$MusicFoldersTableTableManager(_$AppDatabase db, $MusicFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MusicFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MusicFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MusicFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> path = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
          }) => MusicFoldersCompanion(id: id, path: path, addedAt: addedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                Value<DateTime> addedAt = const Value.absent(),
              }) => MusicFoldersCompanion.insert(
                id: id,
                path: path,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MusicFoldersTable, MusicFolder>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MusicFoldersTable,
                    MusicFolder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MusicFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MusicFoldersTable,
      MusicFolder,
      $$MusicFoldersTableFilterComposer,
      $$MusicFoldersTableOrderingComposer,
      $$MusicFoldersTableAnnotationComposer,
      $$MusicFoldersTableCreateCompanionBuilder,
      $$MusicFoldersTableUpdateCompanionBuilder,
      (
        MusicFolder,
        BaseReferences<_$AppDatabase, $MusicFoldersTable, MusicFolder>,
      ),
      MusicFolder,
      PrefetchHooks Function()
    >;
typedef $$LyricsTableCreateCompanionBuilder = LyricsCompanion Function({
  Value<int> id,
  required int trackId,
  Value<String?> syncedLrc,
  Value<String?> plainText,
  required String source,
  Value<DateTime> fetchedAt,
  Value<DateTime?> notFoundUntil,
});
typedef $$LyricsTableUpdateCompanionBuilder = LyricsCompanion Function({
  Value<int> id,
  Value<int> trackId,
  Value<String?> syncedLrc,
  Value<String?> plainText,
  Value<String> source,
  Value<DateTime> fetchedAt,
  Value<DateTime?> notFoundUntil,
});

final class $$LyricsTableReferences
    extends BaseReferences<_$AppDatabase, $LyricsTable, Lyric> {
  $$LyricsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TracksTable _trackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('lyrics__track_id__tracks__id');

  $$TracksTableProcessedTableManager get trackId {
    final $_column = $_itemColumn<int>('track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_trackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LyricsTableFilterComposer
    extends Composer<_$AppDatabase, $LyricsTable> {
  $$LyricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncedLrc => $composableBuilder(
    column: $table.syncedLrc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plainText => $composableBuilder(
    column: $table.plainText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get notFoundUntil => $composableBuilder(
    column: $table.notFoundUntil,
    builder: (column) => ColumnFilters(column),
  );

  $$TracksTableFilterComposer get trackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LyricsTableOrderingComposer
    extends Composer<_$AppDatabase, $LyricsTable> {
  $$LyricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncedLrc => $composableBuilder(
    column: $table.syncedLrc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plainText => $composableBuilder(
    column: $table.plainText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get notFoundUntil => $composableBuilder(
    column: $table.notFoundUntil,
    builder: (column) => ColumnOrderings(column),
  );

  $$TracksTableOrderingComposer get trackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LyricsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LyricsTable> {
  $$LyricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncedLrc =>
      $composableBuilder(column: $table.syncedLrc, builder: (column) => column);

  GeneratedColumn<String> get plainText =>
      $composableBuilder(column: $table.plainText, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get notFoundUntil => $composableBuilder(
    column: $table.notFoundUntil,
    builder: (column) => column,
  );

  $$TracksTableAnnotationComposer get trackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.trackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LyricsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LyricsTable,
          Lyric,
          $$LyricsTableFilterComposer,
          $$LyricsTableOrderingComposer,
          $$LyricsTableAnnotationComposer,
          $$LyricsTableCreateCompanionBuilder,
          $$LyricsTableUpdateCompanionBuilder,
          (Lyric, $$LyricsTableReferences),
          Lyric,
          PrefetchHooks Function({bool trackId})
        > {
  $$LyricsTableTableManager(_$AppDatabase db, $LyricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LyricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LyricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LyricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> trackId = const Value.absent(),
                Value<String?> syncedLrc = const Value.absent(),
                Value<String?> plainText = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<DateTime?> notFoundUntil = const Value.absent(),
              }) => LyricsCompanion(
                id: id,
                trackId: trackId,
                syncedLrc: syncedLrc,
                plainText: plainText,
                source: source,
                fetchedAt: fetchedAt,
                notFoundUntil: notFoundUntil,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int trackId,
                Value<String?> syncedLrc = const Value.absent(),
                Value<String?> plainText = const Value.absent(),
                required String source,
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<DateTime?> notFoundUntil = const Value.absent(),
              }) => LyricsCompanion.insert(
                id: id,
                trackId: trackId,
                syncedLrc: syncedLrc,
                plainText: plainText,
                source: source,
                fetchedAt: fetchedAt,
                notFoundUntil: notFoundUntil,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LyricsTable, Lyric>(table),
                  $$LyricsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({trackId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (trackId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.trackId,
                        referencedTable: $$LyricsTableReferences._trackIdTable(
                          db,
                        ),
                        referencedColumn: $$LyricsTableReferences
                            ._trackIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LyricsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LyricsTable,
      Lyric,
      $$LyricsTableFilterComposer,
      $$LyricsTableOrderingComposer,
      $$LyricsTableAnnotationComposer,
      $$LyricsTableCreateCompanionBuilder,
      $$LyricsTableUpdateCompanionBuilder,
      (Lyric, $$LyricsTableReferences),
      Lyric,
      PrefetchHooks Function({bool trackId})
    >;
typedef $$ArtistBiosTableCreateCompanionBuilder = ArtistBiosCompanion Function({
  Value<int> id,
  required String artistKey,
  required String artistName,
  Value<String?> bioText,
  Value<String?> translatedPt,
  Value<DateTime?> translatedAt,
  Value<String> tagsJson,
  Value<int?> listeners,
  Value<int?> playcount,
  Value<String> similarJson,
  Value<String?> imageUrl,
  Value<String?> source,
  Value<String?> sourceUrl,
  Value<DateTime> fetchedAt,
});
typedef $$ArtistBiosTableUpdateCompanionBuilder = ArtistBiosCompanion Function({
  Value<int> id,
  Value<String> artistKey,
  Value<String> artistName,
  Value<String?> bioText,
  Value<String?> translatedPt,
  Value<DateTime?> translatedAt,
  Value<String> tagsJson,
  Value<int?> listeners,
  Value<int?> playcount,
  Value<String> similarJson,
  Value<String?> imageUrl,
  Value<String?> source,
  Value<String?> sourceUrl,
  Value<DateTime> fetchedAt,
});

class $$ArtistBiosTableFilterComposer
    extends Composer<_$AppDatabase, $ArtistBiosTable> {
  $$ArtistBiosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistKey => $composableBuilder(
    column: $table.artistKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bioText => $composableBuilder(
    column: $table.bioText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeners => $composableBuilder(
    column: $table.listeners,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playcount => $composableBuilder(
    column: $table.playcount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get similarJson => $composableBuilder(
    column: $table.similarJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArtistBiosTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtistBiosTable> {
  $$ArtistBiosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistKey => $composableBuilder(
    column: $table.artistKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bioText => $composableBuilder(
    column: $table.bioText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeners => $composableBuilder(
    column: $table.listeners,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playcount => $composableBuilder(
    column: $table.playcount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get similarJson => $composableBuilder(
    column: $table.similarJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtistBiosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtistBiosTable> {
  $$ArtistBiosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get artistKey =>
      $composableBuilder(column: $table.artistKey, builder: (column) => column);

  GeneratedColumn<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bioText =>
      $composableBuilder(column: $table.bioText, builder: (column) => column);

  GeneratedColumn<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<int> get listeners =>
      $composableBuilder(column: $table.listeners, builder: (column) => column);

  GeneratedColumn<int> get playcount =>
      $composableBuilder(column: $table.playcount, builder: (column) => column);

  GeneratedColumn<String> get similarJson => $composableBuilder(
    column: $table.similarJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ArtistBiosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtistBiosTable,
          ArtistBio,
          $$ArtistBiosTableFilterComposer,
          $$ArtistBiosTableOrderingComposer,
          $$ArtistBiosTableAnnotationComposer,
          $$ArtistBiosTableCreateCompanionBuilder,
          $$ArtistBiosTableUpdateCompanionBuilder,
          (
            ArtistBio,
            BaseReferences<_$AppDatabase, $ArtistBiosTable, ArtistBio>,
          ),
          ArtistBio,
          PrefetchHooks Function()
        > {
  $$ArtistBiosTableTableManager(_$AppDatabase db, $ArtistBiosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtistBiosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtistBiosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtistBiosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> artistKey = const Value.absent(),
                Value<String> artistName = const Value.absent(),
                Value<String?> bioText = const Value.absent(),
                Value<String?> translatedPt = const Value.absent(),
                Value<DateTime?> translatedAt = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> listeners = const Value.absent(),
                Value<int?> playcount = const Value.absent(),
                Value<String> similarJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => ArtistBiosCompanion(
                id: id,
                artistKey: artistKey,
                artistName: artistName,
                bioText: bioText,
                translatedPt: translatedPt,
                translatedAt: translatedAt,
                tagsJson: tagsJson,
                listeners: listeners,
                playcount: playcount,
                similarJson: similarJson,
                imageUrl: imageUrl,
                source: source,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String artistKey,
                required String artistName,
                Value<String?> bioText = const Value.absent(),
                Value<String?> translatedPt = const Value.absent(),
                Value<DateTime?> translatedAt = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> listeners = const Value.absent(),
                Value<int?> playcount = const Value.absent(),
                Value<String> similarJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => ArtistBiosCompanion.insert(
                id: id,
                artistKey: artistKey,
                artistName: artistName,
                bioText: bioText,
                translatedPt: translatedPt,
                translatedAt: translatedAt,
                tagsJson: tagsJson,
                listeners: listeners,
                playcount: playcount,
                similarJson: similarJson,
                imageUrl: imageUrl,
                source: source,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ArtistBiosTable, ArtistBio>(table),
                  BaseReferences<_$AppDatabase, $ArtistBiosTable, ArtistBio>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtistBiosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtistBiosTable,
      ArtistBio,
      $$ArtistBiosTableFilterComposer,
      $$ArtistBiosTableOrderingComposer,
      $$ArtistBiosTableAnnotationComposer,
      $$ArtistBiosTableCreateCompanionBuilder,
      $$ArtistBiosTableUpdateCompanionBuilder,
      (ArtistBio, BaseReferences<_$AppDatabase, $ArtistBiosTable, ArtistBio>),
      ArtistBio,
      PrefetchHooks Function()
    >;
typedef $$AlbumInfosTableCreateCompanionBuilder = AlbumInfosCompanion Function({
  Value<int> id,
  required String albumKey,
  required String artistName,
  required String albumName,
  Value<String?> summary,
  Value<String?> translatedPt,
  Value<DateTime?> translatedAt,
  Value<String> tagsJson,
  Value<int?> listeners,
  Value<int?> playcount,
  Value<String?> source,
  Value<String?> sourceUrl,
  Value<DateTime> fetchedAt,
});
typedef $$AlbumInfosTableUpdateCompanionBuilder = AlbumInfosCompanion Function({
  Value<int> id,
  Value<String> albumKey,
  Value<String> artistName,
  Value<String> albumName,
  Value<String?> summary,
  Value<String?> translatedPt,
  Value<DateTime?> translatedAt,
  Value<String> tagsJson,
  Value<int?> listeners,
  Value<int?> playcount,
  Value<String?> source,
  Value<String?> sourceUrl,
  Value<DateTime> fetchedAt,
});

class $$AlbumInfosTableFilterComposer
    extends Composer<_$AppDatabase, $AlbumInfosTable> {
  $$AlbumInfosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumName => $composableBuilder(
    column: $table.albumName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeners => $composableBuilder(
    column: $table.listeners,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playcount => $composableBuilder(
    column: $table.playcount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AlbumInfosTableOrderingComposer
    extends Composer<_$AppDatabase, $AlbumInfosTable> {
  $$AlbumInfosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumKey => $composableBuilder(
    column: $table.albumKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumName => $composableBuilder(
    column: $table.albumName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagsJson => $composableBuilder(
    column: $table.tagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeners => $composableBuilder(
    column: $table.listeners,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playcount => $composableBuilder(
    column: $table.playcount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceUrl => $composableBuilder(
    column: $table.sourceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AlbumInfosTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlbumInfosTable> {
  $$AlbumInfosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get albumKey =>
      $composableBuilder(column: $table.albumKey, builder: (column) => column);

  GeneratedColumn<String> get artistName => $composableBuilder(
    column: $table.artistName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get albumName =>
      $composableBuilder(column: $table.albumName, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get translatedPt => $composableBuilder(
    column: $table.translatedPt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get translatedAt => $composableBuilder(
    column: $table.translatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tagsJson =>
      $composableBuilder(column: $table.tagsJson, builder: (column) => column);

  GeneratedColumn<int> get listeners =>
      $composableBuilder(column: $table.listeners, builder: (column) => column);

  GeneratedColumn<int> get playcount =>
      $composableBuilder(column: $table.playcount, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get sourceUrl =>
      $composableBuilder(column: $table.sourceUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$AlbumInfosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumInfosTable,
          AlbumInfo,
          $$AlbumInfosTableFilterComposer,
          $$AlbumInfosTableOrderingComposer,
          $$AlbumInfosTableAnnotationComposer,
          $$AlbumInfosTableCreateCompanionBuilder,
          $$AlbumInfosTableUpdateCompanionBuilder,
          (
            AlbumInfo,
            BaseReferences<_$AppDatabase, $AlbumInfosTable, AlbumInfo>,
          ),
          AlbumInfo,
          PrefetchHooks Function()
        > {
  $$AlbumInfosTableTableManager(_$AppDatabase db, $AlbumInfosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlbumInfosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlbumInfosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlbumInfosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> albumKey = const Value.absent(),
                Value<String> artistName = const Value.absent(),
                Value<String> albumName = const Value.absent(),
                Value<String?> summary = const Value.absent(),
                Value<String?> translatedPt = const Value.absent(),
                Value<DateTime?> translatedAt = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> listeners = const Value.absent(),
                Value<int?> playcount = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => AlbumInfosCompanion(
                id: id,
                albumKey: albumKey,
                artistName: artistName,
                albumName: albumName,
                summary: summary,
                translatedPt: translatedPt,
                translatedAt: translatedAt,
                tagsJson: tagsJson,
                listeners: listeners,
                playcount: playcount,
                source: source,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String albumKey,
                required String artistName,
                required String albumName,
                Value<String?> summary = const Value.absent(),
                Value<String?> translatedPt = const Value.absent(),
                Value<DateTime?> translatedAt = const Value.absent(),
                Value<String> tagsJson = const Value.absent(),
                Value<int?> listeners = const Value.absent(),
                Value<int?> playcount = const Value.absent(),
                Value<String?> source = const Value.absent(),
                Value<String?> sourceUrl = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => AlbumInfosCompanion.insert(
                id: id,
                albumKey: albumKey,
                artistName: artistName,
                albumName: albumName,
                summary: summary,
                translatedPt: translatedPt,
                translatedAt: translatedAt,
                tagsJson: tagsJson,
                listeners: listeners,
                playcount: playcount,
                source: source,
                sourceUrl: sourceUrl,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlbumInfosTable, AlbumInfo>(table),
                  BaseReferences<_$AppDatabase, $AlbumInfosTable, AlbumInfo>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlbumInfosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumInfosTable,
      AlbumInfo,
      $$AlbumInfosTableFilterComposer,
      $$AlbumInfosTableOrderingComposer,
      $$AlbumInfosTableAnnotationComposer,
      $$AlbumInfosTableCreateCompanionBuilder,
      $$AlbumInfosTableUpdateCompanionBuilder,
      (AlbumInfo, BaseReferences<_$AppDatabase, $AlbumInfosTable, AlbumInfo>),
      AlbumInfo,
      PrefetchHooks Function()
    >;
typedef $$ScrobbleQueueTableCreateCompanionBuilder =
    ScrobbleQueueCompanion Function({
      Value<int> id,
      required String artist,
      required String title,
      required String album,
      required int durationSec,
      required int timestampSec,
      Value<DateTime> createdAt,
    });
typedef $$ScrobbleQueueTableUpdateCompanionBuilder =
    ScrobbleQueueCompanion Function({
      Value<int> id,
      Value<String> artist,
      Value<String> title,
      Value<String> album,
      Value<int> durationSec,
      Value<int> timestampSec,
      Value<DateTime> createdAt,
    });

class $$ScrobbleQueueTableFilterComposer
    extends Composer<_$AppDatabase, $ScrobbleQueueTable> {
  $$ScrobbleQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timestampSec => $composableBuilder(
    column: $table.timestampSec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScrobbleQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $ScrobbleQueueTable> {
  $$ScrobbleQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get album => $composableBuilder(
    column: $table.album,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timestampSec => $composableBuilder(
    column: $table.timestampSec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScrobbleQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScrobbleQueueTable> {
  $$ScrobbleQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get album =>
      $composableBuilder(column: $table.album, builder: (column) => column);

  GeneratedColumn<int> get durationSec => $composableBuilder(
    column: $table.durationSec,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timestampSec => $composableBuilder(
    column: $table.timestampSec,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ScrobbleQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScrobbleQueueTable,
          ScrobbleQueueData,
          $$ScrobbleQueueTableFilterComposer,
          $$ScrobbleQueueTableOrderingComposer,
          $$ScrobbleQueueTableAnnotationComposer,
          $$ScrobbleQueueTableCreateCompanionBuilder,
          $$ScrobbleQueueTableUpdateCompanionBuilder,
          (
            ScrobbleQueueData,
            BaseReferences<
              _$AppDatabase,
              $ScrobbleQueueTable,
              ScrobbleQueueData
            >,
          ),
          ScrobbleQueueData,
          PrefetchHooks Function()
        > {
  $$ScrobbleQueueTableTableManager(_$AppDatabase db, $ScrobbleQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScrobbleQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScrobbleQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScrobbleQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> album = const Value.absent(),
                Value<int> durationSec = const Value.absent(),
                Value<int> timestampSec = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ScrobbleQueueCompanion(
                id: id,
                artist: artist,
                title: title,
                album: album,
                durationSec: durationSec,
                timestampSec: timestampSec,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String artist,
                required String title,
                required String album,
                required int durationSec,
                required int timestampSec,
                Value<DateTime> createdAt = const Value.absent(),
              }) => ScrobbleQueueCompanion.insert(
                id: id,
                artist: artist,
                title: title,
                album: album,
                durationSec: durationSec,
                timestampSec: timestampSec,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScrobbleQueueTable, ScrobbleQueueData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ScrobbleQueueTable,
                    ScrobbleQueueData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScrobbleQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScrobbleQueueTable,
      ScrobbleQueueData,
      $$ScrobbleQueueTableFilterComposer,
      $$ScrobbleQueueTableOrderingComposer,
      $$ScrobbleQueueTableAnnotationComposer,
      $$ScrobbleQueueTableCreateCompanionBuilder,
      $$ScrobbleQueueTableUpdateCompanionBuilder,
      (
        ScrobbleQueueData,
        BaseReferences<_$AppDatabase, $ScrobbleQueueTable, ScrobbleQueueData>,
      ),
      ScrobbleQueueData,
      PrefetchHooks Function()
    >;
typedef $$ExploreCacheTableCreateCompanionBuilder =
    ExploreCacheCompanion Function({
      Value<int> id,
      required String cacheKey,
      required String payloadJson,
      Value<DateTime> fetchedAt,
    });
typedef $$ExploreCacheTableUpdateCompanionBuilder =
    ExploreCacheCompanion Function({
      Value<int> id,
      Value<String> cacheKey,
      Value<String> payloadJson,
      Value<DateTime> fetchedAt,
    });

class $$ExploreCacheTableFilterComposer
    extends Composer<_$AppDatabase, $ExploreCacheTable> {
  $$ExploreCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExploreCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $ExploreCacheTable> {
  $$ExploreCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExploreCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExploreCacheTable> {
  $$ExploreCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$ExploreCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExploreCacheTable,
          ExploreCacheData,
          $$ExploreCacheTableFilterComposer,
          $$ExploreCacheTableOrderingComposer,
          $$ExploreCacheTableAnnotationComposer,
          $$ExploreCacheTableCreateCompanionBuilder,
          $$ExploreCacheTableUpdateCompanionBuilder,
          (
            ExploreCacheData,
            BaseReferences<_$AppDatabase, $ExploreCacheTable, ExploreCacheData>,
          ),
          ExploreCacheData,
          PrefetchHooks Function()
        > {
  $$ExploreCacheTableTableManager(_$AppDatabase db, $ExploreCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExploreCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExploreCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExploreCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> cacheKey = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => ExploreCacheCompanion(
                id: id,
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                fetchedAt: fetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String cacheKey,
                required String payloadJson,
                Value<DateTime> fetchedAt = const Value.absent(),
              }) => ExploreCacheCompanion.insert(
                id: id,
                cacheKey: cacheKey,
                payloadJson: payloadJson,
                fetchedAt: fetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExploreCacheTable, ExploreCacheData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExploreCacheTable,
                    ExploreCacheData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExploreCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExploreCacheTable,
      ExploreCacheData,
      $$ExploreCacheTableFilterComposer,
      $$ExploreCacheTableOrderingComposer,
      $$ExploreCacheTableAnnotationComposer,
      $$ExploreCacheTableCreateCompanionBuilder,
      $$ExploreCacheTableUpdateCompanionBuilder,
      (
        ExploreCacheData,
        BaseReferences<_$AppDatabase, $ExploreCacheTable, ExploreCacheData>,
      ),
      ExploreCacheData,
      PrefetchHooks Function()
    >;
typedef $$DownloadQueueTableCreateCompanionBuilder =
    DownloadQueueCompanion Function({
      Value<int> id,
      required String source,
      required String onlineId,
      Value<String?> pageUrl,
      required String title,
      required String artist,
      Value<String?> thumbnailUrl,
      Value<int> durationMs,
      Value<String> status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<String?> localPath,
      Value<DateTime> createdAt,
    });
typedef $$DownloadQueueTableUpdateCompanionBuilder =
    DownloadQueueCompanion Function({
      Value<int> id,
      Value<String> source,
      Value<String> onlineId,
      Value<String?> pageUrl,
      Value<String> title,
      Value<String> artist,
      Value<String?> thumbnailUrl,
      Value<int> durationMs,
      Value<String> status,
      Value<double> progress,
      Value<String?> errorMessage,
      Value<String?> localPath,
      Value<DateTime> createdAt,
    });

class $$DownloadQueueTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadQueueTable> {
  $$DownloadQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get onlineId => $composableBuilder(
    column: $table.onlineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadQueueTable> {
  $$DownloadQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get onlineId => $composableBuilder(
    column: $table.onlineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pageUrl => $composableBuilder(
    column: $table.pageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadQueueTable> {
  $$DownloadQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get onlineId =>
      $composableBuilder(column: $table.onlineId, builder: (column) => column);

  GeneratedColumn<String> get pageUrl =>
      $composableBuilder(column: $table.pageUrl, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$DownloadQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadQueueTable,
          DownloadQueueData,
          $$DownloadQueueTableFilterComposer,
          $$DownloadQueueTableOrderingComposer,
          $$DownloadQueueTableAnnotationComposer,
          $$DownloadQueueTableCreateCompanionBuilder,
          $$DownloadQueueTableUpdateCompanionBuilder,
          (
            DownloadQueueData,
            BaseReferences<
              _$AppDatabase,
              $DownloadQueueTable,
              DownloadQueueData
            >,
          ),
          DownloadQueueData,
          PrefetchHooks Function()
        > {
  $$DownloadQueueTableTableManager(_$AppDatabase db, $DownloadQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> onlineId = const Value.absent(),
                Value<String?> pageUrl = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artist = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DownloadQueueCompanion(
                id: id,
                source: source,
                onlineId: onlineId,
                pageUrl: pageUrl,
                title: title,
                artist: artist,
                thumbnailUrl: thumbnailUrl,
                durationMs: durationMs,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                localPath: localPath,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String source,
                required String onlineId,
                Value<String?> pageUrl = const Value.absent(),
                required String title,
                required String artist,
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String?> localPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DownloadQueueCompanion.insert(
                id: id,
                source: source,
                onlineId: onlineId,
                pageUrl: pageUrl,
                title: title,
                artist: artist,
                thumbnailUrl: thumbnailUrl,
                durationMs: durationMs,
                status: status,
                progress: progress,
                errorMessage: errorMessage,
                localPath: localPath,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadQueueTable, DownloadQueueData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadQueueTable,
                    DownloadQueueData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadQueueTable,
      DownloadQueueData,
      $$DownloadQueueTableFilterComposer,
      $$DownloadQueueTableOrderingComposer,
      $$DownloadQueueTableAnnotationComposer,
      $$DownloadQueueTableCreateCompanionBuilder,
      $$DownloadQueueTableUpdateCompanionBuilder,
      (
        DownloadQueueData,
        BaseReferences<_$AppDatabase, $DownloadQueueTable, DownloadQueueData>,
      ),
      DownloadQueueData,
      PrefetchHooks Function()
    >;
typedef $$PlaylistMixConfigsTableCreateCompanionBuilder =
    PlaylistMixConfigsCompanion Function({
      Value<int> playlistId,
      Value<bool> enabled,
      Value<String> mode,
      Value<String> defaultPreset,
      Value<int> defaultDurationMs,
      Value<DateTime> updatedAt,
    });
typedef $$PlaylistMixConfigsTableUpdateCompanionBuilder =
    PlaylistMixConfigsCompanion Function({
      Value<int> playlistId,
      Value<bool> enabled,
      Value<String> mode,
      Value<String> defaultPreset,
      Value<int> defaultDurationMs,
      Value<DateTime> updatedAt,
    });

final class $$PlaylistMixConfigsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlaylistMixConfigsTable,
          PlaylistMixConfig
        > {
  $$PlaylistMixConfigsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) => db.playlists
      .createAlias('playlist_mix_configs__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistMixConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistMixConfigsTable> {
  $$PlaylistMixConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultPreset => $composableBuilder(
    column: $table.defaultPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultDurationMs => $composableBuilder(
    column: $table.defaultDurationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistMixConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistMixConfigsTable> {
  $$PlaylistMixConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultPreset => $composableBuilder(
    column: $table.defaultPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultDurationMs => $composableBuilder(
    column: $table.defaultDurationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistMixConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistMixConfigsTable> {
  $$PlaylistMixConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get defaultPreset => $composableBuilder(
    column: $table.defaultPreset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultDurationMs => $composableBuilder(
    column: $table.defaultDurationMs,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistMixConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistMixConfigsTable,
          PlaylistMixConfig,
          $$PlaylistMixConfigsTableFilterComposer,
          $$PlaylistMixConfigsTableOrderingComposer,
          $$PlaylistMixConfigsTableAnnotationComposer,
          $$PlaylistMixConfigsTableCreateCompanionBuilder,
          $$PlaylistMixConfigsTableUpdateCompanionBuilder,
          (PlaylistMixConfig, $$PlaylistMixConfigsTableReferences),
          PlaylistMixConfig,
          PrefetchHooks Function({bool playlistId})
        > {
  $$PlaylistMixConfigsTableTableManager(
    _$AppDatabase db,
    $PlaylistMixConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistMixConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistMixConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistMixConfigsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> playlistId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> defaultPreset = const Value.absent(),
                Value<int> defaultDurationMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlaylistMixConfigsCompanion(
                playlistId: playlistId,
                enabled: enabled,
                mode: mode,
                defaultPreset: defaultPreset,
                defaultDurationMs: defaultDurationMs,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> playlistId = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> defaultPreset = const Value.absent(),
                Value<int> defaultDurationMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlaylistMixConfigsCompanion.insert(
                playlistId: playlistId,
                enabled: enabled,
                mode: mode,
                defaultPreset: defaultPreset,
                defaultDurationMs: defaultDurationMs,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistMixConfigsTable, PlaylistMixConfig>(
                    table,
                  ),
                  $$PlaylistMixConfigsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({playlistId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (playlistId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.playlistId,
                        referencedTable: $$PlaylistMixConfigsTableReferences
                            ._playlistIdTable(db),
                        referencedColumn: $$PlaylistMixConfigsTableReferences
                            ._playlistIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PlaylistMixConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistMixConfigsTable,
      PlaylistMixConfig,
      $$PlaylistMixConfigsTableFilterComposer,
      $$PlaylistMixConfigsTableOrderingComposer,
      $$PlaylistMixConfigsTableAnnotationComposer,
      $$PlaylistMixConfigsTableCreateCompanionBuilder,
      $$PlaylistMixConfigsTableUpdateCompanionBuilder,
      (PlaylistMixConfig, $$PlaylistMixConfigsTableReferences),
      PlaylistMixConfig,
      PrefetchHooks Function({bool playlistId})
    >;
typedef $$PlaylistTransitionsTableCreateCompanionBuilder =
    PlaylistTransitionsCompanion Function({
      Value<int> id,
      required int playlistId,
      required int fromTrackId,
      required int toTrackId,
      Value<String> preset,
      Value<String> volumeCurve,
      Value<String> eqMode,
      Value<String> filterMode,
      Value<int> durationMs,
      Value<int?> bars,
      Value<int?> cueOutMs,
      Value<int> cueInMs,
      Value<bool> tempoMatch,
      Value<DateTime> updatedAt,
    });
typedef $$PlaylistTransitionsTableUpdateCompanionBuilder =
    PlaylistTransitionsCompanion Function({
      Value<int> id,
      Value<int> playlistId,
      Value<int> fromTrackId,
      Value<int> toTrackId,
      Value<String> preset,
      Value<String> volumeCurve,
      Value<String> eqMode,
      Value<String> filterMode,
      Value<int> durationMs,
      Value<int?> bars,
      Value<int?> cueOutMs,
      Value<int> cueInMs,
      Value<bool> tempoMatch,
      Value<DateTime> updatedAt,
    });

final class $$PlaylistTransitionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlaylistTransitionsTable,
          PlaylistTransition
        > {
  $$PlaylistTransitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PlaylistsTable _playlistIdTable(_$AppDatabase db) => db.playlists
      .createAlias('playlist_transitions__playlist_id__playlists__id');

  $$PlaylistsTableProcessedTableManager get playlistId {
    final $_column = $_itemColumn<int>('playlist_id')!;

    final manager = $$PlaylistsTableTableManager(
      $_db,
      $_db.playlists,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TracksTable _fromTrackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('playlist_transitions__from_track_id__tracks__id');

  $$TracksTableProcessedTableManager get fromTrackId {
    final $_column = $_itemColumn<int>('from_track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fromTrackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TracksTable _toTrackIdTable(_$AppDatabase db) =>
      db.tracks.createAlias('playlist_transitions__to_track_id__tracks__id');

  $$TracksTableProcessedTableManager get toTrackId {
    final $_column = $_itemColumn<int>('to_track_id')!;

    final manager = $$TracksTableTableManager(
      $_db,
      $_db.tracks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toTrackIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlaylistTransitionsTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistTransitionsTable> {
  $$PlaylistTransitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preset => $composableBuilder(
    column: $table.preset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get volumeCurve => $composableBuilder(
    column: $table.volumeCurve,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eqMode => $composableBuilder(
    column: $table.eqMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filterMode => $composableBuilder(
    column: $table.filterMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bars => $composableBuilder(
    column: $table.bars,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cueOutMs => $composableBuilder(
    column: $table.cueOutMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cueInMs => $composableBuilder(
    column: $table.cueInMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tempoMatch => $composableBuilder(
    column: $table.tempoMatch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$PlaylistsTableFilterComposer get playlistId {
    final $$PlaylistsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableFilterComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableFilterComposer get fromTrackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableFilterComposer get toTrackId {
    final $$TracksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableFilterComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTransitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistTransitionsTable> {
  $$PlaylistTransitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preset => $composableBuilder(
    column: $table.preset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get volumeCurve => $composableBuilder(
    column: $table.volumeCurve,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eqMode => $composableBuilder(
    column: $table.eqMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filterMode => $composableBuilder(
    column: $table.filterMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bars => $composableBuilder(
    column: $table.bars,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cueOutMs => $composableBuilder(
    column: $table.cueOutMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cueInMs => $composableBuilder(
    column: $table.cueInMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tempoMatch => $composableBuilder(
    column: $table.tempoMatch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlaylistsTableOrderingComposer get playlistId {
    final $$PlaylistsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableOrderingComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableOrderingComposer get fromTrackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableOrderingComposer get toTrackId {
    final $$TracksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableOrderingComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTransitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistTransitionsTable> {
  $$PlaylistTransitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get preset =>
      $composableBuilder(column: $table.preset, builder: (column) => column);

  GeneratedColumn<String> get volumeCurve => $composableBuilder(
    column: $table.volumeCurve,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eqMode =>
      $composableBuilder(column: $table.eqMode, builder: (column) => column);

  GeneratedColumn<String> get filterMode => $composableBuilder(
    column: $table.filterMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bars =>
      $composableBuilder(column: $table.bars, builder: (column) => column);

  GeneratedColumn<int> get cueOutMs =>
      $composableBuilder(column: $table.cueOutMs, builder: (column) => column);

  GeneratedColumn<int> get cueInMs =>
      $composableBuilder(column: $table.cueInMs, builder: (column) => column);

  GeneratedColumn<bool> get tempoMatch => $composableBuilder(
    column: $table.tempoMatch,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PlaylistsTableAnnotationComposer get playlistId {
    final $$PlaylistsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.playlistId,
      referencedTable: $db.playlists,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlaylistsTableAnnotationComposer(
            $db: $db,
            $table: $db.playlists,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableAnnotationComposer get fromTrackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fromTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TracksTableAnnotationComposer get toTrackId {
    final $$TracksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toTrackId,
      referencedTable: $db.tracks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TracksTableAnnotationComposer(
            $db: $db,
            $table: $db.tracks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlaylistTransitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistTransitionsTable,
          PlaylistTransition,
          $$PlaylistTransitionsTableFilterComposer,
          $$PlaylistTransitionsTableOrderingComposer,
          $$PlaylistTransitionsTableAnnotationComposer,
          $$PlaylistTransitionsTableCreateCompanionBuilder,
          $$PlaylistTransitionsTableUpdateCompanionBuilder,
          (PlaylistTransition, $$PlaylistTransitionsTableReferences),
          PlaylistTransition,
          PrefetchHooks Function({
            bool playlistId,
            bool fromTrackId,
            bool toTrackId,
          })
        > {
  $$PlaylistTransitionsTableTableManager(
    _$AppDatabase db,
    $PlaylistTransitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistTransitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistTransitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlaylistTransitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playlistId = const Value.absent(),
                Value<int> fromTrackId = const Value.absent(),
                Value<int> toTrackId = const Value.absent(),
                Value<String> preset = const Value.absent(),
                Value<String> volumeCurve = const Value.absent(),
                Value<String> eqMode = const Value.absent(),
                Value<String> filterMode = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> bars = const Value.absent(),
                Value<int?> cueOutMs = const Value.absent(),
                Value<int> cueInMs = const Value.absent(),
                Value<bool> tempoMatch = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlaylistTransitionsCompanion(
                id: id,
                playlistId: playlistId,
                fromTrackId: fromTrackId,
                toTrackId: toTrackId,
                preset: preset,
                volumeCurve: volumeCurve,
                eqMode: eqMode,
                filterMode: filterMode,
                durationMs: durationMs,
                bars: bars,
                cueOutMs: cueOutMs,
                cueInMs: cueInMs,
                tempoMatch: tempoMatch,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playlistId,
                required int fromTrackId,
                required int toTrackId,
                Value<String> preset = const Value.absent(),
                Value<String> volumeCurve = const Value.absent(),
                Value<String> eqMode = const Value.absent(),
                Value<String> filterMode = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> bars = const Value.absent(),
                Value<int?> cueOutMs = const Value.absent(),
                Value<int> cueInMs = const Value.absent(),
                Value<bool> tempoMatch = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PlaylistTransitionsCompanion.insert(
                id: id,
                playlistId: playlistId,
                fromTrackId: fromTrackId,
                toTrackId: toTrackId,
                preset: preset,
                volumeCurve: volumeCurve,
                eqMode: eqMode,
                filterMode: filterMode,
                durationMs: durationMs,
                bars: bars,
                cueOutMs: cueOutMs,
                cueInMs: cueInMs,
                tempoMatch: tempoMatch,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaylistTransitionsTable, PlaylistTransition>(
                    table,
                  ),
                  $$PlaylistTransitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({playlistId = false, fromTrackId = false, toTrackId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (playlistId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.playlistId,
                            referencedTable:
                                $$PlaylistTransitionsTableReferences
                                    ._playlistIdTable(db),
                            referencedColumn:
                                $$PlaylistTransitionsTableReferences
                                    ._playlistIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (fromTrackId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fromTrackId,
                            referencedTable:
                                $$PlaylistTransitionsTableReferences
                                    ._fromTrackIdTable(db),
                            referencedColumn:
                                $$PlaylistTransitionsTableReferences
                                    ._fromTrackIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (toTrackId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toTrackId,
                            referencedTable:
                                $$PlaylistTransitionsTableReferences
                                    ._toTrackIdTable(db),
                            referencedColumn:
                                $$PlaylistTransitionsTableReferences
                                    ._toTrackIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PlaylistTransitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistTransitionsTable,
      PlaylistTransition,
      $$PlaylistTransitionsTableFilterComposer,
      $$PlaylistTransitionsTableOrderingComposer,
      $$PlaylistTransitionsTableAnnotationComposer,
      $$PlaylistTransitionsTableCreateCompanionBuilder,
      $$PlaylistTransitionsTableUpdateCompanionBuilder,
      (PlaylistTransition, $$PlaylistTransitionsTableReferences),
      PlaylistTransition,
      PrefetchHooks Function({
        bool playlistId,
        bool fromTrackId,
        bool toTrackId,
      })
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TracksTableTableManager get tracks =>
      $$TracksTableTableManager(_db, _db.tracks);
  $$PlaylistsTableTableManager get playlists =>
      $$PlaylistsTableTableManager(_db, _db.playlists);
  $$PlaylistTracksTableTableManager get playlistTracks =>
      $$PlaylistTracksTableTableManager(_db, _db.playlistTracks);
  $$PlayEventsTableTableManager get playEvents =>
      $$PlayEventsTableTableManager(_db, _db.playEvents);
  $$MusicFoldersTableTableManager get musicFolders =>
      $$MusicFoldersTableTableManager(_db, _db.musicFolders);
  $$LyricsTableTableManager get lyrics =>
      $$LyricsTableTableManager(_db, _db.lyrics);
  $$ArtistBiosTableTableManager get artistBios =>
      $$ArtistBiosTableTableManager(_db, _db.artistBios);
  $$AlbumInfosTableTableManager get albumInfos =>
      $$AlbumInfosTableTableManager(_db, _db.albumInfos);
  $$ScrobbleQueueTableTableManager get scrobbleQueue =>
      $$ScrobbleQueueTableTableManager(_db, _db.scrobbleQueue);
  $$ExploreCacheTableTableManager get exploreCache =>
      $$ExploreCacheTableTableManager(_db, _db.exploreCache);
  $$DownloadQueueTableTableManager get downloadQueue =>
      $$DownloadQueueTableTableManager(_db, _db.downloadQueue);
  $$PlaylistMixConfigsTableTableManager get playlistMixConfigs =>
      $$PlaylistMixConfigsTableTableManager(_db, _db.playlistMixConfigs);
  $$PlaylistTransitionsTableTableManager get playlistTransitions =>
      $$PlaylistTransitionsTableTableManager(_db, _db.playlistTransitions);
}
