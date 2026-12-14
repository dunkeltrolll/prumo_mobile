import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/logging/problem_log_service.dart';
import '../../domain/models/equalizer_settings.dart';
import '../../domain/models/lastfm_settings.dart';
import '../../domain/models/playback_settings.dart';
import '../../domain/models/visual_settings.dart';

/// Lê e grava as preferências visuais, de reprodução e do Last.fm.
/// Segredos (segredo compartilhado e futura session key) ficam no
/// `FlutterSecureStorage`, nunca em texto puro ou logs.
class SettingsRepository {
  SettingsRepository(
    this._prefs, {
    FlutterSecureStorage? secureStorage,
  }) : _secure = secureStorage ?? const FlutterSecureStorage();

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secure;

  static const _kTheme = 'visual.theme';
  static const _kStyle = 'visual.style';
  static const _kAccent = 'visual.accent';
  static const _kAnimations = 'visual.animations';
  static const _kCardShowYear = 'visual.card_show_year';
  static const _kCardShowCodec = 'visual.card_show_codec';
  static const _kCardShowBitrate = 'visual.card_show_bitrate';
  static const _kCardShowPlayCount = 'visual.card_show_play_count';

  static const _kPlayCountMode = 'playback.play_count_mode';
  static const _kPlayCountSeconds = 'playback.play_count_seconds';
  static const _kPlayCountPercent = 'playback.play_count_percent';
  static const _kShuffleScope = 'playback.shuffle_scope';
  static const _kReplayGainMode = 'playback.replay_gain_mode';
  static const _kGaplessEnabled = 'playback.gapless_enabled';
  static const _kOnlineListeningEnabled = 'playback.online_listening_enabled';
  static const _kOnlineWifiOnly = 'playback.online_wifi_only';
  static const _kDownloadWifiOnly = 'playback.download_wifi_only';
  static const _kYoutubeExperimental = 'playback.youtube_experimental_enabled';
  static const _kRestoreLastSession = 'playback.restore_last_session';
  static const _kCrossfadeSeconds = 'playback.crossfade_seconds';
  static const _kAutoMixEverywhere = 'playback.auto_mix_everywhere';

  static const _kEqEnabled = 'eq.enabled';
  static const _kEqPresetId = 'eq.preset_id';
  static const _kEqBandsJson = 'eq.bands_json';
  static const _kEqVolumeBoostDb = 'eq.volume_boost_db';
  static const _kFetchLyricsOnline = 'playback.fetch_lyrics_online';
  static const _kFetchBioOnline = 'playback.fetch_bio_online';
  static const _kAutoTranslateBio = 'playback.auto_translate_bio';
  static const _kLegacyLastFmApiKey = 'playback.lastfm_api_key';

  static const _kShowProfileTab = 'lastfm.show_profile_tab';
  static const _kStopScrobbles = 'lastfm.stop_scrobbles';
  static const _kSendScrobbleOnPlay = 'lastfm.send_scrobble_on_play';
  static const _kPauseAfter16h = 'lastfm.pause_after_16h';
  static const _kCountSource = 'lastfm.count_source';
  static const _kLoadMoreBatch = 'lastfm.load_more_batch';
  static const _kLastFmApiKey = 'lastfm.api_key';
  static const _kLastFmApiSecret = 'lastfm.api_secret';
  static const _kLastFmSessionKey = 'lastfm.session_key';
  static const _kLastFmUsername = 'lastfm.username';
  static const _kLastFmAvatarUrl = 'lastfm.avatar_url';
  static const _kLastFmSessionExpired = 'lastfm.session_expired';

  VisualSettings loadVisual() {
    const d = VisualSettings();
    return VisualSettings(
      theme: _enum(ThemeChoice.values, _prefs.getString(_kTheme), d.theme),
      style: _enum(BackgroundStyle.values, _prefs.getString(_kStyle), d.style),
      accent: _enum(AccentChoice.values, _prefs.getString(_kAccent), d.accent),
      animations: _enum(
          AnimationLevel.values, _prefs.getString(_kAnimations), d.animations),
      cardShowYear: _prefs.getBool(_kCardShowYear) ?? d.cardShowYear,
      cardShowCodec: _prefs.getBool(_kCardShowCodec) ?? d.cardShowCodec,
      cardShowBitrate: _prefs.getBool(_kCardShowBitrate) ?? d.cardShowBitrate,
      cardShowPlayCount:
          _prefs.getBool(_kCardShowPlayCount) ?? d.cardShowPlayCount,
    );
  }

  Future<void> saveVisual(VisualSettings s) async {
    await _prefs.setString(_kTheme, s.theme.name);
    await _prefs.setString(_kStyle, s.style.name);
    await _prefs.setString(_kAccent, s.accent.name);
    await _prefs.setString(_kAnimations, s.animations.name);
    await _prefs.setBool(_kCardShowYear, s.cardShowYear);
    await _prefs.setBool(_kCardShowCodec, s.cardShowCodec);
    await _prefs.setBool(_kCardShowBitrate, s.cardShowBitrate);
    await _prefs.setBool(_kCardShowPlayCount, s.cardShowPlayCount);
  }

  PlaybackSettings loadPlayback() {
    const d = PlaybackSettings();
    return PlaybackSettings(
      playCountMode: _enum(
        PlayCountMode.values,
        _prefs.getString(_kPlayCountMode),
        d.playCountMode,
      ),
      playCountSeconds:
          (_prefs.getInt(_kPlayCountSeconds) ?? d.playCountSeconds)
              .clamp(5, 600),
      playCountPercent:
          (_prefs.getInt(_kPlayCountPercent) ?? d.playCountPercent)
              .clamp(10, 100),
      shuffleScope: _enum(
        ShuffleScope.values,
        _prefs.getString(_kShuffleScope),
        d.shuffleScope,
      ),
      replayGainMode: _enum(
        ReplayGainMode.values,
        _prefs.getString(_kReplayGainMode),
        d.replayGainMode,
      ),
      gaplessEnabled: _prefs.getBool(_kGaplessEnabled) ?? d.gaplessEnabled,
      onlineListeningEnabled:
          _prefs.getBool(_kOnlineListeningEnabled) ?? d.onlineListeningEnabled,
      onlineWifiOnly: _prefs.getBool(_kOnlineWifiOnly) ?? d.onlineWifiOnly,
      downloadWifiOnly:
          _prefs.getBool(_kDownloadWifiOnly) ?? d.downloadWifiOnly,
      youtubeExperimentalEnabled: _prefs.getBool(_kYoutubeExperimental) ??
          d.youtubeExperimentalEnabled,
      restoreLastSession:
          _prefs.getBool(_kRestoreLastSession) ?? d.restoreLastSession,
      crossfadeSeconds:
          (_prefs.getInt(_kCrossfadeSeconds) ?? d.crossfadeSeconds).clamp(0, 12),
      autoMixEverywhere:
          _prefs.getBool(_kAutoMixEverywhere) ?? d.autoMixEverywhere,
      fetchLyricsOnline:
          _prefs.getBool(_kFetchLyricsOnline) ?? d.fetchLyricsOnline,
      fetchBioOnline: _prefs.getBool(_kFetchBioOnline) ?? d.fetchBioOnline,
      autoTranslateBio:
          _prefs.getBool(_kAutoTranslateBio) ?? d.autoTranslateBio,
      lastFmApiKey: _readMigratedApiKey(),
    );
  }

  Future<void> savePlayback(PlaybackSettings s) async {
    await _prefs.setString(_kPlayCountMode, s.playCountMode.name);
    await _prefs.setInt(_kPlayCountSeconds, s.playCountSeconds.clamp(5, 600));
    await _prefs.setInt(_kPlayCountPercent, s.playCountPercent.clamp(10, 100));
    await _prefs.setString(_kShuffleScope, s.shuffleScope.name);
    await _prefs.setString(_kReplayGainMode, s.replayGainMode.name);
    await _prefs.setBool(_kGaplessEnabled, s.gaplessEnabled);
    await _prefs.setBool(_kOnlineListeningEnabled, s.onlineListeningEnabled);
    await _prefs.setBool(_kOnlineWifiOnly, s.onlineWifiOnly);
    await _prefs.setBool(_kDownloadWifiOnly, s.downloadWifiOnly);
    await _prefs.setBool(
      _kYoutubeExperimental,
      s.youtubeExperimentalEnabled,
    );
    await _prefs.setBool(_kRestoreLastSession, s.restoreLastSession);
    await _prefs.setInt(_kCrossfadeSeconds, s.crossfadeSeconds.clamp(0, 12));
    await _prefs.setBool(_kAutoMixEverywhere, s.autoMixEverywhere);
    await _prefs.setBool(_kFetchLyricsOnline, s.fetchLyricsOnline);
    await _prefs.setBool(_kFetchBioOnline, s.fetchBioOnline);
    await _prefs.setBool(_kAutoTranslateBio, s.autoTranslateBio);
  }

  EqualizerSettings loadEqualizer() {
    const d = EqualizerSettings();
    final enabled = _prefs.getBool(_kEqEnabled) ?? d.enabled;
    final presetId = _prefs.getString(_kEqPresetId) ?? d.presetId;
    var bands = d.bandsDb;
    final rawBands = _prefs.getString(_kEqBandsJson);
    if (rawBands != null && rawBands.isNotEmpty) {
      try {
        final decoded = (jsonDecode(rawBands) as List<dynamic>)
            .map((e) => (e as num).toDouble())
            .toList();
        bands = EqualizerSettings.normalizeBands(decoded);
      } catch (_) {}
    }
    final boostDb = (_prefs.getDouble(_kEqVolumeBoostDb) ?? d.volumeBoostDb)
        .clamp(0.0, EqualizerSettings.maxBoostDb)
        .toDouble();
    return EqualizerSettings(
      enabled: enabled,
      presetId: presetId,
      bandsDb: bands,
      volumeBoostDb: boostDb,
    );
  }

  Future<void> saveEqualizer(EqualizerSettings s) async {
    await _prefs.setBool(_kEqEnabled, s.enabled);
    await _prefs.setString(_kEqPresetId, s.presetId);
    await _prefs.setString(_kEqBandsJson, jsonEncode(s.bandsDb));
    await _prefs.setDouble(
      _kEqVolumeBoostDb,
      s.volumeBoostDb.clamp(0.0, EqualizerSettings.maxBoostDb).toDouble(),
    );
  }

  /// Lê as configurações do Last.fm, migrando automaticamente a chave que
  /// antes ficava em `playback.lastfm_api_key` sem perda.
  LastfmSettings loadLastfm() {
    const d = LastfmSettings();
    final batch =
        (_prefs.getInt(_kLoadMoreBatch) ?? d.loadMoreBatchSize).clamp(10, 200);
    return LastfmSettings(
      showProfileTab: _prefs.getBool(_kShowProfileTab) ?? d.showProfileTab,
      stopScrobbles: _prefs.getBool(_kStopScrobbles) ?? d.stopScrobbles,
      sendScrobbleOnPlay:
          _prefs.getBool(_kSendScrobbleOnPlay) ?? d.sendScrobbleOnPlay,
      pauseAfter16h: _prefs.getBool(_kPauseAfter16h) ?? d.pauseAfter16h,
      countSource: _enum(
        PlayCountSource.values,
        _prefs.getString(_kCountSource),
        d.countSource,
      ),
      loadMoreBatchSize: batch,
      apiKey: _readMigratedApiKey(),
    );
  }

  Future<void> saveLastfm(LastfmSettings s) async {
    await _prefs.setBool(_kShowProfileTab, s.showProfileTab);
    await _prefs.setBool(_kStopScrobbles, s.stopScrobbles);
    await _prefs.setBool(_kSendScrobbleOnPlay, s.sendScrobbleOnPlay);
    await _prefs.setBool(_kPauseAfter16h, s.pauseAfter16h);
    await _prefs.setString(_kCountSource, s.countSource.name);
    await _prefs.setInt(_kLoadMoreBatch, s.loadMoreBatchSize.clamp(10, 200));
    await saveSecureApiKey(s.apiKey);
  }

  /// Lê UMA entrada do armazenamento seguro.
  /// Só remove aquela entrada específica se a leitura dela lançar exceção
  /// (por exemplo, keystore inválido após reinstalação); entradas legíveis
  /// nunca são tocadas.
  Future<({String? value, bool failed})> _readSecureEntry(
    String key, {
    required String label,
  }) async {
    try {
      final value = await _secure.read(key: key);
      return (value: value, failed: false);
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'secure_storage',
        error: e,
        stackTrace: st,
        context: 'Leitura ilegível ($label); entrada limpa com segurança',
      );
      try {
        await _secure.delete(key: key);
      } catch (_) {}
      return (value: null, failed: true);
    }
  }

  /// Segredo compartilhado em armazenamento seguro.
  Future<String> loadLastfmSecret() async {
    final res = await _readSecureEntry(
      _kLastFmApiSecret,
      label: 'lastfm_secret',
    );
    return res.value ?? '';
  }

  Future<void> saveLastfmSecret(String secret) async {
    try {
      if (secret.isEmpty) {
        await _secure.delete(key: _kLastFmApiSecret);
      } else {
        await _secure.write(key: _kLastFmApiSecret, value: secret);
      }
    } catch (_) {}
  }

  /// Lê a chave da API do armazenamento seguro (migrando automaticamente
  /// valores antigos de `SharedPreferences` sem perda).
  Future<String> loadSecureApiKey() async {
    final res = await _readSecureEntry(
      _kLastFmApiKey,
      label: 'lastfm_api_key',
    );
    final secureVal = res.value;
    if (secureVal != null && secureVal.isNotEmpty) return secureVal;
    final legacy = _readMigratedApiKey();
    if (legacy.isNotEmpty) {
      await saveSecureApiKey(legacy);
    }
    return legacy;
  }

  Future<void> saveSecureApiKey(String key) async {
    try {
      if (key.isEmpty) {
        await _secure.delete(key: _kLastFmApiKey);
      } else {
        await _secure.write(key: _kLastFmApiKey, value: key);
      }
      // Remove cópias em texto puro do SharedPreferences após migrar.
      await _prefs.remove(_kLastFmApiKey);
      await _prefs.remove(_kLegacyLastFmApiKey);
    } catch (_) {
      // Fallback caso o armazenamento seguro não esteja disponível (ex.: testes).
      await _prefs.setString(_kLastFmApiKey, key);
    }
  }

  /// Session key e username da conta Last.fm em armazenamento seguro.
  Future<String?> loadLastfmSessionKey() async {
    final res = await _readSecureEntry(
      _kLastFmSessionKey,
      label: 'lastfm_session_key',
    );
    final v = res.value;
    return (v != null && v.isNotEmpty) ? v : null;
  }

  Future<LastfmAccountState> loadLastfmAccount() async {
    final userRes = await _readSecureEntry(
      _kLastFmUsername,
      label: 'lastfm_username',
    );
    final sessionRes = await _readSecureEntry(
      _kLastFmSessionKey,
      label: 'lastfm_session_key',
    );
    final username = userRes.value;
    final sessionKey = sessionRes.value;
    final hadReadError = userRes.failed || sessionRes.failed;

    final expired = (_prefs.getBool(_kLastFmSessionExpired) ?? false) || hadReadError;
    final avatar = _prefs.getString(_kLastFmAvatarUrl);
    if (username == null || username.isEmpty || sessionKey == null || sessionKey.isEmpty) {
      return LastfmAccountState(sessionExpired: expired);
    }
    return LastfmAccountState(
      username: username,
      avatarUrl: avatar,
      sessionExpired: expired,
    );
  }

  Future<void> saveLastfmSession({
    required String username,
    required String sessionKey,
    String? avatarUrl,
  }) async {
    try {
      await _secure.write(key: _kLastFmUsername, value: username);
      await _secure.write(key: _kLastFmSessionKey, value: sessionKey);
    } catch (_) {}
    await _prefs.setBool(_kLastFmSessionExpired, false);
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      await _prefs.setString(_kLastFmAvatarUrl, avatarUrl);
    }
  }

  Future<void> saveLastfmAvatarUrl(String? avatarUrl) async {
    if (avatarUrl == null || avatarUrl.isEmpty) {
      await _prefs.remove(_kLastFmAvatarUrl);
    } else {
      await _prefs.setString(_kLastFmAvatarUrl, avatarUrl);
    }
  }

  Future<void> markLastfmSessionExpired() async {
    try {
      await _secure.delete(key: _kLastFmSessionKey);
    } catch (_) {}
    await _prefs.setBool(_kLastFmSessionExpired, true);
  }

  Future<void> clearLastfmSession() async {
    try {
      await _secure.delete(key: _kLastFmSessionKey);
      await _secure.delete(key: _kLastFmUsername);
    } catch (_) {}
    await _prefs.remove(_kLastFmAvatarUrl);
    await _prefs.setBool(_kLastFmSessionExpired, false);
  }

  String _readMigratedApiKey() {
    final current = _prefs.getString(_kLastFmApiKey);
    if (current != null && current.isNotEmpty) return current;
    final legacy = _prefs.getString(_kLegacyLastFmApiKey) ?? '';
    if (legacy.isNotEmpty) {
      // Migra para a nova chave mantendo compatibilidade.
      _prefs.setString(_kLastFmApiKey, legacy);
    }
    return legacy;
  }

  /// Converte o nome salvo de volta no enum (tolerante a valores antigos).
  static T _enum<T extends Enum>(List<T> values, String? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
