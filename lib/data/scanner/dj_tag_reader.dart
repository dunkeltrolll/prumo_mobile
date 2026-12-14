import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../core/utils/camelot_wheel.dart';

/// Metadados DJ (BPM e tom musical) lidos das tags do arquivo de áudio.
class DjTags {
  const DjTags({this.bpm, this.musicalKey});

  final double? bpm;
  final String? musicalKey;

  bool get isEmpty => bpm == null && musicalKey == null;
}

/// Leitor leve em Dart puro para tags de BPM e Tom Musical (somente leitura).
///
/// Suporta:
/// - **MP3 (ID3v2.3 / ID3v2.4):** frames `TBPM`, `TKEY` e `TXXX` (`BPM`, `INITIALKEY`, `KEY`).
/// - **FLAC / OGG Vorbis / Opus:** Vorbis Comments (`BPM`, `TBPM`, `INITIALKEY`, `KEY`, `TKEY`).
/// - **M4A / MP4 (AAC/ALAC):** átomo `tmpo` (inteiro 16-bit) e freeform `----` (`BPM`, `INITIALKEY`, `KEY`).
abstract final class DjTagReader {
  /// Lê apenas o cabeçalho (até 512 KB) para extrair BPM e tom sem carregar o arquivo inteiro.
  static DjTags readFile(File file) {
    RandomAccessFile? raf;
    try {
      if (!file.existsSync()) return const DjTags();
      raf = file.openSync(mode: FileMode.read);
      final fileLen = raf.lengthSync();
      if (fileLen < 16) return const DjTags();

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
        final fromHead = parseMp4(head);
        if (!fromHead.isEmpty || fileLen <= headSize) return fromHead;
        final tailSize = fileLen < 256 * 1024 ? fileLen : 256 * 1024;
        raf.setPositionSync(fileLen - tailSize);
        final tail = raf.readSync(tailSize);
        return parseMp4(tail);
      }
    } catch (_) {
      // Arquivo inacessível ou corrompido: retorna vazio com segurança.
    } finally {
      try {
        raf?.closeSync();
      } catch (_) {}
    }
    return const DjTags();
  }

  /// Faz parse de `TBPM`, `TKEY` e `TXXX` em um cabeçalho ID3v2 (v2.3 ou v2.4).
  static DjTags parseId3v2(Uint8List bytes) {
    if (bytes.length < 10 || !_startsWithAscii(bytes, 'ID3')) {
      return const DjTags();
    }
    final version = bytes[3];
    if (version != 3 && version != 4) return const DjTags();
    final flags = bytes[5];
    final tagSize = _synchsafe32(bytes, 6);
    final limit = (10 + tagSize).clamp(10, bytes.length);

    var pos = 10;
    if ((flags & 0x40) != 0 && pos + 4 <= limit) {
      final extSize =
          version == 4 ? _synchsafe32(bytes, pos) : _uint32BE(bytes, pos);
      pos += version == 4 ? extSize : (4 + extSize);
    }

    final acc = _DjAcc();
    while (pos + 10 <= limit) {
      if (bytes[pos] == 0) break;
      final frameId =
          latin1.decode(bytes.sublist(pos, pos + 4), allowInvalid: true);
      final frameSize =
          version == 4 ? _synchsafe32(bytes, pos + 4) : _uint32BE(bytes, pos + 4);
      pos += 10;
      if (frameSize <= 0 || pos + frameSize > limit) break;

      final payload = bytes.sublist(pos, pos + frameSize);
      pos += frameSize;

      if (frameId == 'TBPM' && payload.length >= 2) {
        acc.acceptBpm(_decodeTextFrame(payload));
      } else if (frameId == 'TKEY' && payload.length >= 2) {
        acc.acceptKey(_decodeTextFrame(payload));
      } else if (frameId == 'TXXX' && payload.length >= 2) {
        final pair = _decodeTxxx(payload);
        if (pair != null) {
          acc.acceptNamed(pair.$1, pair.$2);
        }
      }
    }
    return acc.build();
  }

  /// Faz parse de Vorbis Comments em FLAC.
  static DjTags parseFlac(Uint8List bytes) {
    if (bytes.length < 8 || !_startsWithAscii(bytes, 'fLaC')) {
      return const DjTags();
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
        return parseVorbisCommentBlock(bytes.sublist(pos, pos + blockLen));
      }
      pos += blockLen;
      if (isLast) break;
    }
    return const DjTags();
  }

  /// Faz parse de Vorbis Comments em OGG (Vorbis ou Opus).
  static DjTags parseOgg(Uint8List bytes) {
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
    final data = combined.toBytes();
    final opusIdx = _indexOfAscii(data, 'OpusTags');
    if (opusIdx >= 0 && opusIdx + 8 < data.length) {
      return parseVorbisCommentBlock(data.sublist(opusIdx + 8));
    }
    final vorbisIdx = _indexOfBytes(data, const [0x03, 0x76, 0x6F, 0x72, 0x62, 0x69, 0x73]);
    if (vorbisIdx >= 0 && vorbisIdx + 7 < data.length) {
      return parseVorbisCommentBlock(data.sublist(vorbisIdx + 7));
    }
    return const DjTags();
  }

  /// Faz parse de um bloco de Vorbis Comments (FLAC/OGG/Opus).
  static DjTags parseVorbisCommentBlock(Uint8List block) {
    if (block.length < 8) return const DjTags();
    final vendorLen = _uint32LE(block, 0);
    var pos = 4 + vendorLen;
    if (pos + 4 > block.length) return const DjTags();
    final count = _uint32LE(block, pos);
    pos += 4;

    final acc = _DjAcc();
    for (var i = 0; i < count && pos + 4 <= block.length; i++) {
      final len = _uint32LE(block, pos);
      pos += 4;
      if (len <= 0 || pos + len > block.length) break;
      final entry = utf8.decode(block.sublist(pos, pos + len), allowMalformed: true);
      pos += len;
      final eq = entry.indexOf('=');
      if (eq > 0) {
        acc.acceptNamed(entry.substring(0, eq), entry.substring(eq + 1));
      }
    }
    return acc.build();
  }

  /// Faz parse de átomos MP4/M4A (`tmpo` e freeform `----`).
  static DjTags parseMp4(Uint8List bytes) {
    final acc = _DjAcc();

    // 1) Átomo `tmpo` (BPM inteiro de 16 bits dentro de `data`).
    var idx = _indexOfAscii(bytes, 'tmpo');
    while (idx >= 4 && idx + 20 <= bytes.length) {
      final dataIdx = _indexOfAscii(bytes, 'data', start: idx + 4, limit: idx + 32);
      if (dataIdx >= 0 && dataIdx + 14 <= bytes.length) {
        final bpmVal = (bytes[dataIdx + 12] << 8) | bytes[dataIdx + 13];
        if (bpmVal > 0) acc.acceptBpm('$bpmVal');
        break;
      }
      idx = _indexOfAscii(bytes, 'tmpo', start: idx + 4);
    }

    // 2) Átomos freeform `----` contendo `name` e `data`.
    var freeIdx = _indexOfAscii(bytes, '----');
    while (freeIdx >= 4 && freeIdx < bytes.length - 16) {
      final boxSize = _uint32BE(bytes, freeIdx - 4);
      final boxEnd = (boxSize >= 16 && freeIdx - 4 + boxSize <= bytes.length)
          ? freeIdx - 4 + boxSize
          : (freeIdx + 256).clamp(freeIdx, bytes.length);

      final nameIdx = _indexOfAscii(bytes, 'name', start: freeIdx + 4, limit: boxEnd);
      final dataIdx = _indexOfAscii(bytes, 'data', start: freeIdx + 4, limit: boxEnd);
      if (nameIdx >= 4 && dataIdx >= 4 && nameIdx + 8 < boxEnd && dataIdx + 12 < boxEnd) {
        final nameSize = _uint32BE(bytes, nameIdx - 4);
        final dataSize = _uint32BE(bytes, dataIdx - 4);
        final nameEnd = (nameIdx - 4 + nameSize).clamp(nameIdx + 8, boxEnd);
        final dataEnd = (dataIdx - 4 + dataSize).clamp(dataIdx + 12, boxEnd);
        final keyName = utf8.decode(bytes.sublist(nameIdx + 8, nameEnd), allowMalformed: true);
        final val = utf8.decode(bytes.sublist(dataIdx + 12, dataEnd), allowMalformed: true);
        acc.acceptNamed(keyName, val);
      }

      freeIdx = _indexOfAscii(bytes, '----', start: boxEnd);
    }

    return acc.build();
  }

  static String _decodeTextFrame(Uint8List payload) {
    final enc = payload[0];
    final body = payload.sublist(1);
    return _decodeEncodedString(enc, body).replaceAll('\x00', '').trim();
  }

  static (String, String)? _decodeTxxx(Uint8List payload) {
    final enc = payload[0];
    final body = payload.sublist(1);
    if (enc == 1 || enc == 2) {
      // UTF-16: procura terminador duplo 0x00 0x00 alinhado em 2 bytes.
      var split = -1;
      for (var i = 0; i + 1 < body.length; i += 2) {
        if (body[i] == 0 && body[i + 1] == 0) {
          split = i;
          break;
        }
      }
      if (split < 0) return null;
      final desc = _decodeEncodedString(enc, body.sublist(0, split));
      final val = _decodeEncodedString(enc, body.sublist(split + 2));
      return (desc.trim(), val.replaceAll('\x00', '').trim());
    }
    final zero = body.indexOf(0);
    if (zero < 0) return null;
    final desc = _decodeEncodedString(enc, body.sublist(0, zero));
    final val = _decodeEncodedString(enc, body.sublist(zero + 1));
    return (desc.trim(), val.replaceAll('\x00', '').trim());
  }

  static String _decodeEncodedString(int enc, Uint8List bytes) {
    if (bytes.isEmpty) return '';
    if (enc == 0) {
      return latin1.decode(bytes, allowInvalid: true);
    }
    if (enc == 3) {
      return utf8.decode(bytes, allowMalformed: true);
    }
    // UTF-16 (enc == 1 com BOM ou enc == 2 UTF-16BE).
    var littleEndian = false;
    var start = 0;
    if (enc == 1 && bytes.length >= 2) {
      if (bytes[0] == 0xFF && bytes[1] == 0xFE) {
        littleEndian = true;
        start = 2;
      } else if (bytes[0] == 0xFE && bytes[1] == 0xFF) {
        start = 2;
      }
    }
    final units = <int>[];
    for (var i = start; i + 1 < bytes.length; i += 2) {
      final code = littleEndian
          ? (bytes[i] | (bytes[i + 1] << 8))
          : ((bytes[i] << 8) | bytes[i + 1]);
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

  static int _indexOfAscii(Uint8List b, String s, {int start = 0, int? limit}) {
    final end = (limit ?? b.length) - s.length;
    for (var i = start; i <= end; i++) {
      if (_matchesAscii(b, i, s)) return i;
    }
    return -1;
  }

  static int _indexOfBytes(Uint8List b, List<int> needle) {
    final end = b.length - needle.length;
    for (var i = 0; i <= end; i++) {
      var ok = true;
      for (var j = 0; j < needle.length; j++) {
        if (b[i + j] != needle[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return i;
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

class _DjAcc {
  double? bpm;
  String? musicalKey;

  void acceptNamed(String name, String value) {
    final k = name.trim().toUpperCase();
    if (k == 'BPM' || k == 'TBPM' || k == 'TEMPO') {
      acceptBpm(value);
    } else if (k == 'TKEY' ||
        k == 'INITIALKEY' ||
        k == 'INITIAL_KEY' ||
        k == 'INITIAL KEY' ||
        k == 'KEY') {
      acceptKey(value);
    }
  }

  void acceptBpm(String raw) {
    if (bpm != null) return;
    final clean = raw.trim().replaceAll(',', '.');
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(clean);
    if (match == null) return;
    final parsed = double.tryParse(match.group(1)!);
    if (parsed != null && parsed >= 40.0 && parsed <= 240.0) {
      bpm = double.parse(parsed.toStringAsFixed(1));
    }
  }

  void acceptKey(String raw) {
    if (musicalKey != null) return;
    final cam = CamelotWheel.toCamelot(raw);
    if (cam != null) {
      musicalKey = cam;
    }
  }

  DjTags build() => DjTags(bpm: bpm, musicalKey: musicalKey);
}
