import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../core/utils/lastfm_utils.dart';
import '../../domain/models/lastfm_settings.dart';
import '../../domain/models/track.dart' as domain;
import '../db/app_database.dart';
import '../platform/system_channel.dart';
import '../repositories/settings_repository.dart';
import '../repositories/track_repository.dart';

/// Progresso emitido durante "Importar do Last.fm...".
class LastfmImportProgress {
  const LastfmImportProgress({
    required this.page,
    required this.totalPages,
    required this.matchedTracks,
    this.done = false,
  });

  final int page;
  final int totalPages;
  final int matchedTracks;
  final bool done;

  double? get fraction =>
      totalPages > 0 ? (page / totalPages).clamp(0.0, 1.0) : null;
}

/// Cliente Last.fm: login web (sem pedir senha), `track.updateNowPlaying`,
/// `track.scrobble`, fila offline com backoff crescente e importação de contagens.
///
/// NUNCA grava ou imprime chave, segredo, session key, api_sig nem token em logs.
class LastfmService {
  LastfmService({
    required this._db,
    required this._settingsRepo,
    required this._trackRepo,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final AppDatabase _db;
  final SettingsRepository _settingsRepo;
  final TrackRepository _trackRepo;
  final http.Client _client;

  final _accountController = StreamController<LastfmAccountState>.broadcast();
  LastfmAccountState _account = const LastfmAccountState();

  // Controle de backoff da fila offline e sincronização automática periódica.
  int _consecutiveFailures = 0;
  DateTime? _nextRetryAt;
  bool _flushing = false;
  bool _syncingCounts = false;
  DateTime? _lastAutoSyncAt;
  Timer? _autoSyncTimer;

  static const _autoSyncInterval = Duration(minutes: 15);
  static const _minAutoSyncCooldown = Duration(minutes: 10);

  static const _host = 'ws.audioscrobbler.com';
  static const _path = '/2.0/';
  static const _userAgent = 'PrumoMobile/0.1';
  static const _timeout = Duration(seconds: 8);
  static const _maxBatchSize = 50;
  static const _maxQueueAgeDays = 14;

  LastfmAccountState get account => _account;
  Stream<LastfmAccountState> get accountStream => _accountController.stream;

  /// Carrega o estado da conta do armazenamento seguro e tenta drenar a fila
  /// offline uma vez ao abrir o app.
  Future<void> init() async {
    _account = await _settingsRepo.loadLastfmAccount();
    _emitAccount();
    if (_account.isConnected) {
      unawaited(flushQueue(ignoreBackoff: true));
      unawaited(syncRecentCountsQuietly());
    }
    _autoSyncTimer?.cancel();
    _autoSyncTimer = Timer.periodic(_autoSyncInterval, (_) {
      if (_account.isConnected) {
        unawaited(flushQueue());
        unawaited(syncRecentCountsQuietly());
      }
    });
  }

  /// Passo 1 do login web: solicita token temporário ao Last.fm e devolve o
  /// token + URL oficial para abrir no navegador.
  Future<({String token, Uri authUri})?> startWebAuth() async {
    final apiKey = (await _settingsRepo.loadSecureApiKey()).trim();
    final secret = (await _settingsRepo.loadLastfmSecret()).trim();
    if (apiKey.isEmpty || secret.isEmpty) return null;

    final params = <String, String>{
      'method': 'auth.getToken',
      'api_key': apiKey,
    };
    final sig = LastfmUtils.buildApiSig(params, secret);
    final res = await _getJson({...params, 'api_sig': sig, 'format': 'json'});
    final token = (res?['token'] as String?)?.trim();
    if (token == null || token.isEmpty) return null;

    final authUri = Uri.https('www.last.fm', '/api/auth/', {
      'api_key': apiKey,
      'token': token,
    });
    return (token: token, authUri: authUri);
  }

  /// Passo 2 do login web: troca o [token] autorizado por uma `session_key`
  /// permanente e busca o avatar do usuário via `user.getInfo`.
  Future<bool> completeWebAuth(String token) async {
    final apiKey = (await _settingsRepo.loadSecureApiKey()).trim();
    final secret = (await _settingsRepo.loadLastfmSecret()).trim();
    if (apiKey.isEmpty || secret.isEmpty) return false;

    final params = <String, String>{
      'method': 'auth.getSession',
      'api_key': apiKey,
      'token': token,
    };
    final sig = LastfmUtils.buildApiSig(params, secret);
    final res = await _getJson({...params, 'api_sig': sig, 'format': 'json'});
    final session = res?['session'];
    if (session is! Map<String, dynamic>) return false;

    final username = (session['name'] as String?)?.trim();
    final sessionKey = (session['key'] as String?)?.trim();
    if (username == null ||
        username.isEmpty ||
        sessionKey == null ||
        sessionKey.isEmpty) {
      return false;
    }

    final avatarUrl = await _fetchUserAvatar(username, apiKey);
    await _settingsRepo.saveLastfmSession(
      username: username,
      sessionKey: sessionKey,
      avatarUrl: avatarUrl,
    );
    _account = LastfmAccountState(
      username: username,
      avatarUrl: avatarUrl,
      sessionExpired: false,
    );
    _emitAccount();

    // Aproveita a reconexão para tentar enviar scrobbles pendentes e sincronizar contagens.
    unawaited(flushQueue(ignoreBackoff: true));
    unawaited(syncRecentCountsQuietly(force: true));
    return true;
  }

  Future<void> disconnect() async {
    await _settingsRepo.clearLastfmSession();
    _account = const LastfmAccountState();
    _emitAccount();
  }

  /// Envia `track.updateNowPlaying` ao iniciar uma faixa (nunca trava o player).
  Future<void> updateNowPlaying(domain.Track track) async {
    if (!LastfmUtils.isEligibleForScrobble(track.durationMs)) return;

    final settings = _settingsRepo.loadLastfm();
    if (settings.stopScrobbles) return;
    if (!_account.isConnected) return;

    if (settings.pauseAfter16h && await _hasReached16hLimit()) return;

    final creds = await _loadWriteCredentials();
    if (creds == null) return;

    final durationSec = track.duration.inSeconds;
    final params = <String, String>{
      'method': 'track.updateNowPlaying',
      'artist': track.artist,
      'track': track.title,
      if (track.album.trim().isNotEmpty) 'album': track.album,
      if (durationSec > 0) 'duration': '$durationSec',
      'api_key': creds.apiKey,
      'sk': creds.sessionKey,
    };
    final sig = LastfmUtils.buildApiSig(params, creds.secret);
    final res = await _postJson({...params, 'api_sig': sig, 'format': 'json'});
    if (_isInvalidSessionError(res)) {
      await _handleSessionExpired();
    }
  }

  /// Envia `track.scrobble` quando a execução local é contada (60s tocados).
  /// Em caso de falha de rede/erro temporário, guarda na fila offline sem duplicar.
  Future<void> scrobbleTrack(domain.Track track, DateTime startedAt) async {
    if (!LastfmUtils.isEligibleForScrobble(track.durationMs)) return;

    final settings = _settingsRepo.loadLastfm();
    if (settings.stopScrobbles || !settings.sendScrobbleOnPlay) return;
    if (!_account.isConnected) return;

    if (settings.pauseAfter16h && await _hasReached16hLimit()) return;

    final creds = await _loadWriteCredentials();
    if (creds == null) return;

    final durationSec = track.duration.inSeconds;
    final timestampSec = startedAt.millisecondsSinceEpoch ~/ 1000;

    final params = <String, String>{
      'method': 'track.scrobble',
      'artist': track.artist,
      'track': track.title,
      if (track.album.trim().isNotEmpty) 'album': track.album,
      if (durationSec > 0) 'duration': '$durationSec',
      'timestamp': '$timestampSec',
      'api_key': creds.apiKey,
      'sk': creds.sessionKey,
    };
    final sig = LastfmUtils.buildApiSig(params, creds.secret);
    final res = await _postJson({...params, 'api_sig': sig, 'format': 'json'});

    if (res == null || _isRetryableError(res)) {
      await _enqueueOffline(
        artist: track.artist,
        title: track.title,
        album: track.album,
        durationSec: durationSec,
        timestampSec: timestampSec,
      );
      _registerFailure();
      return;
    }

    if (_isInvalidSessionError(res)) {
      await _handleSessionExpired();
      return;
    }

    // Sucesso: zera backoff, atualiza contagem local do Last.fm em tempo real
    // e tenta drenar pendências da fila offline.
    _consecutiveFailures = 0;
    _nextRetryAt = null;
    if (track.id > 0) {
      unawaited(_incrementLocalLastfmCount(track.id));
    }
    unawaited(flushQueue(ignoreBackoff: true));
  }

  /// Incrementa `lastfmPlayCount` imediatamente após um scrobble bem-sucedido.
  Future<void> _incrementLocalLastfmCount(int trackId) async {
    try {
      final current = await _trackRepo.getById(trackId);
      if (current != null) {
        await _trackRepo.setImportedLastfmCounts({
          trackId: current.lastfmPlayCount + 1,
        });
      }
    } catch (_) {}
  }

  /// Sincroniza silenciosamente as contagens mais tocadas do Last.fm em segundo plano
  /// (1 chamada leve `user.getTopTracks` limit=200), evitando ter que importar manualmente.
  Future<void> syncRecentCountsQuietly({bool force = false}) async {
    if (_syncingCounts || !_account.isConnected) return;
    final now = DateTime.now();
    if (!force &&
        _lastAutoSyncAt != null &&
        now.difference(_lastAutoSyncAt!) < _minAutoSyncCooldown) {
      return;
    }

    final net = await SystemChannel.getNetworkState();
    if (!net.hasInternet) return;

    final apiKey = (await _settingsRepo.loadSecureApiKey()).trim();
    final username = _account.username?.trim() ?? '';
    if (apiKey.isEmpty || username.isEmpty) return;

    _syncingCounts = true;
    try {
      final res = await _getJson({
        'method': 'user.getTopTracks',
        'user': username,
        'api_key': apiKey,
        'limit': '200',
        'page': '1',
        'format': 'json',
      });
      final topTracks = res?['toptracks'];
      if (topTracks is! Map<String, dynamic>) return;
      final rawList = topTracks['track'];
      final items = rawList is List
          ? rawList
          : (rawList is Map<String, dynamic> ? [rawList] : const <dynamic>[]);
      if (items.isEmpty) return;

      final localTracks = await _trackRepo.getAll();
      if (localTracks.isEmpty) return;
      final byKey = <String, List<domain.Track>>{};
      for (final t in localTracks) {
        final k = LastfmUtils.trackMatchKey(t.artist, t.title);
        (byKey[k] ??= []).add(t);
      }

      final updates = <int, int>{};
      for (final item in items) {
        if (item is! Map<String, dynamic>) continue;
        final title = (item['name'] as String?)?.trim() ?? '';
        final artistObj = item['artist'];
        final artist = artistObj is Map<String, dynamic>
            ? (artistObj['name'] as String?)?.trim() ?? ''
            : (artistObj as String?)?.trim() ?? '';
        final count = int.tryParse('${item['playcount'] ?? ''}') ?? 0;
        if (title.isEmpty || artist.isEmpty || count <= 0) continue;
        final matched = byKey[LastfmUtils.trackMatchKey(artist, title)];
        if (matched == null) continue;
        for (final t in matched) {
          if (count > t.lastfmPlayCount) {
            updates[t.id] = count;
          }
        }
      }
      if (updates.isNotEmpty) {
        await _trackRepo.setImportedLastfmCounts(updates);
      }
      _lastAutoSyncAt = DateTime.now();
    } catch (_) {
      // Sincronização silenciosa: nunca interrompe o usuário.
    } finally {
      _syncingCounts = false;
    }
  }

  /// Reenvia scrobbles da fila offline em lotes de até 50, respeitando
  /// backoff crescente após falhas.
  Future<void> flushQueue({bool ignoreBackoff = false}) async {
    if (_flushing || !_account.isConnected) return;
    final settings = _settingsRepo.loadLastfm();
    if (settings.stopScrobbles || !settings.sendScrobbleOnPlay) return;

    if (!ignoreBackoff &&
        _nextRetryAt != null &&
        DateTime.now().isBefore(_nextRetryAt!)) {
      return;
    }

    final creds = await _loadWriteCredentials();
    if (creds == null) return;

    _flushing = true;
    try {
      // Remove itens com mais de 14 dias (o Last.fm rejeita timestamps antigos).
      final minTimestampSec = DateTime.now()
              .subtract(const Duration(days: _maxQueueAgeDays))
              .millisecondsSinceEpoch ~/
          1000;
      await (_db.delete(_db.scrobbleQueue)
            ..where((q) => q.timestampSec.isSmallerThanValue(minTimestampSec)))
          .go();

      while (true) {
        final batch = await (_db.select(_db.scrobbleQueue)
              ..orderBy([(q) => OrderingTerm.asc(q.timestampSec)])
              ..limit(_maxBatchSize))
            .get();
        if (batch.isEmpty) {
          _consecutiveFailures = 0;
          _nextRetryAt = null;
          break;
        }

        final params = <String, String>{
          'method': 'track.scrobble',
          'api_key': creds.apiKey,
          'sk': creds.sessionKey,
        };
        for (var i = 0; i < batch.length; i++) {
          final item = batch[i];
          params['artist[$i]'] = item.artist;
          params['track[$i]'] = item.title;
          if (item.album.trim().isNotEmpty) {
            params['album[$i]'] = item.album;
          }
          if (item.durationSec > 0) {
            params['duration[$i]'] = '${item.durationSec}';
          }
          params['timestamp[$i]'] = '${item.timestampSec}';
        }

        final sig = LastfmUtils.buildApiSig(params, creds.secret);
        final res =
            await _postJson({...params, 'api_sig': sig, 'format': 'json'});

        if (res == null || _isRetryableError(res)) {
          _registerFailure();
          break;
        }

        if (_isInvalidSessionError(res)) {
          // Descarta o lote atual? Não: mantém sessão expirada para o usuário
          // reconectar e reenviar, ou descarta se erro permanente de auth.
          await _handleSessionExpired();
          break;
        }

        // Lote enviado (ou erro permanente não recuperável): remove da fila.
        final ids = batch.map((e) => e.id).toList();
        await (_db.delete(_db.scrobbleQueue)..where((q) => q.id.isIn(ids)))
            .go();
        _consecutiveFailures = 0;
        _nextRetryAt = null;
      }
    } finally {
      _flushing = false;
    }
  }

  Stream<int> watchPendingQueueCount() {
    return _db
        .customSelect(
          'SELECT COUNT(*) AS cnt FROM scrobble_queue',
          readsFrom: {_db.scrobbleQueue},
        )
        .watchSingle()
        .map((r) => r.read<int>('cnt'));
  }

  /// Importa contagens de `user.getTopTracks` (overall, paginado) associando
  /// às faixas locais por artista+título (sem maiúsculas/acentos).
  /// Sobrescreve `lastfmPlayCount` (repetível, nunca altera `playCount` local).
  Future<({int matched, bool cancelled, bool hadError})> importTopTracks({
    required bool Function() isCancelled,
    required void Function(LastfmImportProgress) onProgress,
  }) async {
    final username = _account.username;
    final apiKey = (await _settingsRepo.loadSecureApiKey()).trim();
    if (username == null || username.isEmpty || apiKey.isEmpty) {
      return (matched: 0, cancelled: false, hadError: true);
    }

    // Indexa a biblioteca local em memória por (artista, título) normalizados.
    final allLocal = await _trackRepo.getAll();
    final localIndex = <String, List<int>>{};
    for (final t in allLocal) {
      final key = LastfmUtils.trackMatchKey(t.artist, t.title);
      localIndex.putIfAbsent(key, () => []).add(t.id);
    }

    var page = 1;
    var totalPages = 1;
    var matchedTotal = 0;

    while (page <= totalPages) {
      if (isCancelled()) {
        return (matched: matchedTotal, cancelled: true, hadError: false);
      }

      final res = await _getJson({
        'method': 'user.getTopTracks',
        'user': username,
        'period': 'overall',
        'limit': '200',
        'page': '$page',
        'api_key': apiKey,
        'format': 'json',
      });

      if (res == null) {
        return (matched: matchedTotal, cancelled: false, hadError: true);
      }

      final top = res['toptracks'];
      if (top is! Map<String, dynamic>) break;

      final attr = top['@attr'] as Map<String, dynamic>?;
      totalPages = int.tryParse('${attr?['totalPages'] ?? 1}') ?? 1;

      final rawTracks = top['track'];
      final list = rawTracks is List
          ? rawTracks
          : (rawTracks is Map ? [rawTracks] : const []);

      final pageUpdates = <int, int>{};
      for (final item in list) {
        if (item is! Map<String, dynamic>) continue;
        final title = (item['name'] as String?)?.trim() ?? '';
        final artistObj = item['artist'];
        final artist = artistObj is Map<String, dynamic>
            ? ((artistObj['name'] as String?)?.trim() ?? '')
            : '';
        final count = int.tryParse('${item['playcount'] ?? 0}') ?? 0;
        if (title.isEmpty || artist.isEmpty || count <= 0) continue;

        final ids = localIndex[LastfmUtils.trackMatchKey(artist, title)];
        if (ids != null) {
          for (final id in ids) {
            pageUpdates[id] = count;
          }
        }
      }

      if (pageUpdates.isNotEmpty) {
        matchedTotal += await _trackRepo.setImportedLastfmCounts(pageUpdates);
      }

      onProgress(
        LastfmImportProgress(
          page: page,
          totalPages: totalPages,
          matchedTracks: matchedTotal,
          done: page >= totalPages,
        ),
      );
      page++;
    }

    return (matched: matchedTotal, cancelled: false, hadError: false);
  }

  Future<void> _enqueueOffline({
    required String artist,
    required String title,
    required String album,
    required int durationSec,
    required int timestampSec,
  }) async {
    await _db.into(_db.scrobbleQueue).insert(
          ScrobbleQueueCompanion.insert(
            artist: artist,
            title: title,
            album: album,
            durationSec: durationSec,
            timestampSec: timestampSec,
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<bool> _hasReached16hLimit() async {
    final listenedMs = await _trackRepo.getListeningDurationMsLast24h();
    return LastfmUtils.hasExceeded16hLimit(listenedMs);
  }

  Future<({String apiKey, String secret, String sessionKey})?>
      _loadWriteCredentials() async {
    final apiKey = (await _settingsRepo.loadSecureApiKey()).trim();
    final secret = (await _settingsRepo.loadLastfmSecret()).trim();
    final sk = await _settingsRepo.loadLastfmSessionKey();
    if (apiKey.isEmpty || secret.isEmpty || sk == null || sk.isEmpty) {
      return null;
    }
    return (apiKey: apiKey, secret: secret, sessionKey: sk);
  }

  Future<String?> _fetchUserAvatar(String username, String apiKey) async {
    final res = await _getJson({
      'method': 'user.getInfo',
      'user': username,
      'api_key': apiKey,
      'format': 'json',
    });
    final user = res?['user'];
    if (user is! Map<String, dynamic>) return null;
    final images = user['image'];
    if (images is! List) return null;
    for (final size in ['extralarge', 'large', 'medium']) {
      for (final img in images) {
        if (img is Map<String, dynamic> && img['size'] == size) {
          final url = (img['#text'] as String?)?.trim();
          if (url != null && url.isNotEmpty) return url;
        }
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> _getJson(Map<String, String> query) async {
    try {
      final uri = Uri.https(_host, _path, query);
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.body.isEmpty) return null;
      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> _postJson(Map<String, String> body) async {
    try {
      final uri = Uri.https(_host, _path);
      final res = await _client
          .post(
            uri,
            headers: const {
              'User-Agent': _userAgent,
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body,
          )
          .timeout(_timeout);
      if (res.body.isEmpty) return null;
      final decoded = jsonDecode(res.body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  void _registerFailure() {
    _consecutiveFailures++;
    _nextRetryAt = DateTime.now().add(
      LastfmUtils.retryBackoff(_consecutiveFailures),
    );
  }

  Future<void> _handleSessionExpired() async {
    await _settingsRepo.markLastfmSessionExpired();
    _account = _account.copyWith(sessionExpired: true);
    _emitAccount();
  }

  static bool _isInvalidSessionError(Map<String, dynamic>? res) {
    final code = res?['error'];
    return code == 9 || code == 4 || code == 26;
  }

  static bool _isRetryableError(Map<String, dynamic>? res) {
    final code = res?['error'];
    return code == 11 || code == 16 || code == 29 || code == 8;
  }

  void _emitAccount() {
    if (!_accountController.isClosed) {
      _accountController.add(_account);
    }
  }

  Future<void> dispose() async {
    _autoSyncTimer?.cancel();
    await _accountController.close();
  }
}
