// Preferências de Configurações > Last.fm.

/// Origem da contagem de plays exibida nos chips/rankings (Parte 2 ativa `imported`).
enum PlayCountSource { local, imported }

class LastfmSettings {
  const LastfmSettings({
    this.showProfileTab = true,
    this.stopScrobbles = false,
    this.sendScrobbleOnPlay = true,
    this.pauseAfter16h = false,
    this.countSource = PlayCountSource.local,
    this.loadMoreBatchSize = 50,
    this.apiKey = '',
  });

  final bool showProfileTab;
  final bool stopScrobbles;
  final bool sendScrobbleOnPlay;
  final bool pauseAfter16h;
  final PlayCountSource countSource;
  final int loadMoreBatchSize;
  final String apiKey;

  LastfmSettings copyWith({
    bool? showProfileTab,
    bool? stopScrobbles,
    bool? sendScrobbleOnPlay,
    bool? pauseAfter16h,
    PlayCountSource? countSource,
    int? loadMoreBatchSize,
    String? apiKey,
  }) =>
      LastfmSettings(
        showProfileTab: showProfileTab ?? this.showProfileTab,
        stopScrobbles: stopScrobbles ?? this.stopScrobbles,
        sendScrobbleOnPlay: sendScrobbleOnPlay ?? this.sendScrobbleOnPlay,
        pauseAfter16h: pauseAfter16h ?? this.pauseAfter16h,
        countSource: countSource ?? this.countSource,
        loadMoreBatchSize: loadMoreBatchSize ?? this.loadMoreBatchSize,
        apiKey: apiKey ?? this.apiKey,
      );

  @override
  bool operator ==(Object other) =>
      other is LastfmSettings &&
      other.showProfileTab == showProfileTab &&
      other.stopScrobbles == stopScrobbles &&
      other.sendScrobbleOnPlay == sendScrobbleOnPlay &&
      other.pauseAfter16h == pauseAfter16h &&
      other.countSource == countSource &&
      other.loadMoreBatchSize == loadMoreBatchSize &&
      other.apiKey == apiKey;

  @override
  int get hashCode => Object.hash(
        showProfileTab,
        stopScrobbles,
        sendScrobbleOnPlay,
        pauseAfter16h,
        countSource,
        loadMoreBatchSize,
        apiKey,
      );
}

/// Estado da conta Last.fm conectada (sem expor session_key na UI).
class LastfmAccountState {
  const LastfmAccountState({
    this.username,
    this.avatarUrl,
    this.sessionExpired = false,
  });

  final String? username;
  final String? avatarUrl;
  final bool sessionExpired;

  bool get isConnected =>
      username != null && username!.isNotEmpty && !sessionExpired;

  LastfmAccountState copyWith({
    String? username,
    String? avatarUrl,
    bool? sessionExpired,
    bool clearUser = false,
  }) =>
      LastfmAccountState(
        username: clearUser ? null : (username ?? this.username),
        avatarUrl: clearUser ? null : (avatarUrl ?? this.avatarUrl),
        sessionExpired: sessionExpired ?? this.sessionExpired,
      );
}
