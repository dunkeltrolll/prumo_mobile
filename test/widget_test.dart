import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:prumo_mobile/app.dart';
import 'package:prumo_mobile/core/l10n/app_strings.dart';
import 'package:prumo_mobile/data/audio/player_service.dart';
import 'package:prumo_mobile/data/platform/equalizer_channel.dart';
import 'package:prumo_mobile/domain/models/library_models.dart';
import 'package:prumo_mobile/domain/models/track.dart';
import 'package:prumo_mobile/domain/models/visual_settings.dart';
import 'package:prumo_mobile/features/library/providers/library_providers.dart';
import 'package:prumo_mobile/features/now_playing/providers/player_providers.dart';
import 'package:prumo_mobile/features/settings/providers/settings_providers.dart';

Future<ProviderContainer> _pumpApp(
  WidgetTester tester, {
  Track? currentTrack,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      allTracksProvider.overrideWith((_) => Stream.value(const <Track>[])),
      libraryStatsProvider
          .overrideWith((_) => Stream.value(const LibraryStats())),
      artistsProvider
          .overrideWith((_) => Stream.value(const <ArtistSummary>[])),
      favoritesProvider.overrideWith((_) => Stream.value(const <Track>[])),
      queueProvider.overrideWith((_) => Stream.value(const QueueSnapshot())),
      currentTrackProvider.overrideWith((_) => Stream.value(currentTrack)),
      isPlayingProvider.overrideWith((_) => Stream.value(false)),
      positionProvider.overrideWith((_) => Stream.value(Duration.zero)),
      durationProvider.overrideWith((_) => Stream.value(null)),
      sleepTimerProvider
          .overrideWith((_) => Stream.value(const SleepTimerState())),
      sleepTimerFinishedProvider.overrideWith((_) => const Stream<int>.empty()),
      equalizerStatusProvider
          .overrideWith((_) => Stream.value(const EqualizerEngineStatus())),
      resolvingOnlineProvider.overrideWith((_) => Stream.value(false)),
      playerMessageProvider.overrideWith((_) => const Stream<String>.empty()),
      favoriteOnlineKeysProvider.overrideWith((_) => Stream.value(const {})),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const PrumoApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('Shell mostra barra superior e as 5 abas', (tester) async {
    await _pumpApp(tester);

    expect(find.text(AppStrings.menu), findsOneWidget);
    expect(find.text(AppStrings.listenTogether), findsOneWidget);
    for (final tab in [
      AppStrings.tabNowPlaying,
      AppStrings.tabLibrary,
      AppStrings.tabExplore,
      AppStrings.tabLyrics,
      AppStrings.tabProfile,
    ]) {
      expect(find.text(tab), findsOneWidget);
    }
    expect(find.text(AppStrings.nothingPlaying), findsOneWidget);

    await tester.tap(find.text(AppStrings.tabLyrics));
    await tester.pumpAndSettle();
    // Sem faixa em reprodução, a aba Letras exibe "Nada tocando por enquanto."
    expect(find.text(AppStrings.nothingPlaying), findsWidgets);
  });

  testWidgets('Tela Tocando em 360x800 mostra chips lado a lado e controles sem rolar',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const sample = Track(
      id: 1,
      path: '/music/test.mp3',
      title: 'Der große Tod',
      artist: 'Absurd',
      album: 'Der Fünfzehnjährige Krieg',
      durationMs: 157000,
      codec: 'MP3',
      playCount: 2,
    );

    await _pumpApp(tester, currentTrack: sample);

    // Chips devem estar na mesma linha (mesmo Y)
    final codecRect = tester.getRect(find.text('MP3'));
    final playsRect = tester.getRect(find.text('2 plays'));
    expect((codecRect.center.dy - playsRect.center.dy).abs(), lessThan(4));

    // Botão Play deve estar visível acima da barra de navegação (y < 800)
    final playRect = tester.getRect(find.byIcon(Icons.play_arrow_rounded));
    final navRect = tester.getRect(find.text(AppStrings.tabLibrary));
    expect(playRect.bottom, lessThan(navRect.top));
  });

  testWidgets('Menu > Configurações > Visual altera e salva preferências',
      (tester) async {
    final container = await _pumpApp(tester);

    await tester.tap(find.text(AppStrings.menu));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.addMusicFolder), findsOneWidget);
    expect(find.text(AppStrings.sleepTimerEndOfTrack), findsOneWidget);

    await tester.tap(find.text(AppStrings.settingsEllipsis));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.sectionAbout), findsOneWidget);

    await tester.tap(find.text(AppStrings.sectionVisual));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.styleNormal));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(AppStrings.animationsReduced),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text(AppStrings.animationsReduced));
    await tester.pumpAndSettle();

    final s = container.read(visualSettingsProvider);
    expect(s.style, BackgroundStyle.normal);
    expect(s.animations, AnimationLevel.reduced);

    // Persistido localmente
    final prefs = container.read(sharedPreferencesProvider);
    expect(prefs.getString('visual.style'), 'normal');
    expect(prefs.getString('visual.animations'), 'reduced');
  });
}
