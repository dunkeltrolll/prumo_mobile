import 'package:drift/drift.dart';

import '../../domain/models/playlist_mix.dart';
import '../db/app_database.dart' as db;

/// Repositório para configurações de Mix e transições personalizadas por playlist.
class MixRepository {
  MixRepository(this._db);

  final db.AppDatabase _db;

  /// Observa a configuração de Mix de uma playlist (retorna padrão desligado se não existir).
  Stream<PlaylistMixConfig> watchConfig(int playlistId) {
    final query = _db.select(_db.playlistMixConfigs)
      ..where((t) => t.playlistId.equals(playlistId));
    return query.watchSingleOrNull().map(
          (row) => row == null
              ? PlaylistMixConfig(playlistId: playlistId)
              : _configToDomain(row),
        );
  }

  /// Lê a configuração de Mix uma vez.
  Future<PlaylistMixConfig> getConfig(int playlistId) async {
    final row = await (_db.select(_db.playlistMixConfigs)
          ..where((t) => t.playlistId.equals(playlistId)))
        .getSingleOrNull();
    return row == null
        ? PlaylistMixConfig(playlistId: playlistId)
        : _configToDomain(row);
  }

  /// Salva (insert ou update) a configuração de Mix da playlist.
  Future<void> saveConfig(PlaylistMixConfig config) async {
    await _db.into(_db.playlistMixConfigs).insertOnConflictUpdate(
          db.PlaylistMixConfigsCompanion.insert(
            playlistId: Value(config.playlistId),
            enabled: Value(config.enabled),
            mode: Value(config.mode.name),
            defaultPreset: Value(config.defaultPreset.name),
            defaultDurationMs: Value(config.defaultDurationMs.clamp(1000, 20000)),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  /// Liga ou desliga o Mix da playlist mantendo o modo e transições já salvos.
  Future<PlaylistMixConfig> setEnabled(int playlistId, bool enabled) async {
    final current = await getConfig(playlistId);
    final updated = current.copyWith(enabled: enabled);
    await saveConfig(updated);
    return updated;
  }

  /// Observa todas as transições personalizadas de uma playlist.
  Stream<Map<String, PlaylistTransition>> watchTransitions(int playlistId) {
    final query = _db.select(_db.playlistTransitions)
      ..where((t) => t.playlistId.equals(playlistId));
    return query.watch().map((rows) {
      final map = <String, PlaylistTransition>{};
      for (final row in rows) {
        final tr = _transitionToDomain(row);
        map[ActiveMixSession.pairKey(tr.fromTrackId, tr.toTrackId)] = tr;
      }
      return map;
    });
  }

  /// Lê todas as transições personalizadas de uma playlist.
  Future<Map<String, PlaylistTransition>> getTransitions(int playlistId) async {
    final rows = await (_db.select(_db.playlistTransitions)
          ..where((t) => t.playlistId.equals(playlistId)))
        .get();
    final map = <String, PlaylistTransition>{};
    for (final row in rows) {
      final tr = _transitionToDomain(row);
      map[ActiveMixSession.pairKey(tr.fromTrackId, tr.toTrackId)] = tr;
    }
    return map;
  }

  /// Carrega uma `ActiveMixSession` pronta para o `PlayerService` (retorna `null` se desligado).
  Future<ActiveMixSession?> loadActiveSession(int playlistId) async {
    final config = await getConfig(playlistId);
    if (!config.enabled) return null;
    final transitions = await getTransitions(playlistId);
    return ActiveMixSession(config: config, transitions: transitions);
  }

  /// Salva ou atualiza uma transição personalizada entre duas faixas.
  Future<void> saveTransition(PlaylistTransition transition) async {
    await _db.into(_db.playlistTransitions).insert(
          db.PlaylistTransitionsCompanion.insert(
            playlistId: transition.playlistId,
            fromTrackId: transition.fromTrackId,
            toTrackId: transition.toTrackId,
            preset: Value(transition.preset.name),
            volumeCurve: Value(transition.volumeCurve.name),
            eqMode: Value(transition.eqMode.name),
            filterMode: Value(transition.filterMode.name),
            durationMs: Value(transition.durationMs.clamp(1000, 20000)),
            bars: Value(transition.bars),
            cueOutMs: Value(transition.cueOutMs),
            cueInMs: Value(transition.cueInMs < 0 ? 0 : transition.cueInMs),
            tempoMatch: Value(transition.tempoMatch),
            updatedAt: Value(DateTime.now()),
          ),
          onConflict: DoUpdate(
            (old) => db.PlaylistTransitionsCompanion(
              preset: Value(transition.preset.name),
              volumeCurve: Value(transition.volumeCurve.name),
              eqMode: Value(transition.eqMode.name),
              filterMode: Value(transition.filterMode.name),
              durationMs: Value(transition.durationMs.clamp(1000, 20000)),
              bars: Value(transition.bars),
              cueOutMs: Value(transition.cueOutMs),
              cueInMs: Value(transition.cueInMs < 0 ? 0 : transition.cueInMs),
              tempoMatch: Value(transition.tempoMatch),
              updatedAt: Value(DateTime.now()),
            ),
            target: [
              _db.playlistTransitions.playlistId,
              _db.playlistTransitions.fromTrackId,
              _db.playlistTransitions.toTrackId,
            ],
          ),
        );
  }

  /// Remove uma transição personalizada (volta ao comportamento automático).
  Future<void> deleteTransition({
    required int playlistId,
    required int fromTrackId,
    required int toTrackId,
  }) async {
    await (_db.delete(_db.playlistTransitions)
          ..where(
            (t) =>
                t.playlistId.equals(playlistId) &
                t.fromTrackId.equals(fromTrackId) &
                t.toTrackId.equals(toTrackId),
          ))
        .go();
  }

  /// Atualiza BPM e/ou tom musical de uma faixa no banco.
  Future<void> updateTrackDjMetadata({
    required int trackId,
    double? bpm,
    String? musicalKey,
    bool clearBpm = false,
    bool clearKey = false,
  }) async {
    await (_db.update(_db.tracks)..where((t) => t.id.equals(trackId))).write(
      db.TracksCompanion(
        bpm: clearBpm
            ? const Value(null)
            : (bpm != null ? Value(bpm) : const Value.absent()),
        musicalKey: clearKey
            ? const Value(null)
            : (musicalKey != null ? Value(musicalKey) : const Value.absent()),
      ),
    );
  }

  static PlaylistMixConfig _configToDomain(db.PlaylistMixConfig row) =>
      PlaylistMixConfig(
        playlistId: row.playlistId,
        enabled: row.enabled,
        mode: MixMode.fromString(row.mode),
        defaultPreset: MixPreset.fromString(row.defaultPreset),
        defaultDurationMs: row.defaultDurationMs,
      );

  static PlaylistTransition _transitionToDomain(db.PlaylistTransition row) =>
      PlaylistTransition(
        playlistId: row.playlistId,
        fromTrackId: row.fromTrackId,
        toTrackId: row.toTrackId,
        preset: MixPreset.fromString(row.preset),
        volumeCurve: MixVolumeCurve.fromString(row.volumeCurve),
        eqMode: MixEqMode.fromString(row.eqMode),
        filterMode: MixFilterMode.fromString(row.filterMode),
        durationMs: row.durationMs,
        bars: row.bars,
        cueOutMs: row.cueOutMs,
        cueInMs: row.cueInMs,
        tempoMatch: row.tempoMatch,
      );
}
