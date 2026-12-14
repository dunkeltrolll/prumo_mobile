import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:prumo_mobile/core/utils/playback_rules.dart';
import 'package:prumo_mobile/data/audio/player_service.dart';
import 'package:prumo_mobile/data/repositories/settings_repository.dart';
import 'package:prumo_mobile/domain/models/playback_settings.dart';
import 'package:prumo_mobile/domain/models/track.dart';

Track _track({
  required int id,
  required String artist,
  required String album,
  required String title,
  int? discNumber,
  int? trackNumber,
  int? year,
}) =>
    Track(
      id: id,
      path: '/music/$id.mp3',
      title: title,
      artist: artist,
      album: album,
      durationMs: 180000,
      codec: 'MP3',
      discNumber: discNumber,
      trackNumber: trackNumber,
      year: year,
    );

void main() {
  group('PlaybackRules.computePlayThresholdMs', () {
    test('modo segundos usa o valor limitado entre 5 e 600 s', () {
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.seconds,
          secondsValue: 60,
          percentValue: 50,
          trackDurationMs: 240000,
        ),
        60000,
      );
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.seconds,
          secondsValue: 1,
          percentValue: 50,
          trackDurationMs: 240000,
        ),
        5000,
      );
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.seconds,
          secondsValue: 999,
          percentValue: 50,
          trackDurationMs: 240000,
        ),
        600000,
      );
    });

    test('modo porcentagem calcula corretamente sobre a duração', () {
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.percentage,
          secondsValue: 60,
          percentValue: 50,
          trackDurationMs: 200000,
        ),
        100000,
      );
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.percentage,
          secondsValue: 60,
          percentValue: 25,
          trackDurationMs: 240000,
        ),
        60000,
      );
    });

    test('modo porcentagem usa segundos como fallback quando duração é desconhecida',
        () {
      expect(
        PlaybackRules.computePlayThresholdMs(
          mode: PlayCountMode.percentage,
          secondsValue: 45,
          percentValue: 50,
          trackDurationMs: 0,
        ),
        45000,
      );
    });
  });

  group('PlaybackRules.shuffleTracks', () {
    final library = [
      _track(id: 1, artist: 'A', album: 'A1', title: 'T2', trackNumber: 2, year: 2000),
      _track(id: 2, artist: 'A', album: 'A1', title: 'T1', trackNumber: 1, year: 2000),
      _track(id: 3, artist: 'A', album: 'A2', title: 'T1', trackNumber: 1, year: 2005),
      _track(id: 4, artist: 'B', album: 'B1', title: 'T2', trackNumber: 2, year: 1999),
      _track(id: 5, artist: 'B', album: 'B1', title: 'T1', trackNumber: 1, year: 1999),
    ];

    test('por álbum mantém cada álbum contíguo e em ordem de faixa', () {
      final res = PlaybackRules.shuffleTracks(
        library,
        ShuffleScope.album,
        random: math.Random(42),
      );
      expect(res.length, library.length);

      // Encontra a posição de A1 (faixas 2 e 1) e garante ordem 1 -> 2 e contiguidade.
      final idxA1T1 = res.indexWhere((t) => t.id == 2);
      final idxA1T2 = res.indexWhere((t) => t.id == 1);
      expect(idxA1T2, idxA1T1 + 1);

      final idxB1T1 = res.indexWhere((t) => t.id == 5);
      final idxB1T2 = res.indexWhere((t) => t.id == 4);
      expect(idxB1T2, idxB1T1 + 1);
    });

    test('por artista mantém a discografia contígua em ordem de ano/álbum/faixa', () {
      final res = PlaybackRules.shuffleTracks(
        library,
        ShuffleScope.artist,
        random: math.Random(7),
      );
      expect(res.length, library.length);

      final artistAIds = res.where((t) => t.artist == 'A').map((t) => t.id).toList();
      expect(artistAIds, [2, 1, 3]);

      final firstA = res.indexWhere((t) => t.artist == 'A');
      expect(res.sublist(firstA, firstA + 3).every((t) => t.artist == 'A'), isTrue);
    });
  });

  group('PlaybackRules.formatBitrateSampleRate', () {
    test('formata bitrate + sampleRate, somente bitrate, somente sampleRate e vazio', () {
      expect(
        PlaybackRules.formatBitrateSampleRate(bitrate: 320, sampleRate: 44100),
        '320 kbps · 44,1 kHz',
      );
      expect(
        PlaybackRules.formatBitrateSampleRate(bitrate: 192, sampleRate: null),
        '192 kbps',
      );
      expect(
        PlaybackRules.formatBitrateSampleRate(bitrate: null, sampleRate: 48000),
        '48 kHz',
      );
      expect(
        PlaybackRules.formatBitrateSampleRate(bitrate: null, sampleRate: null),
        isNull,
      );
    });
  });

  group('PlaybackRules.formatBytesPtBr', () {
    test('formata bytes, KB e MB em pt-BR', () {
      expect(PlaybackRules.formatBytesPtBr(0), '0 B');
      expect(PlaybackRules.formatBytesPtBr(512), '512 B');
      expect(PlaybackRules.formatBytesPtBr(1536), '1,5 KB');
      expect(PlaybackRules.formatBytesPtBr(2 * 1024 * 1024), '2,0 MB');
    });
  });

  group('PlaybackRules.computeSleepRemaining', () {
    test('calcula tempo restante a partir do horário absoluto de término', () {
      final now = DateTime(2026, 11, 26, 20, 0, 0);
      final endsAt = now.add(const Duration(minutes: 14, seconds: 16));
      expect(
        PlaybackRules.computeSleepRemaining(endsAt: endsAt, now: now),
        const Duration(minutes: 14, seconds: 16),
      );
    });

    test('retorna Duration.zero quando já passou do horário e null sem timer', () {
      final now = DateTime(2026, 11, 26, 20, 30, 0);
      final past = now.subtract(const Duration(seconds: 12));
      expect(
        PlaybackRules.computeSleepRemaining(endsAt: past, now: now),
        Duration.zero,
      );
      expect(
        PlaybackRules.computeSleepRemaining(endsAt: null, now: now),
        isNull,
      );
    });

    test('SleepTimerState diferencia snapshots de segundos consecutivos', () {
      final endsAt = DateTime(2026, 11, 26, 20, 15, 0);
      final s1 = SleepTimerState(
        endsAt: endsAt,
        selectedMinutes: 15,
        remaining: const Duration(minutes: 14, seconds: 59),
      );
      final s2 = SleepTimerState(
        endsAt: endsAt,
        selectedMinutes: 15,
        remaining: const Duration(minutes: 14, seconds: 58),
      );
      expect(s1 == s2, isFalse);
      expect(s1.remainingSeconds, 899);
      expect(s2.remainingSeconds, 898);
    });
  });

  group('Gapless em PlaybackSettings / SettingsRepository', () {
    test('gaplessEnabled vem ligado por padrão e persiste ao desligar', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);

      final initial = repo.loadPlayback();
      expect(initial.gaplessEnabled, isTrue);

      await repo.savePlayback(initial.copyWith(gaplessEnabled: false));
      expect(repo.loadPlayback().gaplessEnabled, isFalse);
    });
  });
}
