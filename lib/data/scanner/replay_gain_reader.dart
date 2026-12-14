import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Tags ReplayGain lidas diretamente do arquivo de áudio (somente leitura).
class ReplayGainTags {
  const ReplayGainTags({
    this.trackGainDb,
    this.trackPeak,
    this.albumGainDb,
    this.albumPeak,
  });

  final double? trackGainDb;
  final double? trackPeak;
  final double? albumGainDb;
  final double? albumPeak;

  bool get isEmpty =>
      trackGainDb == null &&
      trackPeak == null &&
      albumGainDb == null &&
      albumPeak == null;
}

/// Leitor leve em Dart puro para tags ReplayGain sem análise própria de áudio.
///
/// Suporta:
/// - **MP3 (ID3v2.3 / ID3v2.4):** frames `TXXX` (`REPLAYGAIN_TRACK_GAIN`,
///   `REPLAYGAIN_ALBUM_GAIN`, `REPLAYGAIN_TRACK_PEAK`, `REPLAYGAIN_ALBUM_PEAK`)
///   e `RVA2`.
/// - **FLAC / OGG Vorbis / Opus:** Vorbis Comments (`REPLAYGAIN_*` e `R128_*`).
/// - **M4A / MP4 (AAC/ALAC):** átomos freeform `----` de ReplayGain.
abstract final class ReplayGainTagReader {
  /// Lê apenas o cabeçalho de metadados de [file] (até 512 KB) para extrair
  /// tags ReplayGain sem carregar o arquivo inteiro na memória.
  static ReplayGainTags readFile(File file) {
    RandomAccessFile? raf;
    try {
      if (!file.existsSync()) return const ReplayGainTags();
      raf = file.openSync(mode: FileMode.read);
      final fileLen = raf.lengthSync();
      if (fileLen < 16) return const ReplayGainTags();

      // Lê um cabeçalho inicial (suficiente para ID3v2, FLAC, OGG/Opus e moov no início).
      final headSize = fileLen < 512 * 1024 ? fileLen : 512 * 1024;
      final head = raf.readSync(headSize);

      if (_startsWithAscii(head, 'ID3')) {
        return parseId3v2(head);
      }
      if (_startsWithAscii(head, 'fLaC')) {
        return parseFlac(head);
      }
      if (_startsWithAscii(head, 'OggS')) {
        return parseOgg(head);
      }
      if (head.length >= 8 && _matchesAscii(head, 4, 'ftyp')) {
        // Em alguns M4A o átomo `moov`/`meta` fica no final do arquivo.
        final fromHead = parseMp4(head);
        if (!fromHead.isEmpty || fileLen <= headSize) return fromHead;
        final tailSize = fileLen < 256 * 1024 ? fileLen : 256 * 1024;
        raf.setPositionSync(fileLen - tailSize);
        final tail = raf.readSync(tailSize);
        return parseMp4(tail);
      }
    } catch (_) {
      // Arquivo corrompido ou inacessível: retorna vazio com segurança.
    } finally {
      try {
        raf?.closeSync();
      } catch (_) {}
    }
    return const ReplayGainTags();
  }

  /// Faz parse de tags ReplayGain em um cabeçalho ID3v2 (v2.3 ou v2.4).
  static ReplayGainTags parseId3v2(Uint8List bytes) {
    if (bytes.length < 10 || !_startsWithAscii(bytes, 'ID3')) {
      return const ReplayGainTags();
    }
    final version = bytes[3];
    if (version != 3 && version != 4) return const ReplayGainTags();
    final flags = bytes[5];
    final tagSize = _synchsafe32(bytes, 6);
    final limit = (10 + tagSize).clamp(10, bytes.length);

    var pos = 10;
    // Pula cabeçalho estendido, se presente.
    if ((flags & 0x40) != 0 && pos + 4 <= limit) {
      final extSize =
          version == 4 ? _synchsafe32(bytes, pos) : _uint32BE(bytes, pos);
      pos += version == 4 ? extSize : (4 + extSize);
    }

    final acc = _TagAccumulator();

    while (pos + 10 <= limit) {
      if (bytes[pos] == 0) break; // Padding
      final frameId = latin1.decode(bytes.sublist(pos, pos + 4), allowInvalid: true);
      final frameSize =
          version == 4 ? _synchsafe32(bytes, pos + 4) : _uint32BE(bytes, pos + 4);
      pos += 10;
      if (frameSize <= 0 || pos + frameSize > limit) break;

      final payload = bytes.sublist(pos, pos + frameSize);
      pos += frameSize;

      if (frameId == 'TXXX' && payload.length >= 2) {
        final pair = _decodeTxxx(payload);
        if (pair != null) {
          acc.accept(pair.$1, pair.$2);
        }
      } else if (frameId == 'RVA2' && payload.length >= 6) {
        _parseRva2(payload, acc);
      }
    }

    return acc.build();
  }

  /// Faz parse de Vorbis Comments dentro de um stream FLAC.
  static ReplayGainTags parseFlac(Uint8List bytes) {
    if (bytes.length < 8 || !_startsWithAscii(bytes, 'fLaC')) {
      return const ReplayGainTags();
    }
    var pos = 4;
    while (pos + 4 <= bytes.length) {
      final header = bytes[pos];
      final isLast = (header & 0x80) != 0;
      final blockType = header & 0x7F;
      final blockLen =
          (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3];
      pos += 4;
      if (pos + blockLen > bytes.length) break;

      if (blockType == 4) {
        // VORBIS_COMMENT
        return parseVorbisCommentBlock(bytes.sublist(pos, pos + blockLen));
      }
      pos += blockLen;
      if (isLast) break;
    }
    return const ReplayGainTags();
  }

  /// Faz parse de Vorbis Comments em container OGG (Vorbis ou Opus).
  static ReplayGainTags parseOgg(Uint8List bytes) {
    // Reúne o payload das primeiras páginas OGG (cabeçalho + comentários).
    final combined = BytesBuilder(copy: false);
    var pos = 0;
    var pagesRead = 0;
    while (pos + 27 <= bytes.length && pagesRead < 8) {
      if (!_matchesAscii(bytes, pos, 'OggS')) break;
      final numSegs = bytes[pos + 26];
      if (pos + 27 + numSegs > bytes.length) break;
      var bodyLen = 0;
      for (var i = 0; i < numSegs; i++) {
        bodyLen += bytes[pos + 27 + i];
      }
      final bodyStart = pos + 27 + numSegs;
      if (bodyStart + bodyLen > bytes.length) break;
      combined.add(bytes.sublist(bodyStart, bodyStart + bodyLen));
      pos = bodyStart + bodyLen;
      pagesRead++;
    }

    final data = combined.takeBytes();
    // Opus: marcador "OpusTags"
    final opusIdx = _indexOfAscii(data, 'OpusTags');
    if (opusIdx >= 0 && opusIdx + 8 < data.length) {
      return parseVorbisCommentBlock(data.sublist(opusIdx + 8));
    }
    // Vorbis: 0x03 + "vorbis"
    for (var i = 0; i + 7 < data.length; i++) {
      if (data[i] == 0x03 && _matchesAscii(data, i + 1, 'vorbis')) {
        return parseVorbisCommentBlock(data.sublist(i + 7));
      }
    }
    return const ReplayGainTags();
  }

  /// Faz parse de um bloco Vorbis Comment (usado por FLAC, OGG e Opus).
  static ReplayGainTags parseVorbisCommentBlock(Uint8List block) {
    if (block.length < 8) return const ReplayGainTags();
    final vendorLen = _uint32LE(block, 0);
    var pos = 4 + vendorLen;
    if (pos + 4 > block.length) return const ReplayGainTags();
    final count = _uint32LE(block, pos);
    pos += 4;

    final acc = _TagAccumulator();
    for (var i = 0; i < count && pos + 4 <= block.length; i++) {
      final len = _uint32LE(block, pos);
      pos += 4;
      if (len < 0 || pos + len > block.length) break;
      final entry = utf8.decode(block.sublist(pos, pos + len), allowMalformed: true);
      pos += len;
      final eq = entry.indexOf('=');
      if (eq > 0) {
        acc.accept(entry.substring(0, eq), entry.substring(eq + 1));
      }
    }
    return acc.build();
  }

  /// Faz parse de átomos freeform `----` (iTunes/MP4) contendo ReplayGain.
  static ReplayGainTags parseMp4(Uint8List bytes) {
    final acc = _TagAccumulator();
    var pos = 0;
    while (pos + 8 <= bytes.length) {
      final idx = _indexOfAscii(bytes, '----', start: pos);
      if (idx < 4 || idx + 4 > bytes.length) break;
      final atomSize = _uint32BE(bytes, idx - 4);
      if (atomSize < 16 || idx - 4 + atomSize > bytes.length) {
        pos = idx + 4;
        continue;
      }
      final atomEnd = idx - 4 + atomSize;
      String? name;
      String? value;
      var child = idx + 4;
      while (child + 8 <= atomEnd) {
        final childSize = _uint32BE(bytes, child);
        if (childSize < 8 || child + childSize > atomEnd) break;
        final childType =
            latin1.decode(bytes.sublist(child + 4, child + 8), allowInvalid: true);
        if (childType == 'name' && childSize > 12) {
          name = utf8
              .decode(bytes.sublist(child + 12, child + childSize),
                  allowMalformed: true)
              .trim();
        } else if (childType == 'data' && childSize > 16) {
          value = utf8
              .decode(bytes.sublist(child + 16, child + childSize),
                  allowMalformed: true)
              .trim();
        }
        child += childSize;
      }
      if (name != null && value != null) {
        acc.accept(name, value);
      }
      pos = atomEnd;
    }
    return acc.build();
  }

  /// Extrai um ganho em dB de strings como `"-6.42 dB"`, `"+1.2 dB"`, `"-7,5"`.
  static double? parseGainDb(String raw) {
    final cleaned = raw
        .trim()
        .toLowerCase()
        .replaceAll('db', '')
        .replaceAll(',', '.')
        .trim();
    final v = double.tryParse(cleaned);
    if (v == null || !v.isFinite) return null;
    // Faixa plausível de ReplayGain (-40 dB a +40 dB).
    if (v < -40.0 || v > 40.0) return null;
    return v;
  }

  /// Extrai um valor de pico (normalmente `0.0`..`2.0`).
  static double? parsePeak(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    final v = double.tryParse(cleaned);
    if (v == null || !v.isFinite || v <= 0 || v > 10.0) return null;
    return v;
  }

  static (String, String)? _decodeTxxx(Uint8List payload) {
    final enc = payload[0];
    final body = payload.sublist(1);
    if (enc == 0 || enc == 3) {
      final sep = body.indexOf(0);
      if (sep < 0) return null;
      final descBytes = body.sublist(0, sep);
      final valBytes = body.sublist(sep + 1);
      final desc = enc == 3
          ? utf8.decode(descBytes, allowMalformed: true)
          : latin1.decode(descBytes, allowInvalid: true);
      final val = enc == 3
          ? utf8.decode(valBytes, allowMalformed: true)
          : latin1.decode(valBytes, allowInvalid: true);
      return (desc.trim(), val.replaceAll('\u0000', '').trim());
    }
    if (enc == 1 || enc == 2) {
      // UTF-16 (com ou sem BOM): separador 0x00 0x00 alinhado a 2 bytes.
      var sep = -1;
      for (var i = 0; i + 1 < body.length; i += 2) {
        if (body[i] == 0 && body[i + 1] == 0) {
          sep = i;
          break;
        }
      }
      if (sep < 0) return null;
      final desc = _decodeUtf16(body.sublist(0, sep), defaultBE: enc == 2);
      final val = _decodeUtf16(body.sublist(sep + 2), defaultBE: enc == 2);
      return (desc.trim(), val.replaceAll('\u0000', '').trim());
    }
    return null;
  }

  static void _parseRva2(Uint8List payload, _TagAccumulator acc) {
    final sep = payload.indexOf(0);
    if (sep < 0 || sep + 5 > payload.length) return;
    final ident = latin1
        .decode(payload.sublist(0, sep), allowInvalid: true)
        .trim()
        .toLowerCase();
    final channel = payload[sep + 1];
    if (channel != 1) return; // 1 = Master volume
    var rawAdj = (payload[sep + 2] << 8) | payload[sep + 3];
    if (rawAdj >= 0x8000) rawAdj -= 0x10000;
    final gainDb = rawAdj / 512.0;
    if (ident.contains('album')) {
      acc.albumGainDb ??= gainDb;
    } else {
      acc.trackGainDb ??= gainDb;
    }
  }

  static String _decodeUtf16(Uint8List bytes, {required bool defaultBE}) {
    if (bytes.length < 2) return '';
    var offset = 0;
    var bigEndian = defaultBE;
    if (bytes[0] == 0xFF && bytes[1] == 0xFE) {
      bigEndian = false;
      offset = 2;
    } else if (bytes[0] == 0xFE && bytes[1] == 0xFF) {
      bigEndian = true;
      offset = 2;
    }
    final units = <int>[];
    for (var i = offset; i + 1 < bytes.length; i += 2) {
      final code = bigEndian
          ? (bytes[i] << 8) | bytes[i + 1]
          : (bytes[i + 1] << 8) | bytes[i];
      if (code != 0) units.add(code);
    }
    return String.fromCharCodes(units);
  }

  static bool _startsWithAscii(Uint8List b, String s) => _matchesAscii(b, 0, s);

  static bool _matchesAscii(Uint8List b, int offset, String s) {
    if (offset < 0 || offset + s.length > b.length) return false;
    for (var i = 0; i < s.length; i++) {
      if (b[offset + i] != s.codeUnitAt(i)) return false;
    }
    return true;
  }

  static int _indexOfAscii(Uint8List b, String s, {int start = 0}) {
    final limit = b.length - s.length;
    for (var i = start; i <= limit; i++) {
      if (_matchesAscii(b, i, s)) return i;
    }
    return -1;
  }

  static int _synchsafe32(Uint8List b, int o) =>
      ((b[o] & 0x7F) << 21) |
      ((b[o + 1] & 0x7F) << 14) |
      ((b[o + 2] & 0x7F) << 7) |
      (b[o + 3] & 0x7F);

  static int _uint32BE(Uint8List b, int o) =>
      (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];

  static int _uint32LE(Uint8List b, int o) =>
      b[o] | (b[o + 1] << 8) | (b[o + 2] << 16) | (b[o + 3] << 24);
}

class _TagAccumulator {
  double? trackGainDb;
  double? trackPeak;
  double? albumGainDb;
  double? albumPeak;

  void accept(String rawKey, String rawVal) {
    final k = rawKey.trim().toUpperCase();
    switch (k) {
      case 'REPLAYGAIN_TRACK_GAIN':
        trackGainDb ??= ReplayGainTagReader.parseGainDb(rawVal);
      case 'REPLAYGAIN_TRACK_PEAK':
        trackPeak ??= ReplayGainTagReader.parsePeak(rawVal);
      case 'REPLAYGAIN_ALBUM_GAIN':
        albumGainDb ??= ReplayGainTagReader.parseGainDb(rawVal);
      case 'REPLAYGAIN_ALBUM_PEAK':
        albumPeak ??= ReplayGainTagReader.parsePeak(rawVal);
      case 'R128_TRACK_GAIN':
        // RFC 7845: inteiro Q7.8 relativo a -23 LUFS (+5 dB para referência -18 LUFS).
        final q = int.tryParse(rawVal.trim());
        if (q != null) trackGainDb ??= (q / 256.0) + 5.0;
      case 'R128_ALBUM_GAIN':
        final q = int.tryParse(rawVal.trim());
        if (q != null) albumGainDb ??= (q / 256.0) + 5.0;
    }
  }

  ReplayGainTags build() => ReplayGainTags(
        trackGainDb: trackGainDb,
        trackPeak: trackPeak,
        albumGainDb: albumGainDb,
        albumPeak: albumPeak,
      );
}
