// Preferências de Configurações > Reprodução.

/// Critério para contar uma execução (plays locais, Perfil e scrobble).
enum PlayCountMode { seconds, percentage }

/// Modo de sorteio quando o botão Aleatório está ligado.
enum ShuffleScope { track, album, artist }

/// Modo de normalização de volume por tags ReplayGain do arquivo.
enum ReplayGainMode { off, track, album }

class PlaybackSettings {
  const PlaybackSettings({
    this.playCountMode = PlayCountMode.seconds,
    this.playCountSeconds = 60,
    this.playCountPercent = 50,
    this.shuffleScope = ShuffleScope.track,
    this.replayGainMode = ReplayGainMode.off,
    this.gaplessEnabled = true,
    this.onlineListeningEnabled = true,
    this.onlineWifiOnly = false,
    this.downloadWifiOnly = true,
    this.youtubeExperimentalEnabled = false,
    this.restoreLastSession = true,
    this.crossfadeSeconds = 0,
    this.autoMixEverywhere = false,
    this.fetchLyricsOnline = true,
    this.fetchBioOnline = true,
    this.autoTranslateBio = false,
    this.lastFmApiKey = '',
  });

  final PlayCountMode playCountMode;

  /// Segundos tocados para contar execução (5–600; padrão 60).
  final int playCountSeconds;

  /// Porcentagem da faixa tocada para contar execução (10–100; padrão 50).
  final int playCountPercent;

  /// Aleatório: por faixa, por álbum ou por artista.
  final ShuffleScope shuffleScope;

  /// ReplayGain: desligado (padrão), ganho por faixa ou ganho por álbum.
  final ReplayGainMode replayGainMode;

  /// Reprodução sem pausas (gapless) entre faixas (padrão ligado).
  final bool gaplessEnabled;

  /// Ouvir online / aba Explorar (padrão ligado).
  final bool onlineListeningEnabled;

  /// Ouvir online somente quando conectado ao Wi-Fi (padrão desligado).
  final bool onlineWifiOnly;

  /// Baixar faixas somente quando conectado ao Wi-Fi (padrão ligado; Parte 2).
  final bool downloadWifiOnly;

  /// Tentar o YouTube (experimental) — DESLIGADO por padrão enquanto o YouTube
  /// bloquear apps de terceiros com HTTP 403.
  final bool youtubeExperimentalEnabled;

  /// Restaurar última música e fila ao abrir o app (padrão ligado).
  final bool restoreLastSession;

  /// Crossfade global entre faixas em segundos (0 = desligado; 1–12).
  /// Playlists com Mix ligado usam as transições do Mix no lugar.
  final int crossfadeSeconds;

  /// Mix automático estilo DJ também fora de playlists (ordena por BPM/tom e
  /// analisa metadados automaticamente em segundo plano; desligado por padrão).
  final bool autoMixEverywhere;

  final bool fetchLyricsOnline;
  final bool fetchBioOnline;

  /// Traduzir biografias para português automaticamente (padrão DESLIGADO).
  final bool autoTranslateBio;

  /// Chave da API do Last.fm (opcional, guardada apenas localmente).
  final String lastFmApiKey;

  PlaybackSettings copyWith({
    PlayCountMode? playCountMode,
    int? playCountSeconds,
    int? playCountPercent,
    ShuffleScope? shuffleScope,
    ReplayGainMode? replayGainMode,
    bool? gaplessEnabled,
    bool? onlineListeningEnabled,
    bool? onlineWifiOnly,
    bool? downloadWifiOnly,
    bool? youtubeExperimentalEnabled,
    bool? restoreLastSession,
    int? crossfadeSeconds,
    bool? autoMixEverywhere,
    bool? fetchLyricsOnline,
    bool? fetchBioOnline,
    bool? autoTranslateBio,
    String? lastFmApiKey,
  }) =>
      PlaybackSettings(
        playCountMode: playCountMode ?? this.playCountMode,
        playCountSeconds: playCountSeconds ?? this.playCountSeconds,
        playCountPercent: playCountPercent ?? this.playCountPercent,
        shuffleScope: shuffleScope ?? this.shuffleScope,
        replayGainMode: replayGainMode ?? this.replayGainMode,
        gaplessEnabled: gaplessEnabled ?? this.gaplessEnabled,
        onlineListeningEnabled:
            onlineListeningEnabled ?? this.onlineListeningEnabled,
        onlineWifiOnly: onlineWifiOnly ?? this.onlineWifiOnly,
        downloadWifiOnly: downloadWifiOnly ?? this.downloadWifiOnly,
        youtubeExperimentalEnabled:
            youtubeExperimentalEnabled ?? this.youtubeExperimentalEnabled,
        restoreLastSession: restoreLastSession ?? this.restoreLastSession,
        crossfadeSeconds: crossfadeSeconds ?? this.crossfadeSeconds,
        autoMixEverywhere: autoMixEverywhere ?? this.autoMixEverywhere,
        fetchLyricsOnline: fetchLyricsOnline ?? this.fetchLyricsOnline,
        fetchBioOnline: fetchBioOnline ?? this.fetchBioOnline,
        autoTranslateBio: autoTranslateBio ?? this.autoTranslateBio,
        lastFmApiKey: lastFmApiKey ?? this.lastFmApiKey,
      );

  @override
  bool operator ==(Object other) =>
      other is PlaybackSettings &&
      other.playCountMode == playCountMode &&
      other.playCountSeconds == playCountSeconds &&
      other.playCountPercent == playCountPercent &&
      other.shuffleScope == shuffleScope &&
      other.replayGainMode == replayGainMode &&
      other.gaplessEnabled == gaplessEnabled &&
      other.onlineListeningEnabled == onlineListeningEnabled &&
      other.onlineWifiOnly == onlineWifiOnly &&
      other.downloadWifiOnly == downloadWifiOnly &&
      other.youtubeExperimentalEnabled == youtubeExperimentalEnabled &&
      other.restoreLastSession == restoreLastSession &&
      other.crossfadeSeconds == crossfadeSeconds &&
      other.autoMixEverywhere == autoMixEverywhere &&
      other.fetchLyricsOnline == fetchLyricsOnline &&
      other.fetchBioOnline == fetchBioOnline &&
      other.autoTranslateBio == autoTranslateBio &&
      other.lastFmApiKey == lastFmApiKey;

  @override
  int get hashCode => Object.hash(
        playCountMode,
        playCountSeconds,
        playCountPercent,
        shuffleScope,
        replayGainMode,
        gaplessEnabled,
        onlineListeningEnabled,
        onlineWifiOnly,
        downloadWifiOnly,
        youtubeExperimentalEnabled,
        restoreLastSession,
        crossfadeSeconds,
        autoMixEverywhere,
        fetchLyricsOnline,
        fetchBioOnline,
        autoTranslateBio,
        lastFmApiKey,
      );
}
