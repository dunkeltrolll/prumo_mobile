import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/repositories/settings_repository.dart';
import '../../../domain/models/equalizer_settings.dart';
import '../../../domain/models/lastfm_settings.dart';
import '../../../domain/models/playback_settings.dart';
import '../../../domain/models/visual_settings.dart';

/// Instância de SharedPreferences carregada no `main()` e injetada via
/// override, para que as preferências estejam prontas no primeiro frame
/// (sem "piscar" o tema padrão).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Sobrescrito em main()'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(sharedPreferencesProvider)),
);

/// Estado das preferências visuais.
class VisualSettingsNotifier extends Notifier<VisualSettings> {
  @override
  VisualSettings build() => ref.read(settingsRepositoryProvider).loadVisual();

  void update(VisualSettings Function(VisualSettings) change) {
    state = change(state);
    unawaited(ref.read(settingsRepositoryProvider).saveVisual(state));
  }
}

final visualSettingsProvider =
    NotifierProvider<VisualSettingsNotifier, VisualSettings>(
        VisualSettingsNotifier.new);

/// Estado das preferências de reprodução (letras, biografia e chave Last.fm).
class PlaybackSettingsNotifier extends Notifier<PlaybackSettings> {
  @override
  PlaybackSettings build() =>
      ref.read(settingsRepositoryProvider).loadPlayback();

  void update(PlaybackSettings Function(PlaybackSettings) change) {
    state = change(state);
    unawaited(ref.read(settingsRepositoryProvider).savePlayback(state));
  }
}

final playbackSettingsProvider =
    NotifierProvider<PlaybackSettingsNotifier, PlaybackSettings>(
        PlaybackSettingsNotifier.new);

/// Estado das preferências do equalizador de 10 bandas.
class EqualizerSettingsNotifier extends Notifier<EqualizerSettings> {
  @override
  EqualizerSettings build() =>
      ref.read(settingsRepositoryProvider).loadEqualizer();

  void update(EqualizerSettings Function(EqualizerSettings) change) {
    state = change(state);
    unawaited(ref.read(settingsRepositoryProvider).saveEqualizer(state));
  }
}

final equalizerSettingsProvider =
    NotifierProvider<EqualizerSettingsNotifier, EqualizerSettings>(
        EqualizerSettingsNotifier.new);

/// Chave da API do Last.fm pré-carregada do armazenamento seguro em `main()`.
final initialLastfmApiKeyProvider = Provider<String>((ref) => '');

/// Estado das configurações do Last.fm (Perfil, Scrobble, Chave da API).
class LastfmSettingsNotifier extends Notifier<LastfmSettings> {
  @override
  LastfmSettings build() {
    final loaded = ref.read(settingsRepositoryProvider).loadLastfm();
    final secureKey = ref.read(initialLastfmApiKeyProvider);
    if (secureKey.isNotEmpty && loaded.apiKey != secureKey) {
      return loaded.copyWith(apiKey: secureKey);
    }
    return loaded;
  }

  void update(LastfmSettings Function(LastfmSettings) change) {
    state = change(state);
    unawaited(ref.read(settingsRepositoryProvider).saveLastfm(state));
  }
}

final lastfmSettingsProvider =
    NotifierProvider<LastfmSettingsNotifier, LastfmSettings>(
        LastfmSettingsNotifier.new);

/// Brilho efetivo, resolvendo o modo "Auto" (claro das 6h às 18h).
/// Reavaliado a cada minuto enquanto "Auto" estiver ativo.
class EffectiveBrightnessNotifier extends Notifier<Brightness> {
  Timer? _timer;

  static const _dayStartHour = 6;
  static const _nightStartHour = 18;

  @override
  Brightness build() {
    final choice = ref.watch(visualSettingsProvider.select((s) => s.theme));
    _timer?.cancel();
    ref.onDispose(() => _timer?.cancel());
    if (choice == ThemeChoice.auto) {
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        final b = _byClock();
        if (b != state) state = b;
      });
      return _byClock();
    }
    return choice == ThemeChoice.light ? Brightness.light : Brightness.dark;
  }

  static Brightness _byClock() {
    final h = DateTime.now().hour;
    return (h >= _dayStartHour && h < _nightStartHour)
        ? Brightness.light
        : Brightness.dark;
  }
}

final effectiveBrightnessProvider =
    NotifierProvider<EffectiveBrightnessNotifier, Brightness>(
        EffectiveBrightnessNotifier.new);
