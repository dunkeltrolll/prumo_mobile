import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:prumo_mobile/core/utils/lastfm_utils.dart';

void main() {
  group('LastfmUtils', () {
    test('buildApiSig ordena chaves alfabeticamente, ignora format/callback e gera MD5', () {
      const secret = 'mysecret';
      final params = <String, String>{
        'track': 'Der große Tod',
        'api_key': 'KEY123',
        'method': 'track.scrobble',
        'artist': 'Absurd',
        'format': 'json',
        'callback': 'ignored',
      };

      const expectedPlain =
          'api_keyKEY123artistAbsurdmethodtrack.scrobbletrackDer große Todmysecret';
      final expectedHash = md5.convert(utf8.encode(expectedPlain)).toString();

      expect(LastfmUtils.buildApiSig(params, secret), expectedHash);
    });

    test('isEligibleForScrobble exige duração >= 30 segundos', () {
      expect(LastfmUtils.isEligibleForScrobble(0), isFalse);
      expect(LastfmUtils.isEligibleForScrobble(29999), isFalse);
      expect(LastfmUtils.isEligibleForScrobble(30000), isTrue);
      expect(LastfmUtils.isEligibleForScrobble(180000), isTrue);
    });

    test('hasExceeded16hLimit bloqueia a partir de 16 horas em 24h', () {
      const sixteenHoursMs = 16 * 60 * 60 * 1000;
      expect(LastfmUtils.hasExceeded16hLimit(sixteenHoursMs - 1), isFalse);
      expect(LastfmUtils.hasExceeded16hLimit(sixteenHoursMs), isTrue);
      expect(LastfmUtils.hasExceeded16hLimit(sixteenHoursMs + 60000), isTrue);
    });

    test('trackMatchKey ignora maiúsculas, espaços extras e acentos', () {
      expect(
        LastfmUtils.trackMatchKey('  Ábsurd ', 'Der Fünfzehnjährige'),
        LastfmUtils.trackMatchKey('absurd', 'der funfzehnjahrige'),
      );
    });

    test('retryBackoff cresce progressivamente após falhas', () {
      expect(LastfmUtils.retryBackoff(1), const Duration(seconds: 30));
      expect(LastfmUtils.retryBackoff(2), const Duration(minutes: 2));
      expect(LastfmUtils.retryBackoff(3), const Duration(minutes: 10));
      expect(LastfmUtils.retryBackoff(4), const Duration(minutes: 30));
      expect(LastfmUtils.retryBackoff(9), const Duration(minutes: 30));
    });
  });
}
