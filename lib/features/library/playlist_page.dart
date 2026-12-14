import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path_pkg;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/camelot_wheel.dart';
import '../../core/utils/format.dart';
import '../../core/utils/m3u_codec.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/platform/audio_analyzer_channel.dart';
import '../../data/platform/backup_channel.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/playback_context.dart';
import '../../domain/models/playlist_mix.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';
import '../now_playing/widgets/mini_player.dart';
import '../shell/widgets/app_background.dart';
import 'mix_transition_editor_sheet.dart';
import 'playlist_dialogs.dart';
import 'providers/library_providers.dart';
import 'track_menu_sheet.dart';

enum _PlaylistSortMode { custom, title, artist, album, duration, bpmMix }

/// Tela de detalhe de uma playlist no modelo Spotify Android adaptado à estética Prumo:
/// capa grande (foto personalizada ou mosaico 2x2), título, descrição, duração total,
/// barra de ações (+ Adicionar, Editar/reordenar, Classificar, Nome e detalhes, Mix)
/// e lista limpa sem "criado por", "público/privado", "salvamentos" nem "adicionada em".
class PlaylistPage extends ConsumerStatefulWidget {
  const PlaylistPage.user({
    super.key,
    required PlaylistSummary this.userPlaylist,
  }) : autoKind = null;

  const PlaylistPage.auto({
    super.key,
    required AutoPlaylistKind this.autoKind,
  }) : userPlaylist = null;

  final PlaylistSummary? userPlaylist;
  final AutoPlaylistKind? autoKind;

  bool get isUserPlaylist => userPlaylist != null;

  @override
  ConsumerState<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends ConsumerState<PlaylistPage> {
  late String _title;
  String? _description;
  String? _coverPath;

  bool _editMode = false;
  bool _searching = false;
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  _PlaylistSortMode _sortMode = _PlaylistSortMode.custom;

  bool _analyzingMix = false;
  int _analyzedCount = 0;
  int _analyzeTotal = 0;

  @override
  void initState() {
    super.initState();
    _title = widget.userPlaylist?.name ?? autoPlaylistTitle(widget.autoKind!);
    _description = widget.userPlaylist?.description;
    _coverPath = widget.userPlaylist?.coverPath;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleMix(PlaylistMixConfig current) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final mixRepo = ref.read(mixRepositoryProvider);
    final updated = await mixRepo.setEnabled(playlistId, !current.enabled);
    final player = ref.read(playerServiceProvider);
    if (player.activeMixSession?.config.playlistId == playlistId ||
        (updated.enabled && player.queue.context.subtitle == _title)) {
      final session =
          updated.enabled ? await mixRepo.loadActiveSession(playlistId) : null;
      await player.setActiveMixSession(session);
    }
    if (!mounted) return;
    showPrumoSnack(
      context,
      updated.enabled ? AppStrings.mixEnabledSnack : AppStrings.mixDisabledSnack,
    );
  }

  Future<void> _toggleMixMode(PlaylistMixConfig current) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final nextMode =
        current.mode == MixMode.auto ? MixMode.custom : MixMode.auto;
    final mixRepo = ref.read(mixRepositoryProvider);
    await mixRepo.saveConfig(current.copyWith(mode: nextMode));
    final player = ref.read(playerServiceProvider);
    if (player.activeMixSession?.config.playlistId == playlistId) {
      final session = await mixRepo.loadActiveSession(playlistId);
      await player.setActiveMixSession(session);
    }
  }

  Future<void> _sortForMix(List<Track> tracks) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null || tracks.length < 2) return;
    final sorted = CamelotWheel.sortForMix(tracks);
    await ref
        .read(playlistRepositoryProvider)
        .reorderTracks(playlistId, sorted.map((t) => t.id).toList());
    if (!mounted) return;
    setState(() => _sortMode = _PlaylistSortMode.custom);
    showPrumoSnack(context, AppStrings.mixSortedSnack);
  }

  Future<void> _analyzeMissingDjMetadata(List<Track> tracks) async {
    if (_analyzingMix) return;
    final targets = tracks
        .where((t) => t.isLocal && (t.bpm == null || t.musicalKey == null))
        .toList();
    if (targets.isEmpty) {
      showPrumoSnack(context, AppStrings.mixAnalyzedDone);
      return;
    }
    setState(() {
      _analyzingMix = true;
      _analyzedCount = 0;
      _analyzeTotal = targets.length;
    });
    final mixRepo = ref.read(mixRepositoryProvider);
    for (final t in targets) {
      if (!mounted) break;
      final res = await AudioAnalyzerChannel.analyzeTrack(
        trackId: t.id,
        filePath: t.path,
        buckets: 180,
      );
      if (res != null) {
        await mixRepo.updateTrackDjMetadata(
          trackId: t.id,
          bpm: t.bpm ?? res.bpm,
          musicalKey: t.musicalKey ?? res.camelotKey,
        );
      }
      if (mounted) {
        setState(() => _analyzedCount++);
      }
    }
    if (!mounted) return;
    setState(() => _analyzingMix = false);
    showPrumoSnack(context, AppStrings.mixAnalyzedDone);
  }

  Future<void> _playPlaylist(
    List<Track> tracks, {
    int startIndex = 0,
    required PlaylistMixConfig? mixConfig,
    required Map<String, PlaylistTransition> transitions,
  }) async {
    if (tracks.isEmpty) return;
    final session = (mixConfig != null && mixConfig.enabled)
        ? ActiveMixSession(config: mixConfig, transitions: transitions)
        : null;
    await ref.read(playerServiceProvider).playQueue(
          tracks,
          startIndex: startIndex,
          context: PlaybackContext.playlist(_title),
          mixSession: session,
        );
  }

  Future<void> _reorderInDb(
    List<Track> tracks,
    int oldIndex,
    int newIndex, {
    bool alreadyAdjusted = false,
  }) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final list = List<Track>.of(tracks);
    if (!alreadyAdjusted && newIndex > oldIndex) newIndex -= 1;
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= list.length ||
        newIndex < 0 ||
        newIndex >= list.length) {
      return;
    }
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    await ref
        .read(playlistRepositoryProvider)
        .reorderTracks(playlistId, list.map((t) => t.id).toList());
  }

  Future<void> _showMovePositionSheet(List<Track> tracks, int index) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final p = context.palette;
    final track = tracks[index];

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: p.sheetFill,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.itemTitle(p),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            if (index > 0)
              ListTile(
                leading: Icon(Icons.vertical_align_top_rounded, color: p.gold),
                title: Text('Mover para o topo (1º)', style: AppText.body(p)),
                onTap: () => Navigator.of(ctx).pop('top'),
              ),
            if (index < tracks.length - 1)
              ListTile(
                leading:
                    Icon(Icons.vertical_align_bottom_rounded, color: p.accent),
                title: Text(
                  'Mover para o final (${tracks.length}º)',
                  style: AppText.body(p),
                ),
                onTap: () => Navigator.of(ctx).pop('bottom'),
              ),
            ListTile(
              leading: Icon(Icons.format_list_numbered_rounded,
                  color: p.textPrimary),
              title: Text('Escolher posição exata...', style: AppText.body(p)),
              onTap: () => Navigator.of(ctx).pop('exact'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.accentPink),
              title: Text(
                'Remover da playlist',
                style: AppText.body(p).copyWith(color: AppColors.accentPink),
              ),
              onTap: () => Navigator.of(ctx).pop('remove'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;

    if (action == 'top') {
      await _reorderInDb(tracks, index, 0);
    } else if (action == 'bottom') {
      await _reorderInDb(tracks, index, tracks.length);
    } else if (action == 'remove') {
      await ref
          .read(playlistRepositoryProvider)
          .removeTrack(playlistId, track.id);
      if (mounted) showPrumoSnack(context, AppStrings.removedFromPlaylist);
    } else if (action == 'exact') {
      final ctrl = TextEditingController(text: '${index + 1}');
      final targetPos = await showDialog<int>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: p.sheetFill,
          title: Text('Mover para posição', style: AppText.title(p)),
          content: TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            style: AppText.body(p),
            decoration: InputDecoration(
              hintText: '1 a ${tracks.length}',
              hintStyle: AppText.caption(p),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(AppStrings.cancel),
            ),
            TextButton(
              onPressed: () {
                final v = int.tryParse(ctrl.text.trim());
                if (v != null) {
                  Navigator.of(ctx).pop(v.clamp(1, tracks.length));
                }
              },
              child: const Text(AppStrings.save),
            ),
          ],
        ),
      );
      ctrl.dispose();
      if (targetPos != null) {
        final dest = targetPos - 1;
        await _reorderInDb(tracks, index, dest > index ? dest + 1 : dest);
      }
    }
  }

  Future<void> _showEditDetailsSheet() async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final nameCtrl = TextEditingController(text: _title);
    final descCtrl = TextEditingController(text: _description ?? '');
    String? draftCover = _coverPath;
    bool coverChanged = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final p = ctx.palette;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: p.sheetFill,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.card),
                ),
                border: Border(top: BorderSide(color: p.glassBorder)),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Nome e detalhes',
                    style: AppText.title(p).copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                        child: (draftCover != null &&
                                File(draftCover!).existsSync())
                            ? Image.file(
                                File(draftCover!),
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 76,
                                height: 76,
                                color: p.glassFill,
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.queue_music_rounded,
                                  color: p.accentSoft,
                                  size: 32,
                                ),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            PillChip(
                              label: 'Escolher foto',
                              icon: Icons.photo_library_outlined,
                              variant: PillChipVariant.accent,
                              onTap: () async {
                                final picked = await FilePicker.pickFile(
                                  type: FileType.image,
                                );
                                if (picked == null) return;
                                final bytes = await picked.readAsBytes();
                                if (bytes.isEmpty) return;
                                final dir =
                                    await getApplicationSupportDirectory();
                                final folder = Directory(
                                  path_pkg.join(dir.path, 'playlist_covers'),
                                );
                                if (!await folder.exists()) {
                                  await folder.create(recursive: true);
                                }
                                final out = File(
                                  path_pkg.join(
                                    folder.path,
                                    'pl_${playlistId}_${DateTime.now().millisecondsSinceEpoch}.img',
                                  ),
                                );
                                await out.writeAsBytes(bytes, flush: true);
                                setModalState(() {
                                  draftCover = out.path;
                                  coverChanged = true;
                                });
                              },
                            ),
                            if (draftCover != null)
                              PillChip(
                                label: AppStrings.remove,
                                onTap: () => setModalState(() {
                                  draftCover = null;
                                  coverChanged = true;
                                }),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: nameCtrl,
                    style: AppText.body(p),
                    decoration: InputDecoration(
                      labelText: 'Nome da playlist',
                      labelStyle: AppText.caption(p),
                      filled: true,
                      fillColor: p.glassFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    minLines: 2,
                    style: AppText.body(p),
                    decoration: InputDecoration(
                      labelText: 'Descrição (opcional)',
                      labelStyle: AppText.caption(p),
                      filled: true,
                      fillColor: p.glassFill,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.small),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text(AppStrings.cancel),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      PillChip(
                        label: AppStrings.save,
                        variant: PillChipVariant.gold,
                        height: AppSizes.pillButtonHeight - 4,
                        onTap: () => Navigator.of(ctx).pop(true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (saved == true && mounted) {
      final newName = nameCtrl.text.trim().isEmpty ? _title : nameCtrl.text.trim();
      final newDesc = descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim();
      await ref.read(playlistRepositoryProvider).updatePlaylistDetails(
            id: playlistId,
            name: newName,
            description: newDesc,
            coverPath: draftCover,
            updateCover: coverChanged,
          );
      if (mounted) {
        setState(() {
          _title = newName;
          _description = newDesc;
          if (coverChanged) _coverPath = draftCover;
        });
      }
    }
    nameCtrl.dispose();
    descCtrl.dispose();
  }

  Future<void> _showAddTracksSheet(List<Track> currentTracks) async {
    final playlistId = widget.userPlaylist?.id;
    if (playlistId == null) return;
    final allTracks = await ref.read(trackRepositoryProvider).getAll();
    if (!mounted) return;
    final existingIds = currentTracks.map((t) => t.id).toSet();
    final filterCtrl = TextEditingController();
    var query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final p = ctx.palette;
          final filtered = query.isEmpty
              ? allTracks
              : allTracks.where((t) {
                  final q = query.toLowerCase();
                  return t.title.toLowerCase().contains(q) ||
                      t.artist.toLowerCase().contains(q) ||
                      t.album.toLowerCase().contains(q);
                }).toList();
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.82,
            decoration: BoxDecoration(
              color: p.sheetFill,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadii.card),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Adicionar músicas',
                        style: AppText.title(p).copyWith(fontSize: 19),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Concluir'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: filterCtrl,
                  style: AppText.body(p),
                  onChanged: (v) => setModalState(() => query = v.trim()),
                  decoration: InputDecoration(
                    hintText: 'Buscar por música, artista ou álbum...',
                    hintStyle: AppText.caption(p),
                    prefixIcon: Icon(Icons.search_rounded, color: p.textSecondary),
                    isDense: true,
                    filled: true,
                    fillColor: p.glassFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (_, idx) {
                      final t = filtered[idx];
                      final added = existingIds.contains(t.id);
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: TrackArtwork(
                          coverPath: t.coverPath,
                          size: 42,
                          radius: AppRadii.small,
                        ),
                        title: Text(
                          t.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(p).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${t.artist} · ${t.album}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption(p),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            added
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            color: added ? p.gold : p.textSecondary,
                          ),
                          onPressed: () async {
                            if (added) {
                              final addAnyway =
                                  await showDuplicateTrackInPlaylistDialog(
                                ctx,
                                playlistName: _title,
                              );
                              if (!addAnyway) return;
                            }
                            await ref
                                .read(playlistRepositoryProvider)
                                .addTrack(playlistId, t.id);
                            setModalState(() => existingIds.add(t.id));
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
    filterCtrl.dispose();
  }

  Future<void> _exportM3u(List<Track> tracks) async {
    if (tracks.isEmpty) return;
    try {
      final dir = await getTemporaryDirectory();
      final safeName =
          _title.replaceAll(RegExp(r'[^\w\s\-]'), '').trim().replaceAll(' ', '_');
      final fileName = '${safeName.isEmpty ? 'playlist' : safeName}.m3u';
      final tempFile = File(path_pkg.join(dir.path, fileName));
      await tempFile.writeAsString(M3uCodec.encode(tracks), flush: true);
      final saved = await BackupChannel.exportWithSaf(
        tempPath: tempFile.path,
        suggestedName: fileName,
      );
      try {
        await tempFile.delete();
      } catch (_) {}
      if (!mounted) return;
      if (saved != null) {
        showPrumoSnack(context, 'Playlist exportada como $fileName.');
      }
    } catch (_) {
      if (mounted) {
        showPrumoSnack(context, 'Não foi possível exportar a playlist.');
      }
    }
  }

  Future<void> _showSortSheet(List<Track> tracks) async {
    final p = context.palette;
    final chosen = await showModalBottomSheet<_PlaylistSortMode>(
      context: context,
      backgroundColor: p.sheetFill,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Text('Classificar por', style: AppText.itemTitle(p)),
            const SizedBox(height: AppSpacing.xs),
            for (final item in const [
              (_PlaylistSortMode.custom, 'Ordem personalizada'),
              (_PlaylistSortMode.title, 'Título (A–Z)'),
              (_PlaylistSortMode.artist, 'Artista (A–Z)'),
              (_PlaylistSortMode.album, 'Álbum (A–Z)'),
              (_PlaylistSortMode.duration, 'Duração'),
              (_PlaylistSortMode.bpmMix, 'BPM e Harmonia (Mix)'),
            ])
              ListTile(
                title: Text(item.$2, style: AppText.body(p)),
                trailing: _sortMode == item.$1
                    ? Icon(Icons.check_rounded, color: p.gold)
                    : null,
                onTap: () => Navigator.of(ctx).pop(item.$1),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    if (chosen == _PlaylistSortMode.bpmMix && widget.isUserPlaylist) {
      await _sortForMix(tracks);
      return;
    }
    setState(() => _sortMode = chosen);
  }

  List<Track> _applySortAndFilter(List<Track> raw) {
    var list = List<Track>.of(raw);
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.artist.toLowerCase().contains(q) ||
                t.album.toLowerCase().contains(q),
          )
          .toList();
    }
    switch (_sortMode) {
      case _PlaylistSortMode.custom:
        break;
      case _PlaylistSortMode.title:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case _PlaylistSortMode.artist:
        list.sort((a, b) => a.artist.toLowerCase().compareTo(b.artist.toLowerCase()));
      case _PlaylistSortMode.album:
        list.sort((a, b) => a.album.toLowerCase().compareTo(b.album.toLowerCase()));
      case _PlaylistSortMode.duration:
        list.sort((a, b) => a.durationMs.compareTo(b.durationMs));
      case _PlaylistSortMode.bpmMix:
        list = CamelotWheel.sortForMix(list);
    }
    return list;
  }

  static String _formatTotalDuration(List<Track> tracks) {
    final totalMs = tracks.fold<int>(0, (sum, t) => sum + t.durationMs);
    final totalMin = (totalMs / 60000).round();
    if (totalMin <= 0) return '';
    if (totalMin < 60) return '$totalMin min';
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}min';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final currentTrackId = ref.watch(currentTrackIdProvider);
    final tracksAsync = widget.isUserPlaylist
        ? ref.watch(userPlaylistTracksProvider(widget.userPlaylist!.id))
        : ref.watch(autoPlaylistTracksProvider(widget.autoKind!));
    final mixConfig = widget.isUserPlaylist
        ? ref.watch(playlistMixConfigProvider(widget.userPlaylist!.id)).value
        : null;
    final mixTransitions = widget.isUserPlaylist
        ? (ref
                .watch(playlistTransitionsProvider(widget.userPlaylist!.id))
                .value ??
            const <String, PlaylistTransition>{})
        : const <String, PlaylistTransition>{};
    final mixEnabled = mixConfig?.enabled ?? false;
    final shuffleOn = ref.watch(queueProvider).value?.shuffle ?? false;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barra superior compacta (Voltar + Ações da playlist)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    0,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                      if (_editMode) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Arraste ou toque nos pontos para mover',
                            style: AppText.caption(p).copyWith(
                              color: p.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        PillChip(
                          label: 'Concluir',
                          variant: PillChipVariant.gold,
                          onTap: () => setState(() => _editMode = false),
                        ),
                      ] else ...[
                        const Spacer(),
                        if (widget.isUserPlaylist)
                          IconButton(
                            tooltip: AppStrings.delete,
                            onPressed: () async {
                              final deleted = await showDeletePlaylistDialog(
                                context,
                                ref,
                                PlaylistSummary(
                                  id: widget.userPlaylist!.id,
                                  name: _title,
                                  trackCount: widget.userPlaylist!.trackCount,
                                ),
                              );
                              if (deleted && context.mounted) {
                                Navigator.of(context).pop();
                              }
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: AppSizes.iconSm + 2,
                              color: p.textSecondary,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),

                Expanded(
                  child: tracksAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (rawTracks) {
                      final tracks = _editMode
                          ? rawTracks
                          : _applySortAndFilter(rawTracks);
                      final durLabel = _formatTotalDuration(rawTracks);
                      final metaLine = [
                        formatTrackCount(rawTracks.length),
                        if (durLabel.isNotEmpty) durLabel,
                      ].join(' · ');

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Cabeçalho estilo Spotify Android (Capa + Nome + Descrição + Duração)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screen,
                              AppSpacing.xs,
                              AppSpacing.screen,
                              AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    GestureDetector(
                                      onTap: widget.isUserPlaylist
                                          ? _showEditDetailsSheet
                                          : null,
                                      child: _PlaylistCoverArt(
                                        coverPath: _coverPath,
                                        tracks: rawTracks,
                                        autoKind: widget.autoKind,
                                        size: 112,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppText.title(p).copyWith(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          if (_description != null &&
                                              _description!.isNotEmpty) ...[
                                            const SizedBox(height: 3),
                                            Text(
                                              _description!,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: AppText.caption(p)
                                                  .copyWith(color: p.textSecondary),
                                            ),
                                          ],
                                          const SizedBox(height: 4),
                                          Text(
                                            metaLine,
                                            style: AppText.caption(p).copyWith(
                                              color: p.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.md),

                                // Barra principal estilo Spotify: Lupa, Aleatório, Mix ... Play dourado circular
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Buscar na playlist',
                                      onPressed: () {
                                        setState(() {
                                          _searching = !_searching;
                                          if (!_searching) {
                                            _searchCtrl.clear();
                                            _searchQuery = '';
                                          }
                                        });
                                      },
                                      icon: Icon(
                                        _searching
                                            ? Icons.close_rounded
                                            : Icons.search_rounded,
                                        color: _searching
                                            ? p.gold
                                            : p.textSecondary,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: AppStrings.shuffle,
                                      onPressed: tracks.isEmpty
                                          ? null
                                          : () => ref
                                              .read(playerServiceProvider)
                                              .playShuffled(
                                                tracks,
                                                context:
                                                    PlaybackContext.playlist(
                                                  _title,
                                                ),
                                              ),
                                      icon: Icon(
                                        Icons.shuffle_rounded,
                                        color: shuffleOn
                                            ? p.accent
                                            : p.textSecondary,
                                      ),
                                    ),
                                    if (widget.isUserPlaylist &&
                                        rawTracks.length >= 2) ...[
                                      const SizedBox(width: AppSpacing.xs),
                                      PillChip(
                                        label: AppStrings.mixButton,
                                        icon: Icons.graphic_eq_rounded,
                                        variant: mixEnabled
                                            ? PillChipVariant.accent
                                            : PillChipVariant.neutral,
                                        height: 34,
                                        onTap: () => _toggleMix(
                                          mixConfig ??
                                              PlaylistMixConfig(
                                                playlistId:
                                                    widget.userPlaylist!.id,
                                              ),
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    // Botão grande circular de Play (dourado do Prumo)
                                    Material(
                                      color: tracks.isEmpty
                                          ? p.glassFill
                                          : p.gold,
                                      shape: const CircleBorder(),
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: tracks.isEmpty
                                            ? null
                                            : () => _playPlaylist(
                                                  tracks,
                                                  mixConfig: mixConfig,
                                                  transitions: mixTransitions,
                                                ),
                                        child: SizedBox(
                                          width: 48,
                                          height: 48,
                                          child: Icon(
                                            Icons.play_arrow_rounded,
                                            size: 30,
                                            color: tracks.isEmpty
                                                ? p.textTertiary
                                                : AppColors.onGold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // Campo de busca inline (animado)
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 200),
                                  child: _searching
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.xs,
                                          ),
                                          child: TextField(
                                            controller: _searchCtrl,
                                            style: AppText.body(p),
                                            onChanged: (v) => setState(
                                              () => _searchQuery = v.trim(),
                                            ),
                                            decoration: InputDecoration(
                                              hintText:
                                                  'Filtrar músicas desta playlist...',
                                              hintStyle: AppText.caption(p),
                                              isDense: true,
                                              filled: true,
                                              fillColor: p.glassFill,
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.pill,
                                                ),
                                                borderSide: BorderSide.none,
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),

                                // Chips estilo Spotify (+ Adicionar, Editar, Classificar, Nome e detalhes)
                                if (widget.isUserPlaylist) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        PillChip(
                                          label: 'Adicionar',
                                          icon: Icons.add_rounded,
                                          onTap: () =>
                                              _showAddTracksSheet(rawTracks),
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        PillChip(
                                          label: _editMode ? 'Concluir' : 'Editar',
                                          icon: _editMode
                                              ? Icons.check_rounded
                                              : Icons.reorder_rounded,
                                          variant: _editMode
                                              ? PillChipVariant.gold
                                              : PillChipVariant.neutral,
                                          onTap: rawTracks.isEmpty
                                              ? null
                                              : () => setState(() {
                                                    _editMode = !_editMode;
                                                    if (_editMode) {
                                                      _sortMode =
                                                          _PlaylistSortMode
                                                              .custom;
                                                    }
                                                  }),
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        PillChip(
                                          label: 'Classificar',
                                          icon: Icons.swap_vert_rounded,
                                          onTap: rawTracks.length < 2
                                              ? null
                                              : () => _showSortSheet(rawTracks),
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        PillChip(
                                          label: 'Nome e detalhes',
                                          icon: Icons.edit_outlined,
                                          onTap: _showEditDetailsSheet,
                                        ),
                                        const SizedBox(width: AppSpacing.xs),
                                        PillChip(
                                          label: 'Exportar .m3u',
                                          icon: Icons.ios_share_rounded,
                                          onTap: rawTracks.isEmpty
                                              ? null
                                              : () => _exportM3u(rawTracks),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                // Barra secundária do Mix (animada, quando Mix está ligado)
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  child: (widget.isUserPlaylist &&
                                          mixEnabled &&
                                          rawTracks.length >= 2 &&
                                          !_editMode)
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: AppSpacing.sm,
                                          ),
                                          child: SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: [
                                                PillChip(
                                                  label: mixConfig!.mode ==
                                                          MixMode.auto
                                                      ? AppStrings.mixModeAuto
                                                      : AppStrings.mixModeCustom,
                                                  icon: Icons.tune_rounded,
                                                  variant:
                                                      PillChipVariant.accent,
                                                  onTap: () =>
                                                      _toggleMixMode(mixConfig),
                                                ),
                                                const SizedBox(
                                                    width: AppSpacing.xs),
                                                PillChip(
                                                  label:
                                                      AppStrings.mixSortHarmonic,
                                                  icon: Icons
                                                      .auto_fix_high_rounded,
                                                  onTap: () =>
                                                      _sortForMix(rawTracks),
                                                ),
                                                const SizedBox(
                                                    width: AppSpacing.xs),
                                                PillChip(
                                                  label: _analyzingMix
                                                      ? '${AppStrings.mixAnalyzingProgress} $_analyzedCount/$_analyzeTotal'
                                                      : AppStrings
                                                          .mixAnalyzeTracks,
                                                  icon: Icons.analytics_outlined,
                                                  onTap: _analyzingMix
                                                      ? null
                                                      : () =>
                                                          _analyzeMissingDjMetadata(
                                                            rawTracks,
                                                          ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),

                          // Lista de faixas (Modo Edição com arrastar OU Lista normal/Mix)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screen,
                              ),
                              child: GlassCard(
                                blur: false,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xs,
                                ),
                                child: tracks.isEmpty
                                    ? const EmptyState(
                                        message: AppStrings.playlistEmpty,
                                        mascotSize: AppSizes.mascotSmall,
                                      )
                                    : _editMode
                                        ? ReorderableListView.builder(
                                            buildDefaultDragHandles: false,
                                            itemCount: tracks.length,
                                            onReorderItem: (oldIdx, newIdx) =>
                                                _reorderInDb(
                                              tracks,
                                              oldIdx,
                                              newIdx,
                                              alreadyAdjusted: true,
                                            ),
                                            itemBuilder: (context, index) {
                                              final t = tracks[index];
                                              return ListTile(
                                                key: ValueKey(
                                                  'edit_${t.id}_$index',
                                                ),
                                                dense: true,
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: AppSpacing.xs,
                                                ),
                                                leading: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    ReorderableDragStartListener(
                                                      index: index,
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(right: 8),
                                                        child: Icon(
                                                          Icons
                                                              .drag_handle_rounded,
                                                          color:
                                                              p.textSecondary,
                                                        ),
                                                      ),
                                                    ),
                                                    TrackArtwork(
                                                      coverPath: t.coverPath,
                                                      size: 40,
                                                      radius: AppRadii.small,
                                                    ),
                                                  ],
                                                ),
                                                title: Text(
                                                  '${index + 1}. ${t.title}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppText.body(p)
                                                      .copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                subtitle: Text(
                                                  '${t.artist} · ${t.album}',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: AppText.caption(p),
                                                ),
                                                trailing: IconButton(
                                                  tooltip: 'Mover posição',
                                                  icon: Icon(
                                                    Icons.more_vert_rounded,
                                                    color: p.gold,
                                                  ),
                                                  onPressed: () =>
                                                      _showMovePositionSheet(
                                                    tracks,
                                                    index,
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : ListView.builder(
                                            padding: EdgeInsets.zero,
                                            itemCount: tracks.length,
                                            itemBuilder: (context, index) {
                                              final track = tracks[index];
                                              final isCurrent =
                                                  track.id == currentTrackId;
                                              final row = _SpotifyTrackRow(
                                                index: index,
                                                track: track,
                                                isCurrent: isCurrent,
                                                showDjBadges: mixEnabled,
                                                onTap: () => _playPlaylist(
                                                  tracks,
                                                  startIndex: index,
                                                  mixConfig: mixConfig,
                                                  transitions: mixTransitions,
                                                ),
                                                onMoreTap: () =>
                                                    showTrackMenuSheet(
                                                  context,
                                                  track,
                                                  playlistId:
                                                      widget.userPlaylist?.id,
                                                ),
                                              );

                                              if (!widget.isUserPlaylist ||
                                                  !mixEnabled ||
                                                  index >= tracks.length - 1) {
                                                return row;
                                              }

                                              final nextTrack =
                                                  tracks[index + 1];
                                              final session = ActiveMixSession(
                                                config: mixConfig!,
                                                transitions: mixTransitions,
                                              );
                                              final tr = session
                                                  .resolveTransition(
                                                track,
                                                nextTrack,
                                              );
                                              final isCustom = mixTransitions
                                                  .containsKey(
                                                ActiveMixSession.pairKey(
                                                  track.id,
                                                  nextTrack.id,
                                                ),
                                              );
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  row,
                                                  _SpotifyMixConnector(
                                                    transition: tr,
                                                    isCustom: isCustom,
                                                    fromTrack: track,
                                                    toTrack: nextTrack,
                                                    onTap: () =>
                                                        showMixTransitionEditorSheet(
                                                      context,
                                                      playlistId: widget
                                                          .userPlaylist!.id,
                                                      fromTrack: track,
                                                      toTrack: nextTrack,
                                                      initial: tr,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.sm,
                  ),
                  child: MiniPlayer(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Capa da playlist: foto personalizada OU mosaico 2x2 automático das primeiras capas.
class _PlaylistCoverArt extends StatelessWidget {
  const _PlaylistCoverArt({
    required this.coverPath,
    required this.tracks,
    required this.autoKind,
    required this.size,
  });

  final String? coverPath;
  final List<Track> tracks;
  final AutoPlaylistKind? autoKind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (coverPath != null && File(coverPath!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.item),
        child: Image.file(
          File(coverPath!),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    final distinctCovers = <String>[];
    for (final t in tracks) {
      final c = t.coverPath;
      if (c != null &&
          c.isNotEmpty &&
          !distinctCovers.contains(c) &&
          File(c).existsSync()) {
        distinctCovers.add(c);
        if (distinctCovers.length == 4) break;
      }
    }

    if (distinctCovers.length >= 4) {
      final half = size / 2;
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.item),
        child: SizedBox(
          width: size,
          height: size,
          child: Column(
            children: [
              Row(
                children: [
                  Image.file(File(distinctCovers[0]),
                      width: half, height: half, fit: BoxFit.cover),
                  Image.file(File(distinctCovers[1]),
                      width: half, height: half, fit: BoxFit.cover),
                ],
              ),
              Row(
                children: [
                  Image.file(File(distinctCovers[2]),
                      width: half, height: half, fit: BoxFit.cover),
                  Image.file(File(distinctCovers[3]),
                      width: half, height: half, fit: BoxFit.cover),
                ],
              ),
            ],
          ),
        ),
      );
    }

    if (distinctCovers.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.item),
        child: Image.file(
          File(distinctCovers.first),
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.item),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.accent.withValues(alpha: 0.45), p.glassFill],
        ),
        border: Border.all(color: p.glassBorder),
      ),
      alignment: Alignment.center,
      child: Icon(
        autoKind != null ? autoPlaylistIcon(autoKind!) : Icons.queue_music_rounded,
        color: autoKind != null ? p.gold : p.accentSoft,
        size: 42,
      ),
    );
  }
}

/// Linha de faixa limpa no estilo Spotify Android (sem "Adicionada em").
class _SpotifyTrackRow extends StatelessWidget {
  const _SpotifyTrackRow({
    required this.index,
    required this.track,
    required this.isCurrent,
    required this.showDjBadges,
    required this.onTap,
    required this.onMoreTap,
  });

  final int index;
  final Track track;
  final bool isCurrent;
  final bool showDjBadges;
  final VoidCallback onTap;
  final VoidCallback onMoreTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      onLongPress: onMoreTap,
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${index + 1}',
                textAlign: TextAlign.center,
                style: AppText.caption(p).copyWith(
                  color: isCurrent ? p.gold : p.textTertiary,
                  fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            TrackArtwork(
              coverPath: track.coverPath,
              size: 44,
              radius: AppRadii.small,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(p).copyWith(
                      color: isCurrent ? p.gold : p.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${track.artist} · ${track.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(p),
                  ),
                  if (showDjBadges &&
                      (track.bpm != null || track.musicalKey != null)) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (track.bpm != null)
                          _MiniDjTag(
                            text: '${track.bpm!.round()} BPM',
                            color: p.accentSoft,
                          ),
                        if (track.bpm != null && track.musicalKey != null)
                          const SizedBox(width: 4),
                        if (track.musicalKey != null)
                          _MiniDjTag(
                            text: track.musicalKey!,
                            color: p.gold,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              track.durationMs > 0 ? formatDuration(track.duration) : '',
              style: AppText.caption(p).copyWith(
                color: isCurrent ? p.gold : p.textSecondary,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: p.textSecondary,
              ),
              onPressed: onMoreTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniDjTag extends StatelessWidget {
  const _MiniDjTag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// Conector de transição estilo Spotify Mix entre duas faixas adjacentes.
class _SpotifyMixConnector extends StatelessWidget {
  const _SpotifyMixConnector({
    required this.transition,
    required this.isCustom,
    required this.fromTrack,
    required this.toTrack,
    required this.onTap,
  });

  final PlaylistTransition transition;
  final bool isCustom;
  final Track fromTrack;
  final Track toTrack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final presetName = switch (transition.preset) {
      MixPreset.fade => 'Fade',
      MixPreset.rise => 'Rise',
      MixPreset.blend => 'Blend',
      MixPreset.overlap => 'Overlap',
      MixPreset.wave => 'Wave',
      MixPreset.slam => 'Slam',
    };
    final sec = (transition.durationMs / 1000).toStringAsFixed(0);
    final compat = CamelotWheel.compatibility(
      fromTrack.musicalKey,
      toTrack.musicalKey,
    );
    final harmonic = compat == CamelotCompatibility.perfect ||
        compat == CamelotCompatibility.harmonic;
    final accentColor = isCustom ? p.gold : p.accentSoft;

    return Padding(
      padding: const EdgeInsets.only(left: 34, right: 8, top: 2, bottom: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: Row(
          children: [
            Container(
              width: 2,
              height: 24,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [p.accent, p.gold],
                ),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.32),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.waves_rounded, size: 14, color: accentColor),
                    const SizedBox(width: 6),
                    Text(
                      isCustom ? '$presetName · ${sec}s' : 'Auto · $presetName ${sec}s',
                      style: AppText.caption(p).copyWith(
                        color: accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (fromTrack.musicalKey != null &&
                        toTrack.musicalKey != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '${fromTrack.musicalKey}→${toTrack.musicalKey}',
                        style: AppText.caption(p).copyWith(
                          color: harmonic ? p.gold : p.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Icon(Icons.tune_rounded, size: 14, color: p.textSecondary),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String autoPlaylistTitle(AutoPlaylistKind kind) => switch (kind) {
      AutoPlaylistKind.mostPlayed => AppStrings.autoMostPlayed,
      AutoPlaylistKind.mostPlayedMonth => AppStrings.autoMostPlayedMonth,
      AutoPlaylistKind.recentlyPlayed => 'Tocados recentemente',
      AutoPlaylistKind.recentlyAdded => AppStrings.autoRecentlyAdded,
      AutoPlaylistKind.neverPlayed => AppStrings.autoNeverPlayed,
      AutoPlaylistKind.favorites => AppStrings.autoFavorites,
    };

IconData autoPlaylistIcon(AutoPlaylistKind kind) => switch (kind) {
      AutoPlaylistKind.mostPlayed => Icons.star_border_rounded,
      AutoPlaylistKind.mostPlayedMonth => Icons.calendar_month_outlined,
      AutoPlaylistKind.recentlyPlayed => Icons.history_rounded,
      AutoPlaylistKind.recentlyAdded => Icons.arrow_downward_rounded,
      AutoPlaylistKind.neverPlayed => Icons.music_note_outlined,
      AutoPlaylistKind.favorites => Icons.favorite_border_rounded,
    };
