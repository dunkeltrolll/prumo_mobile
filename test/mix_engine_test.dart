import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prumo_mobile/core/utils/camelot_wheel.dart';
import 'package:prumo_mobile/data/db/app_database.dart' as db;
import 'package:prumo_mobile/data/repositories/mix_repository.dart';
import 'package:prumo_mobile/data/repositories/playlist_repository.dart';
import 'package:prumo_mobile/data/repositories/settings_repository.dart';
import 'package:prumo_mobile/data/repositories/track_repository.dart';
import 'package:prumo_mobile/data/scanner/dj_tag_reader.dart';
import 'package:prumo_mobile/domain/models/playback_settings.dart';
import 'package:prumo_mobile/domain/models/playlist_mix.dart';
import 'package:prumo_mobile/domain/models/track.dart';
import 'package:prumo_mobile/features/profile/retrospective_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Track _fakeTrack({
  required int id,
  double? bpm,
  String? key,
  int durationMs = 200000,
}) =>
    Track(
      id: id,
      path: '/music/$id.mp3',
      title: 'Track $id',
      artist: 'Artist',
      album: 'Album',
      durationMs: durationMs,
      codec: 'MP3',
      bpm: bpm,
      musicalKey: key,
    );

Uint8List _buildId3v23(List<(String id, String text)> frames) {
  final body = BytesBuilder();
  for (final (id, text) in frames) {
    final textBytes = utf8.encode(text);
    final framePayload = Uint8List(1 + textBytes.length);
    framePayload[0] = 3; // UTF-8
    framePayload.setRange(1, framePayload.length, textBytes);

    body.add(ascii.encode(id));
    final sz = framePayload.length;
    body.add([(sz >> 24) & 0xFF, (sz >> 16) & 0xFF, (sz >> 8) & 0xFF, sz & 0xFF]);
    body.add([0, 0]); // flags
    body.add(framePayload);
  }
  final payload = body.toBytes();
  final size = payload.length;
  final header = Uint8List.fromList([
    0x49, 0x44, 0x33, // ID3
    3, 0, // v2.3.0
    0, // flags
    (size >> 21) & 0x7F,
    (size >> 14) & 0x7F,
    (size >> 7) & 0x7F,
    size & 0x7F,
  ]);
  return Uint8List.fromList([...header, ...payload]);
}

Uint8List _buildVorbisCommentBlock(List<String> comments) {
  final b = BytesBuilder();
  void addLe32(int v) =>
      b.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
  final vendor = utf8.encode('prumo');
  addLe32(vendor.length);
  b.add(vendor);
  addLe32(comments.length);
  for (final c in comments) {
    final bytes = utf8.encode(c);
    addLe32(bytes.length);
    b.add(bytes);
  }
  return b.toBytes();
}

void main() {
  group('CamelotWheel', () {
    test('normaliza notação padrão, Open Key e Camelot', () {
      expect(CamelotWheel.toCamelot('Am'), '8A');
      expect(CamelotWheel.toCamelot('C'), '8B');
      expect(CamelotWheel.toCamelot('F#m'), '11A');
      expect(CamelotWheel.toCamelot('Gb'), '2B');
      expect(CamelotWheel.toCamelot('D minor'), '7A');
      expect(CamelotWheel.toCamelot('E major'), '12B');
      expect(CamelotWheel.toCamelot('08A'), '8A');
      expect(CamelotWheel.toCamelot('1m'), '8A');
      expect(CamelotWheel.toCamelot('1d'), '8B');
      expect(CamelotWheel.toCamelot('invalido'), isNull);
    });

    test('avalia compatibilidade harmônica circular (12A <-> 1A)', () {
      expect(
        CamelotWheel.compatibility('8A', '8A'),
        CamelotCompatibility.perfect,
      );
      expect(
        CamelotWheel.compatibility('8A', '8B'),
        CamelotCompatibility.harmonic,
      );
      expect(
        CamelotWheel.compatibility('12A', '1A'),
        CamelotCompatibility.harmonic,
      );
      expect(
        CamelotWheel.compatibility('8A', '10A'),
        CamelotCompatibility.energyBoost,
      );
      expect(
        CamelotWheel.compatibility('8A', '2B'),
        CamelotCompatibility.neutral,
      );
    });

    test('sortForMix ordena faixas por proximidade de BPM e harmonia', () {
      final t1 = _fakeTrack(id: 1, bpm: 128, key: '8A');
      final t2 = _fakeTrack(id: 2, bpm: 95, key: '3B');
      final t3 = _fakeTrack(id: 3, bpm: 126, key: '9A');
      final t4 = _fakeTrack(id: 4, bpm: 97, key: '4B');

      final sorted = CamelotWheel.sortForMix([t1, t2, t3, t4]);
      // Deve começar em 95 BPM (menor), seguir para 97 BPM (4B), depois 126/128.
      expect(sorted.map((t) => t.id).toList(), [2, 4, 3, 1]);
    });
  });

  group('DjTagReader', () {
    test('lê TBPM e TKEY em ID3v2.3', () {
      final bytes = _buildId3v23([('TBPM', '128'), ('TKEY', 'Am')]);
      final tags = DjTagReader.parseId3v2(bytes);
      expect(tags.bpm, 128.0);
      expect(tags.musicalKey, '8A');
    });

    test('lê BPM e INITIALKEY em Vorbis Comments', () {
      final block = _buildVorbisCommentBlock(['BPM=124.5', 'INITIALKEY=9B']);
      final tags = DjTagReader.parseVorbisCommentBlock(block);
      expect(tags.bpm, 124.5);
      expect(tags.musicalKey, '9B');
    });

    test('ignora BPM fora de faixa válida', () {
      final bytes = _buildId3v23([('TBPM', '999'), ('TKEY', 'invalid')]);
      final tags = DjTagReader.parseId3v2(bytes);
      expect(tags.bpm, isNull);
      expect(tags.musicalKey, isNull);
    });
  });

  group('MixCurveMath', () {
    test('todas as curvas respeitam extremos e limites [0, 1]', () {
      for (final curve in MixVolumeCurve.values) {
        final (out0, in0) = MixCurveMath.evaluateVolumes(curve: curve, t: 0.0);
        final (outMid, inMid) =
            MixCurveMath.evaluateVolumes(curve: curve, t: 0.5);
        final (out1, in1) = MixCurveMath.evaluateVolumes(curve: curve, t: 1.0);

        expect(out0, closeTo(1.0, 0.001));
        expect(in0, closeTo(0.0, 0.001));
        expect(outMid, inInclusiveRange(0.0, 1.0));
        expect(inMid, inInclusiveRange(0.0, 1.0));
        expect(out1, closeTo(0.0, 0.001));
        expect(in1, closeTo(1.0, 0.001));
      }
    });

    test('resolveAutoTransition adapta preset conforme diferença de BPM', () {
      final a = _fakeTrack(id: 1, bpm: 124, key: '8A');
      final bClose = _fakeTrack(id: 2, bpm: 126, key: '9A');
      final bMod = _fakeTrack(id: 3, bpm: 134, key: '9A');
      final bFar = _fakeTrack(id: 4, bpm: 90, key: '2B');

      expect(
        MixCurveMath.resolveAutoTransition(playlistId: 1, from: a, to: bClose)
            .preset,
        MixPreset.blend,
      );
      expect(
        MixCurveMath.resolveAutoTransition(playlistId: 1, from: a, to: bMod)
            .preset,
        MixPreset.rise,
      );
      expect(
        MixCurveMath.resolveAutoTransition(playlistId: 1, from: a, to: bFar)
            .preset,
        MixPreset.fade,
      );
    });

    test('computeTriggerPositionMs respeita cueOut e faixas curtas', () {
      expect(
        MixCurveMath.computeTriggerPositionMs(
          trackDurationMs: 2000,
          transitionDurationMs: 6000,
        ),
        -1,
      );
      expect(
        MixCurveMath.computeTriggerPositionMs(
          trackDurationMs: 180000,
          transitionDurationMs: 8000,
        ),
        172000,
      );
      expect(
        MixCurveMath.computeTriggerPositionMs(
          trackDurationMs: 180000,
          transitionDurationMs: 8000,
          cueOutMs: 150000,
        ),
        150000,
      );
    });
  });

  group('MixRepository (SQLite v11)', () {
    late db.AppDatabase database;
    late MixRepository mixRepo;
    late PlaylistRepository playlistRepo;
    late TrackRepository trackRepo;

    setUp(() {
      database = db.AppDatabase(NativeDatabase.memory());
      mixRepo = MixRepository(database);
      playlistRepo = PlaylistRepository(database);
      trackRepo = TrackRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('persiste config, transições personalizadas e metadados DJ', () async {
      final playlistId = await playlistRepo.createPlaylist('Set Noite');
      await trackRepo.upsertBatch([
        db.TracksCompanion.insert(
          path: '/music/a.mp3',
          title: 'A',
          artist: 'DJ',
          album: 'Alb',
          codec: 'MP3',
          durationMs: const Value(200000),
          bpm: const Value(124.0),
          musicalKey: const Value('8A'),
        ),
        db.TracksCompanion.insert(
          path: '/music/b.mp3',
          title: 'B',
          artist: 'DJ',
          album: 'Alb',
          codec: 'MP3',
          durationMs: const Value(210000),
        ),
      ]);
      final tracks = await trackRepo.getAll();
      expect(tracks.length, 2);
      expect(tracks.first.bpm, 124.0);
      expect(tracks.first.musicalKey, '8A');

      // Atualiza BPM/Tom da segunda faixa.
      await mixRepo.updateTrackDjMetadata(
        trackId: tracks[1].id,
        bpm: 126.0,
        musicalKey: '9A',
      );
      final refreshedB = await trackRepo.getById(tracks[1].id);
      expect(refreshedB?.bpm, 126.0);
      expect(refreshedB?.musicalKey, '9A');

      // Desligado inicialmente -> loadActiveSession retorna null.
      expect(await mixRepo.loadActiveSession(playlistId), isNull);

      // Liga Mix em modo custom + salva transição personalizada.
      await mixRepo.saveConfig(
        PlaylistMixConfig(
          playlistId: playlistId,
          enabled: true,
          mode: MixMode.custom,
          defaultPreset: MixPreset.rise,
          defaultDurationMs: 7000,
        ),
      );
      await mixRepo.saveTransition(
        PlaylistTransition(
          playlistId: playlistId,
          fromTrackId: tracks[0].id,
          toTrackId: tracks[1].id,
          preset: MixPreset.overlap,
          volumeCurve: MixVolumeCurve.overlap,
          eqMode: MixEqMode.bassSwap,
          filterMode: MixFilterMode.lowPassOut,
          durationMs: 9000,
          bars: 8,
          cueOutMs: 185000,
          cueInMs: 4000,
        ),
      );

      final session = await mixRepo.loadActiveSession(playlistId);
      expect(session, isNotNull);
      expect(session!.config.enabled, isTrue);
      expect(session.config.mode, MixMode.custom);

      final resolved = session.resolveTransition(tracks[0], refreshedB!);
      expect(resolved.preset, MixPreset.overlap);
      expect(resolved.durationMs, 9000);
      expect(resolved.cueOutMs, 185000);
      expect(resolved.cueInMs, 4000);

      // Desligar mantém configurações salvas, mas loadActiveSession retorna null.
      await mixRepo.setEnabled(playlistId, false);
      expect(await mixRepo.loadActiveSession(playlistId), isNull);
      final cfgAfter = await mixRepo.getConfig(playlistId);
      expect(cfgAfter.mode, MixMode.custom);
      expect(cfgAfter.defaultPreset, MixPreset.rise);

      // Reordenação harmônica persiste nova ordem na playlist.
      await playlistRepo.addTrack(playlistId, tracks[0].id);
      await playlistRepo.addTrack(playlistId, tracks[1].id);
      await playlistRepo.reorderTracks(playlistId, [tracks[1].id, tracks[0].id]);
      final reordered =
          await playlistRepo.watchPlaylistTracks(playlistId).first;
      expect(reordered.map((t) => t.id).toList(), [tracks[1].id, tracks[0].id]);
    });

    test('Retrospectiva agrega plays, tempo, artista, álbum e top faixas', () async {
      await trackRepo.upsertBatch([
        db.TracksCompanion.insert(
          path: '/music/r1.mp3',
          title: 'Musica Um',
          artist: 'Banda X',
          album: 'Disco 1',
          codec: 'MP3',
          durationMs: const Value(180000),
        ),
        db.TracksCompanion.insert(
          path: '/music/r2.mp3',
          title: 'Musica Dois',
          artist: 'Banda Y',
          album: 'Disco 2',
          codec: 'FLAC',
          durationMs: const Value(240000),
        ),
      ]);
      final tracks = await trackRepo.getAll();
      await trackRepo.incrementPlayCount(tracks[0].id);
      await trackRepo.incrementPlayCount(tracks[0].id);
      await trackRepo.incrementPlayCount(tracks[1].id);

      final summary = await computeRetrospective(
        database,
        RetrospectivePeriod.last30Days,
      );
      expect(summary.totalPlays, 3);
      expect(summary.uniqueTracks, 2);
      expect(summary.totalDurationMs, 600000);
      expect(summary.topArtist, 'Banda X');
      expect(summary.topAlbum, 'Disco 1');
      expect(summary.topTracks.first.title, 'Musica Um');
      expect(summary.buildShareText('Últimos 30 dias'), contains('Banda X'));
      expect(RetrospectiveSummary.formatListeningTime(600000), '10 min');
      expect(RetrospectiveSummary.formatListeningTime(5400000), '1h 30min');
    });
  });

  group('Mix Parte 3 DSP & Crossfade global', () {
    test('evaluateEqAndFilterOffsets gera cortes seguros em [-30, 0] dB', () {
      final (outBass, inBass) = MixCurveMath.evaluateEqAndFilterOffsets(
        eqMode: MixEqMode.bassSwap,
        filterMode: MixFilterMode.lowPassOut,
        t: 0.5,
      );
      expect(outBass.length, 10);
      expect(inBass.length, 10);
      // Graves da saída atenuados no meio da transição.
      expect(outBass[0], lessThan(-10.0));
      // Agudos da saída atenuados pelo lowPassOut.
      expect(outBass[9], lessThan(-10.0));
      for (var i = 0; i < 10; i++) {
        expect(outBass[i], inInclusiveRange(-30.0, 0.0));
        expect(inBass[i], inInclusiveRange(-30.0, 0.0));
      }
    });

    test('evaluateTempoMatchSpeeds respeita limite seguro ±6%', () {
      final (out0, in0) = MixCurveMath.evaluateTempoMatchSpeeds(
        fromBpm: 120,
        toBpm: 126,
        tempoMatch: true,
        t: 0.0,
      );
      final (out1, in1) = MixCurveMath.evaluateTempoMatchSpeeds(
        fromBpm: 120,
        toBpm: 126,
        tempoMatch: true,
        t: 1.0,
      );
      expect(out0, closeTo(1.0, 0.001));
      expect(in0, inInclusiveRange(0.94, 0.97));
      expect(out1, inInclusiveRange(1.03, 1.06));
      expect(in1, closeTo(1.0, 0.001));

      // Diferença grande (>8%) não distorce velocidade.
      final (farOut, farIn) = MixCurveMath.evaluateTempoMatchSpeeds(
        fromBpm: 90,
        toBpm: 130,
        tempoMatch: true,
        t: 0.5,
      );
      expect(farOut, 1.0);
      expect(farIn, 1.0);
    });

    test('crossfadeSeconds persiste em SettingsRepository com clamp 0..12', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);
      expect(repo.loadPlayback().crossfadeSeconds, 0);

      await repo.savePlayback(const PlaybackSettings(crossfadeSeconds: 6));
      expect(repo.loadPlayback().crossfadeSeconds, 6);

      await repo.savePlayback(const PlaybackSettings(crossfadeSeconds: 99));
      expect(repo.loadPlayback().crossfadeSeconds, 12);
    });
  });
}
