import 'package:flutter_test/flutter_test.dart';
import 'package:prumo_mobile/data/audio/player_service.dart';
import 'package:prumo_mobile/data/online/download_utils.dart';
import 'package:prumo_mobile/data/online/online_source.dart';
import 'package:prumo_mobile/data/online/online_title_cleaner.dart';
import 'package:prumo_mobile/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('OnlineTitleCleaner.clean', () {
    test('remove sufixos comuns e separa Artista - Título', () {
      final res = OnlineTitleCleaner.clean(
        rawTitle: 'Nirvana - Smells Like Teen Spirit (Official Music Video)',
        rawAuthor: 'NirvanaVEVO',
      );
      expect(res.artist, 'Nirvana');
      expect(res.title, 'Smells Like Teen Spirit');
    });

    test('remove - Topic do canal quando não há hífen no título', () {
      final res = OnlineTitleCleaner.clean(
        rawTitle: 'Everlong [Lyrics] [HD]',
        rawAuthor: 'Foo Fighters - Topic',
      );
      expect(res.artist, 'Foo Fighters');
      expect(res.title, 'Everlong');
    });

    test('remove ruído após barra vertical e remaster', () {
      final res = OnlineTitleCleaner.clean(
        rawTitle: 'Blur - Song 2 (Remastered 2012) | Official Audio',
        rawAuthor: 'Blur Official',
      );
      expect(res.artist, 'Blur');
      expect(res.title, 'Song 2');
    });
  });

  group('OnlineTitleCleaner.pickRecommendationArtists', () {
    test('prioriza 30 dias, depois todo o período e depois mais faixas sem duplicar', () {
      final picked = OnlineTitleCleaner.pickRecommendationArtists(
        recent30Days: ['Nirvana', 'Artista desconhecido'],
        allTime: ['nirvana', 'Foo Fighters'],
        mostTracks: ['Blur', 'Smashing Pumpkins'],
        maxCount: 3,
      );
      expect(picked, ['Nirvana', 'Foo Fighters', 'Blur']);
    });

    test('retorna lista vazia quando não há nenhum histórico nem faixas', () {
      final picked = OnlineTitleCleaner.pickRecommendationArtists(
        recent30Days: const [],
        allTime: const [],
        mostTracks: const [],
      );
      expect(picked, isEmpty);
    });
  });

  group('OnlineTitleCleaner.evaluateNetwork', () {
    test('bloqueia quando desligado, sem internet ou só Wi-Fi sem Wi-Fi', () {
      expect(
        OnlineTitleCleaner.evaluateNetwork(
          onlineEnabled: false,
          wifiOnly: false,
          hasInternet: true,
          isWifi: true,
        ),
        OnlineNetworkDecision.disabled,
      );
      expect(
        OnlineTitleCleaner.evaluateNetwork(
          onlineEnabled: true,
          wifiOnly: false,
          hasInternet: false,
          isWifi: false,
        ),
        OnlineNetworkDecision.noInternet,
      );
      expect(
        OnlineTitleCleaner.evaluateNetwork(
          onlineEnabled: true,
          wifiOnly: true,
          hasInternet: true,
          isWifi: false,
        ),
        OnlineNetworkDecision.wifiRequired,
      );
      expect(
        OnlineTitleCleaner.evaluateNetwork(
          onlineEnabled: true,
          wifiOnly: true,
          hasInternet: true,
          isWifi: true,
        ),
        OnlineNetworkDecision.allowed,
      );
    });
  });

  group('DownloadUtils', () {
    test('gera nomes de arquivo seguros sem caracteres inválidos', () {
      expect(
        DownloadUtils.buildDownloadFileName(
          artist: 'AC/DC: Live*',
          title: 'Back in Black? "Official" <HD>',
          extension: '.m4a',
        ),
        'AC DC Live - Back in Black Official HD.m4a',
      );
      expect(
        DownloadUtils.sanitizeFileName('...  ///  ...'),
        'Desconhecido',
      );
    });

    test('interpreta links do YouTube, YouTube Music, youtu.be e SoundCloud', () {
      final yt = DownloadUtils.parseOnlineLink(
        'https://music.youtube.com/watch?v=hTWKbfoikeg&si=abc',
      );
      expect(yt?.provider, OnlineProvider.youtube);
      expect(yt?.target, 'hTWKbfoikeg');

      final shortYt = DownloadUtils.parseOnlineLink(
        'https://youtu.be/hTWKbfoikeg',
      );
      expect(shortYt?.provider, OnlineProvider.youtube);
      expect(shortYt?.target, 'hTWKbfoikeg');

      final sc = DownloadUtils.parseOnlineLink(
        'https://soundcloud.com/artist-name/track-name',
      );
      expect(sc?.provider, OnlineProvider.soundcloud);

      expect(DownloadUtils.parseOnlineLink('https://example.com/song'), isNull);
    });
  });

  group('Correções 1 — Limite de pulos online e preferência YouTube experimental', () {
    test('limita pulos automáticos consecutivos a no máximo 3 falhas', () {
      expect(
        PlayerService.shouldAutoSkipAfterOnlineError(
          consecutiveFailures: 0,
          hasNextTrack: true,
          isRetry: false,
        ),
        isTrue,
      );
      expect(
        PlayerService.shouldAutoSkipAfterOnlineError(
          consecutiveFailures: 2,
          hasNextTrack: true,
          isRetry: false,
        ),
        isTrue,
      );
      expect(
        PlayerService.shouldAutoSkipAfterOnlineError(
          consecutiveFailures: 3,
          hasNextTrack: true,
          isRetry: false,
        ),
        isFalse,
      );
      expect(
        PlayerService.shouldAutoSkipAfterOnlineError(
          consecutiveFailures: 0,
          hasNextTrack: false,
          isRetry: false,
        ),
        isFalse,
      );
      expect(
        PlayerService.shouldAutoSkipAfterOnlineError(
          consecutiveFailures: 0,
          hasNextTrack: true,
          isRetry: true,
        ),
        isFalse,
      );
    });

    test('youtubeExperimentalEnabled vem desligado por padrão e persiste no SettingsRepository', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);

      expect(repo.loadPlayback().youtubeExperimentalEnabled, isFalse);
      await repo.savePlayback(
        repo.loadPlayback().copyWith(youtubeExperimentalEnabled: true),
      );
      expect(repo.loadPlayback().youtubeExperimentalEnabled, isTrue);
    });
  });
}
