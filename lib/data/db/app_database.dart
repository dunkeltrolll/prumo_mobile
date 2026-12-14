import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Tabela principal de faixas indexadas.
class Tracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get albumArtist => text().nullable()();
  TextColumn get album => text()();
  IntColumn get year => integer().nullable()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get discNumber => integer().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  TextColumn get codec => text()();
  IntColumn get bitrate => integer().nullable()();
  IntColumn get sampleRate => integer().nullable()();
  RealColumn get rgTrackGainDb => real().nullable()();
  RealColumn get rgTrackPeak => real().nullable()();
  RealColumn get rgAlbumGainDb => real().nullable()();
  RealColumn get rgAlbumPeak => real().nullable()();
  RealColumn get bpm => real().nullable()();
  TextColumn get musicalKey => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  IntColumn get dominantColor => integer().nullable()();
  IntColumn get playCount => integer().withDefault(const Constant(0))();
  IntColumn get lastfmPlayCount => integer().withDefault(const Constant(0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get source => text().withDefault(const Constant('local'))();
  TextColumn get onlineId => text().nullable()();
  TextColumn get pageUrl => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();
  BoolColumn get metadataEdited =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Playlists criadas pelo usuário (Parte 2 da Etapa 3 + detalhes estilo Spotify na v12).
class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Faixas pertencentes a uma playlist, com ordem explícita.
class PlaylistTracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
}

/// Histórico de execuções para a playlist automática "Mais tocadas no mês".
class PlayEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Pastas de música adicionadas pelo usuário (Configurações > Biblioteca).
class MusicFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Cache local de letras (embutidas, .lrc ou LRCLIB).
class Lyrics extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get trackId =>
      integer().unique().references(Tracks, #id, onDelete: KeyAction.cascade)();
  TextColumn get syncedLrc => text().nullable()();
  TextColumn get plainText => text().nullable()();
  TextColumn get source => text()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get notFoundUntil => dateTime().nullable()();
}

/// Cache local de biografia de artistas (TTL 30 dias).
class ArtistBios extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get artistKey => text().unique()();
  TextColumn get artistName => text()();
  TextColumn get bioText => text().nullable()();
  TextColumn get translatedPt => text().nullable()();
  DateTimeColumn get translatedAt => dateTime().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  IntColumn get listeners => integer().nullable()();
  IntColumn get playcount => integer().nullable()();
  TextColumn get similarJson => text().withDefault(const Constant('[]'))();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Cache local de informações de álbuns (TTL 30 dias).
class AlbumInfos extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get albumKey => text().unique()();
  TextColumn get artistName => text()();
  TextColumn get albumName => text()();
  TextColumn get summary => text().nullable()();
  TextColumn get translatedPt => text().nullable()();
  DateTimeColumn get translatedAt => dateTime().nullable()();
  TextColumn get tagsJson => text().withDefault(const Constant('[]'))();
  IntColumn get listeners => integer().nullable()();
  IntColumn get playcount => integer().nullable()();
  TextColumn get source => text().nullable()();
  TextColumn get sourceUrl => text().nullable()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Fila offline de scrobbles pendentes de envio ao Last.fm.
/// Guarda apenas metadados musicais (nunca caminhos de arquivo).
class ScrobbleQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get artist => text()();
  TextColumn get title => text()();
  TextColumn get album => text()();
  IntColumn get durationSec => integer()();
  IntColumn get timestampSec => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {artist, title, timestampSec},
      ];
}

/// Cache das recomendações da aba Explorar (TTL ~12 horas).
class ExploreCache extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cacheKey => text().unique()();
  TextColumn get payloadJson => text()();
  DateTimeColumn get fetchedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Fila persistente de downloads (Etapa 6 Parte 2).
/// Sobrevive ao fechamento do app; arquivos parciais são descartados ao retomar.
class DownloadQueue extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()();
  TextColumn get onlineId => text()();
  TextColumn get pageUrl => text().nullable()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get thumbnailUrl => text().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();

  /// Status: `queued`, `downloading`, `completed`, `failed`, `cancelled`, `waiting_wifi`.
  TextColumn get status => text().withDefault(const Constant('queued'))();
  RealColumn get progress => real().withDefault(const Constant(0.0))();
  TextColumn get errorMessage => text().nullable()();
  TextColumn get localPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Configuração de Mix (transições estilo DJ) por playlist.
class PlaylistMixConfigs extends Table {
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  TextColumn get mode => text().withDefault(const Constant('auto'))();
  TextColumn get defaultPreset => text().withDefault(const Constant('blend'))();
  IntColumn get defaultDurationMs =>
      integer().withDefault(const Constant(6000))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {playlistId};
}

/// Transições personalizadas entre faixas adjacentes de uma playlist mixada.
class PlaylistTransitions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get fromTrackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  IntColumn get toTrackId =>
      integer().references(Tracks, #id, onDelete: KeyAction.cascade)();
  TextColumn get preset => text().withDefault(const Constant('blend'))();
  TextColumn get volumeCurve =>
      text().withDefault(const Constant('equalPower'))();
  TextColumn get eqMode => text().withDefault(const Constant('bassSwap'))();
  TextColumn get filterMode => text().withDefault(const Constant('none'))();
  IntColumn get durationMs => integer().withDefault(const Constant(6000))();
  IntColumn get bars => integer().nullable()();
  IntColumn get cueOutMs => integer().nullable()();
  IntColumn get cueInMs => integer().withDefault(const Constant(0))();
  BoolColumn get tempoMatch => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {playlistId, fromTrackId, toTrackId},
      ];
}

@DriftDatabase(
  tables: [
    Tracks,
    Playlists,
    PlaylistTracks,
    PlayEvents,
    MusicFolders,
    Lyrics,
    ArtistBios,
    AlbumInfos,
    ScrobbleQueue,
    ExploreCache,
    DownloadQueue,
    PlaylistMixConfigs,
    PlaylistTransitions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'prumo_library'));

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Preserva integralmente as faixas, favoritos e plays já gravados na v1.
            await m.addColumn(tracks, tracks.source);
            await m.addColumn(tracks, tracks.bitrate);
            await m.addColumn(tracks, tracks.metadataEdited);
            await m.createTable(playlists);
            await m.createTable(playlistTracks);
            await m.createTable(playEvents);
            await m.createTable(musicFolders);
          }
          if (from < 3) {
            // Preserva integralmente todos os dados da v2; apenas adiciona `lyrics`.
            await m.createTable(lyrics);
          }
          if (from < 4) {
            // Preserva todos os dados da v3; apenas adiciona tabelas de cache de biografia.
            await m.createTable(artistBios);
            await m.createTable(albumInfos);
          }
          if (from < 5) {
            // Preserva 100% dos dados existentes; adiciona contagem importada e fila offline.
            await m.addColumn(tracks, tracks.lastfmPlayCount);
            await m.createTable(scrobbleQueue);
          }
          if (from < 6) {
            // Preserva 100% dos dados existentes; adiciona colunas de cache de tradução.
            await m.addColumn(artistBios, artistBios.translatedPt);
            await m.addColumn(artistBios, artistBios.translatedAt);
            await m.addColumn(albumInfos, albumInfos.translatedPt);
            await m.addColumn(albumInfos, albumInfos.translatedAt);
          }
          if (from < 7) {
            // Preserva 100% dos dados existentes; apenas adiciona taxa de amostragem.
            await m.addColumn(tracks, tracks.sampleRate);
          }
          if (from < 8) {
            // Preserva 100% dos dados existentes; apenas adiciona tags ReplayGain.
            await m.addColumn(tracks, tracks.rgTrackGainDb);
            await m.addColumn(tracks, tracks.rgTrackPeak);
            await m.addColumn(tracks, tracks.rgAlbumGainDb);
            await m.addColumn(tracks, tracks.rgAlbumPeak);
          }
          if (from < 9) {
            // Preserva 100% dos dados existentes; adiciona metadados online e cache do Explorar.
            await m.addColumn(tracks, tracks.onlineId);
            await m.addColumn(tracks, tracks.pageUrl);
            await m.addColumn(tracks, tracks.thumbnailUrl);
            await m.createTable(exploreCache);
          }
          if (from < 10) {
            // Preserva 100% dos dados existentes; apenas adiciona fila de downloads.
            await m.createTable(downloadQueue);
          }
          if (from < 11) {
            // Preserva 100% dos dados existentes; adiciona BPM/tom e tabelas do Mix.
            await m.addColumn(tracks, tracks.bpm);
            await m.addColumn(tracks, tracks.musicalKey);
            await m.createTable(playlistMixConfigs);
            await m.createTable(playlistTransitions);
          }
          if (from < 12) {
            // Preserva 100% dos dados existentes; adiciona descrição e capa em Playlists.
            await m.addColumn(playlists, playlists.description);
            await m.addColumn(playlists, playlists.coverPath);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
