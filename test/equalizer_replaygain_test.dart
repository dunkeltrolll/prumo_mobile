import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:prumo_mobile/core/utils/playback_rules.dart';
import 'package:prumo_mobile/data/scanner/replay_gain_reader.dart';
import 'package:prumo_mobile/domain/models/equalizer_settings.dart';
import 'package:prumo_mobile/domain/models/playback_settings.dart';

Uint8List _uint32BE(int v) => Uint8List.fromList([
      (v >> 24) & 0xFF,
      (v >> 16) & 0xFF,
      (v >> 8) & 0xFF,
      v & 0xFF,
    ]);

Uint8List _uint32LE(int v) => Uint8List.fromList([
      v & 0xFF,
      (v >> 8) & 0xFF,
      (v >> 16) & 0xFF,
      (v >> 24) & 0xFF,
    ]);

Uint8List _synchsafe32(int v) => Uint8List.fromList([
      (v >> 21) & 0x7F,
      (v >> 14) & 0x7F,
      (v >> 7) & 0x7F,
      v & 0x7F,
    ]);

Uint8List _buildId3v23Txxx(Map<String, String> entries) {
  final frames = BytesBuilder();
  for (final e in entries.entries) {
    final payload = BytesBuilder()
      ..addByte(3) // UTF-8
      ..add(utf8.encode(e.key))
      ..addByte(0)
      ..add(utf8.encode(e.value));
    final body = payload.takeBytes();
    frames
      ..add(ascii.encode('TXXX'))
      ..add(_uint32BE(body.length))
      ..add([0, 0])
      ..add(body);
  }
  final framesBytes = frames.takeBytes();
  final header = BytesBuilder()
    ..add(ascii.encode('ID3'))
    ..add([3, 0, 0]) // v2.3, flags=0
    ..add(_synchsafe32(framesBytes.length))
    ..add(framesBytes);
  return header.takeBytes();
}

Uint8List _buildVorbisCommentBlock(List<String> comments) {
  final b = BytesBuilder();
  final vendor = utf8.encode('prumo-test');
  b
    ..add(_uint32LE(vendor.length))
    ..add(vendor)
    ..add(_uint32LE(comments.length));
  for (final c in comments) {
    final encoded = utf8.encode(c);
    b
      ..add(_uint32LE(encoded.length))
      ..add(encoded);
  }
  return b.takeBytes();
}

void main() {
  group('EqualizerSettings pré-amp automático', () {
    test('Flat e bandas negativas mantêm pré-amp em 0 dB', () {
      expect(EqualizerSettings.computePreAmpDb(EqualizerSettings.flatBands), 0);
      expect(
        EqualizerSettings.computePreAmpDb([-6, -3, 0, -2, -1, 0, 0, 0, 0, 0]),
        0,
      );
    });

    test('Pré-amp compensa exatamente o maior reforço positivo', () {
      expect(
        EqualizerSettings.computePreAmpDb([6, 5, 4, 2, 0, 0, 0, 0, 0, 0]),
        -6.0,
      );
      expect(
        EqualizerSettings.computePreAmpDb([-2, 3.5, 8.0, 1, 0, 0, 0, 0, 0, 0]),
        -8.0,
      );
    });

    test('Padrão do equalizador é desligado e Flat', () {
      const eq = EqualizerSettings();
      expect(eq.enabled, isFalse);
      expect(eq.presetId, EqualizerSettings.presetFlatId);
      expect(eq.bandsDb, EqualizerSettings.flatBands);
      expect(eq.preAmpDb, 0.0);
    });
  });

  group('PlaybackRules.computeReplayGainAdjustment', () {
    test('Desligado ou sem tag não altera o volume', () {
      final off = PlaybackRules.computeReplayGainAdjustment(
        mode: ReplayGainMode.off,
        trackGainDb: -6.0,
        trackPeak: 0.95,
      );
      expect(off.volumeScale, 1.0);
      expect(off.boostDb, 0.0);

      final missing = PlaybackRules.computeReplayGainAdjustment(
        mode: ReplayGainMode.track,
        trackGainDb: null,
      );
      expect(missing.volumeScale, 1.0);
      expect(missing.boostDb, 0.0);
    });

    test('Ganho negativo atenua o volume proporcionalmente (-6 dB ≈ 0.5)', () {
      final adj = PlaybackRules.computeReplayGainAdjustment(
        mode: ReplayGainMode.track,
        trackGainDb: -6.0206,
        trackPeak: 0.98,
      );
      expect(adj.volumeScale, closeTo(0.5, 0.01));
      expect(adj.boostDb, 0.0);
    });

    test('Ganho positivo respeita o limite de pico para evitar distorção', () {
      // +6 dB pediria ganho linear 2.0, mas pico 0.8 limita a 1/0.8 = 1.25 (~+1.94 dB).
      final adj = PlaybackRules.computeReplayGainAdjustment(
        mode: ReplayGainMode.album,
        albumGainDb: 6.0,
        albumPeak: 0.8,
        supportsPositiveBoost: true,
      );
      expect(adj.volumeScale, 1.0);
      expect(adj.boostDb, closeTo(1.94, 0.05));
    });
  });

  group('ReplayGainTagReader', () {
    test('Lê tags ReplayGain de frames ID3v2.3 TXXX', () {
      final bytes = _buildId3v23Txxx({
        'REPLAYGAIN_TRACK_GAIN': '-6.42 dB',
        'REPLAYGAIN_TRACK_PEAK': '0.988123',
        'REPLAYGAIN_ALBUM_GAIN': '-7.10 dB',
        'REPLAYGAIN_ALBUM_PEAK': '1.000000',
      });
      final tags = ReplayGainTagReader.parseId3v2(bytes);
      expect(tags.trackGainDb, closeTo(-6.42, 0.001));
      expect(tags.trackPeak, closeTo(0.988123, 0.0001));
      expect(tags.albumGainDb, closeTo(-7.10, 0.001));
      expect(tags.albumPeak, closeTo(1.0, 0.0001));
    });

    test('Lê tags ReplayGain de Vorbis Comments (FLAC/OGG/Opus)', () {
      final block = _buildVorbisCommentBlock([
        'ARTIST=Teste',
        'replaygain_track_gain=+1.50 dB',
        'replaygain_track_peak=0.75',
        'REPLAYGAIN_ALBUM_GAIN=-2.25 dB',
        'REPLAYGAIN_ALBUM_PEAK=0.92',
      ]);
      final tags = ReplayGainTagReader.parseVorbisCommentBlock(block);
      expect(tags.trackGainDb, closeTo(1.5, 0.001));
      expect(tags.trackPeak, closeTo(0.75, 0.001));
      expect(tags.albumGainDb, closeTo(-2.25, 0.001));
      expect(tags.albumPeak, closeTo(0.92, 0.001));
    });
  });
}
