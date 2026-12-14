import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/player_color_palette.dart';
import '../../core/utils/format.dart';
import '../../core/utils/lrc_parser.dart';
import '../../core/widgets/favorite_icon_button.dart';
import '../../core/widgets/primary_play_button.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/db/app_database.dart' hide Track;
import '../../data/platform/system_channel.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/lyrics.dart';
import '../../domain/models/playback_context.dart';
import '../../domain/models/track.dart';
import '../biography/biography_page.dart';
import '../library/album_page.dart';
import '../library/playlist_dialogs.dart';
import '../library/playlist_page.dart';
import '../library/providers/library_providers.dart';
import '../library/track_properties_page.dart';
import '../menu/menu_sheet.dart';
import '../queue/queue_sheet.dart';
import '../settings/advanced_settings_page.dart';
import '../settings/providers/settings_providers.dart';
import '../shell/providers/shell_providers.dart';
import 'providers/player_providers.dart';

/// Tag compartilhada entre o MiniPlayer e o player em tela cheia para Hero da capa.
const String kFullPlayerArtworkHeroTag = 'prumo_full_player_artwork';

/// Abre o player em tela cheia por cima da navegação atual (sem duplicar).
Future<void> openFullPlayer(BuildContext context, WidgetRef ref) async {
  if (ref.read(fullPlayerOpenProvider)) return;
  final current = ref.read(currentTrackProvider).asData?.value;
  if (current == null) return;

  final reduced = Theme.of(context).extension<PrumoMotion>()?.reduced ?? false;
  ref.read(fullPlayerOpenProvider.notifier).setOpen(true);
  try {
    await Navigator.of(context, rootNavigator: true).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: Colors.black54,
        transitionDuration:
            reduced ? Duration.zero : const Duration(milliseconds: 280),
        reverseTransitionDuration:
            reduced ? Duration.zero : const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => const FullPlayerPage(),
        transitionsBuilder: (_, animation, _, child) {
          if (reduced) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      ),
    );
  } finally {
    ref.read(fullPlayerOpenProvider.notifier).setOpen(false);
  }
}

/// Player em tela cheia estilo Spotify com a identidade visual do Prumo:
/// degradê da cor dominante da capa (sem blur pesado), arrastar para baixo
/// para fechar, deslizar capa para trocar de faixa, linha de letra e cartões
/// roláveis (Prévia da letra, Sobre o artista, Conheça `<artista>`).
class FullPlayerPage extends ConsumerStatefulWidget {
  const FullPlayerPage({super.key});

  @override
  ConsumerState<FullPlayerPage> createState() => _FullPlayerPageState();
}

class _FullPlayerPageState extends ConsumerState<FullPlayerPage> {
  final ScrollController _scrollController = ScrollController();

  // Estado do gesto "arrastar para baixo" (só ativo quando rolagem está no topo).
  double _dragDownOffset = 0;
  bool _trackingDismiss = false;
  Offset? _pointerDownPos;
  int? _activePointer;

  // Barra compacta fixa no topo ao rolar além dos controles principais.
  bool _showCompactBar = false;

  // Cache local sob demanda (ZERO chamadas de rede ao abrir).
  int? _loadedLyricsTrackId;
  List<LrcLine> _syncedLines = const [];
  String? _plainLyrics;

  String? _loadedArtistKey;
  ArtistBio? _cachedBio;

  // Cor dominante calculada sob demanda (faixas online, locais antigas ou legado azul).
  String? _colorExtractionPath;
  int? _extractedCoverColor;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final shouldShow = _scrollController.hasClients &&
        _scrollController.offset > 380;
    if (shouldShow != _showCompactBar) {
      setState(() => _showCompactBar = shouldShow);
    }
  }

  void _ensureLocalCaches(Track track) {
    if (_loadedLyricsTrackId != track.id) {
      _loadedLyricsTrackId = track.id;
      _syncedLines = const [];
      _plainLyrics = null;
      if (track.id > 0) {
        unawaited(_loadCachedLyrics(track.id));
      }
    }
    final artistKey = track.artist.trim().toLowerCase();
    if (_loadedArtistKey != artistKey) {
      _loadedArtistKey = artistKey;
      _cachedBio = null;
      if (artistKey.isNotEmpty) {
        unawaited(_loadCachedBio(artistKey));
      }
    }
    final coverPath = track.coverPath;
    final needsExtract = coverPath != null &&
        coverPath.isNotEmpty &&
        (track.dominantColor == null || track.dominantColor == 0xFF4285F4);
    if (needsExtract && _colorExtractionPath != coverPath) {
      _colorExtractionPath = coverPath;
      final hit = CoverColorCache.getCached(coverPath);
      if (hit != null) {
        _extractedCoverColor = hit;
      } else {
        _extractedCoverColor = null;
        unawaited(_extractCoverColorOnDemand(track, coverPath));
      }
    } else if (!needsExtract && _colorExtractionPath != null) {
      _colorExtractionPath = null;
      _extractedCoverColor = null;
    }
  }

  Future<void> _extractCoverColorOnDemand(Track track, String coverPath) async {
    final color = await CoverColorCache.resolveFromFile(coverPath);
    if (!mounted || _colorExtractionPath != coverPath) return;
    if (color != null) {
      setState(() => _extractedCoverColor = color);
      if (track.id > 0) {
        try {
          final db = ref.read(appDatabaseProvider);
          await (db.update(db.tracks)..where((t) => t.id.equals(track.id)))
              .write(TracksCompanion(dominantColor: Value(color)));
        } catch (_) {}
      }
    }
  }

  Future<void> _loadCachedLyrics(int trackId) async {
    try {
      final db = ref.read(appDatabaseProvider);
      final row = await (db.select(db.lyrics)
            ..where((l) => l.trackId.equals(trackId)))
          .getSingleOrNull();
      if (!mounted || _loadedLyricsTrackId != trackId) return;
      final synced = row?.syncedLrc != null && row!.syncedLrc!.trim().isNotEmpty
          ? LrcParser.parse(row.syncedLrc!)
          : const <LrcLine>[];
      setState(() {
        _syncedLines = synced;
        _plainLyrics = row?.plainText;
      });
    } catch (_) {}
  }

  Future<void> _loadCachedBio(String artistKey) async {
    try {
      final db = ref.read(appDatabaseProvider);
      final row = await (db.select(db.artistBios)
            ..where((b) => b.artistKey.equals(artistKey)))
          .getSingleOrNull();
      if (!mounted || _loadedArtistKey != artistKey) return;
      setState(() => _cachedBio = row);
    } catch (_) {}
  }

  // --- Gesto arrastar para baixo sem conflitar com rolagem, capa nem slider ---

  void _onPointerDown(PointerDownEvent e) {
    if (_activePointer != null) return;
    _activePointer = e.pointer;
    _pointerDownPos = e.position;
    _trackingDismiss = false;
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (e.pointer != _activePointer || _pointerDownPos == null) return;
    final atTop = !_scrollController.hasClients || _scrollController.offset <= 0;
    final delta = e.position - _pointerDownPos!;

    if (!_trackingDismiss) {
      if (!atTop) return;
      // Só engata fechar ao arrastar para baixo se o movimento for claramente vertical
      // (ignora movimentos horizontais ou diagonais rasas).
      if (delta.dy > 14 && delta.dy > delta.dx.abs() * 1.4) {
        setState(() {
          _trackingDismiss = true;
          _dragDownOffset = (delta.dy - 14).clamp(0.0, 420.0);
        });
      }
      return;
    }

    setState(() {
      _dragDownOffset = (_dragDownOffset + e.delta.dy).clamp(0.0, 460.0);
    });
  }

  void _onPointerUpOrCancel(PointerEvent e) {
    if (e.pointer != _activePointer) return;
    final shouldClose = _trackingDismiss && _dragDownOffset > 110;
    _activePointer = null;
    _pointerDownPos = null;
    _trackingDismiss = false;

    if (shouldClose) {
      Navigator.of(context).maybePop();
    } else if (_dragDownOffset != 0) {
      setState(() => _dragDownOffset = 0);
    }
  }

  // --- Ações do menu ⋮ ---

  void _openMoreMenu(BuildContext context, Track track) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: p.sheetFill,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(color: p.glassBorder),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: p.glassBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _MenuRow(
                  icon: Icons.speed_rounded,
                  label:
                      'Velocidade (${ref.read(playerServiceProvider).playbackSpeed.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '')}x)',
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _showSpeedSheet(context);
                  },
                ),
                _MenuRow(
                  icon: Icons.playlist_add_rounded,
                  label: AppStrings.addToPlaylist,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    showAddToPlaylistSheet(context, track);
                  },
                ),
                _MenuRow(
                  icon: track.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: track.isFavorite
                      ? AppStrings.unfavorite
                      : AppStrings.favorite,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    ref.read(playerServiceProvider).toggleFavorite(track);
                  },
                ),
                _MenuRow(
                  icon: Icons.person_outline_rounded,
                  label: AppStrings.fullPlayerMenuArtist,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    _openArtistBiography(track);
                  },
                ),
                if (track.album.trim().isNotEmpty && !track.isOnline)
                  _MenuRow(
                    icon: Icons.album_outlined,
                    label: AppStrings.fullPlayerMenuAlbum,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      _openAlbum(track);
                    },
                  ),
                if (track.id > 0)
                  _MenuRow(
                    icon: Icons.info_outline_rounded,
                    label: AppStrings.properties,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TrackPropertiesPage(track: track),
                        ),
                      );
                    },
                  ),
                _MenuRow(
                  icon: Icons.bedtime_outlined,
                  label: AppStrings.sleepTimer,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    showSleepTimerSheet(context);
                  },
                ),
                _MenuRow(
                  icon: Icons.equalizer_rounded,
                  label: AppStrings.fullPlayerMenuEqualizer,
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdvancedSettingsPage(),
                      ),
                    );
                  },
                ),
                if (track.isOnline)
                  _MenuRow(
                    icon: Icons.download_rounded,
                    label: AppStrings.exploreDownloadToDevice,
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      unawaited(_downloadOnlineTrack(track));
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _downloadOnlineTrack(Track track) async {
    await ref.read(downloadServiceProvider).enqueueTrack(track);
    if (mounted) {
      showPrumoSnack(context, AppStrings.fullPlayerAddedToDownloads);
    }
  }

  void _openArtistBiography(Track track) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BiographyPage(
          artistName: track.artist,
          albumName: track.album,
          albumCoverPath: track.coverPath,
          albumDominantColor: track.dominantColor,
        ),
      ),
    );
  }

  void _openAlbum(Track track) {
    final summary = AlbumSummary(
      artistGroup: track.albumArtist?.trim().isNotEmpty == true
          ? track.albumArtist!
          : track.artist,
      album: track.album,
      trackCount: 0,
      year: track.year,
      coverPath: track.coverPath,
      dominantColor: track.dominantColor,
      codec: track.codec,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AlbumPage(album: summary)),
    );
  }

  void _openLyricsTab() {
    ref.read(currentTabProvider.notifier).select(AppTab.lyrics);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _openArtistSongsInLibrary(Track track) async {
    final repo = ref.read(trackRepositoryProvider);
    final all = await repo.getAll();
    final artistTracks = all
        .where(
          (t) =>
              t.artist.trim().toLowerCase() ==
              track.artist.trim().toLowerCase(),
        )
        .toList();
    if (!mounted) return;
    if (artistTracks.isNotEmpty) {
      await ref.read(playerServiceProvider).playQueue(
            artistTracks,
            startIndex: 0,
            context: PlaybackContext.artist(track.artist),
          );
      if (mounted) {
        showPrumoSnack(context, '${AppStrings.fullPlayerSongsByPrefix}${track.artist}');
      }
      return;
    }
    ref.read(currentTabProvider.notifier).select(AppTab.library);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _showSpeedSheet(BuildContext context) async {
    final p = context.palette;
    final player = ref.read(playerServiceProvider);
    final current = player.playbackSpeed;
    const speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.sheetFill,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.card)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Velocidade de reprodução', style: AppText.title(p)),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final s in speeds)
                    ChoiceChip(
                      label: Text('${s}x'),
                      selected: (current - s).abs() < 0.02,
                      selectedColor: p.gold,
                      labelStyle: TextStyle(
                        color: (current - s).abs() < 0.02
                            ? AppColors.onGold
                            : p.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) async {
                        await player.setPlaybackSpeed(s);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openPlaybackContext(
    PlaybackContext playbackCtx,
    Track track,
  ) async {
    final nav = Navigator.of(context, rootNavigator: true);
    switch (playbackCtx.type) {
      case PlaybackContextType.playlist:
        final name = playbackCtx.subtitle?.trim();
        if (name == null || name.isEmpty) return;
        AutoPlaylistKind? autoKind;
        for (final k in AutoPlaylistKind.values) {
          if (autoPlaylistTitle(k).toLowerCase() == name.toLowerCase()) {
            autoKind = k;
            break;
          }
        }
        if (autoKind != null) {
          nav.pop();
          await nav.push<void>(
            MaterialPageRoute<void>(
              builder: (_) => PlaylistPage.auto(autoKind: autoKind!),
            ),
          );
          return;
        }
        final userPl = await ref
            .read(playlistRepositoryProvider)
            .findUserPlaylistByName(name);
        if (userPl == null || !mounted) return;
        nav.pop();
        await nav.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => PlaylistPage.user(userPlaylist: userPl),
          ),
        );
      case PlaybackContextType.album:
        final artistGroup = (track.albumArtist?.trim().isNotEmpty ?? false)
            ? track.albumArtist!.trim()
            : track.artist;
        final summary = AlbumSummary(
          artistGroup: artistGroup,
          album: track.album,
          trackCount: 1,
          year: track.year,
          coverPath: track.coverPath,
          dominantColor: track.dominantColor,
          codec: track.codec,
        );
        nav.pop();
        await nav.push<void>(
          MaterialPageRoute<void>(builder: (_) => AlbumPage(album: summary)),
        );
      case PlaybackContextType.favorites:
        nav.pop();
        await nav.push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                const PlaylistPage.auto(autoKind: AutoPlaylistKind.favorites),
          ),
        );
      case PlaybackContextType.artist:
        nav.pop();
        await nav.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => BiographyPage(
              artistName: playbackCtx.subtitle ?? track.artist,
            ),
          ),
        );
      case PlaybackContextType.library:
      case PlaybackContextType.search:
      case PlaybackContextType.explore:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(queueProvider).asData?.value;
    final track = queue?.currentTrack;
    if (track == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }

    _ensureLocalCaches(track);

    final reduced = Theme.of(context).extension<PrumoMotion>()?.reduced ?? false;
    final visual = ref.watch(visualSettingsProvider);
    final effectiveDominant =
        (_colorExtractionPath == track.coverPath && _extractedCoverColor != null)
            ? _extractedCoverColor
            : (CoverColorCache.getCached(track.coverPath) ?? track.dominantColor);
    final dyn = PlayerColorPalette.resolve(
      dominantColor: effectiveDominant,
      visual: visual,
      themePalette: context.palette,
    );
    final playbackCtx = queue?.context ?? const PlaybackContext.library();
    final hasCachedLyrics =
        _syncedLines.isNotEmpty || (_plainLyrics?.trim().isNotEmpty ?? false);

    return Listener(
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUpOrCancel,
      onPointerCancel: _onPointerUpOrCancel,
      child: Transform.translate(
        offset: Offset(0, _dragDownOffset),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedContainer(
            duration: reduced ? Duration.zero : const Duration(milliseconds: 320),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [dyn.bgTop, dyn.bgBottom],
                stops: const [0.0, 0.78],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  CustomScrollView(
                    controller: _scrollController,
                    physics: _trackingDismiss
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: AppSpacing.xs),
                              _TopHeader(
                                playbackContext: playbackCtx,
                                onCollapse: () => Navigator.of(context).maybePop(),
                                onContextTap: () =>
                                    _openPlaybackContext(playbackCtx, track),
                                onMore: () => _openMoreMenu(context, track),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _SwipeableArtwork(
                                track: track,
                                reduced: reduced,
                                onNext: () =>
                                    ref.read(playerServiceProvider).skipToNext(),
                                onPrevious: () => ref
                                    .read(playerServiceProvider)
                                    .skipToPrevious(),
                              ),
                              if (_syncedLines.isNotEmpty) ...[
                                const SizedBox(height: AppSpacing.md),
                                _ActiveLyricSingleLine(lines: _syncedLines),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              _TitleAndFavoriteRow(
                                track: track,
                                accentColor: dyn.accent,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _FullProgressBar(
                                fallbackDurationMs: track.durationMs,
                                fillColor: dyn.progressFill,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _FullTransportControls(
                                track: track,
                                accentColor: dyn.accent,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              _BottomUtilityRow(
                                track: track,
                                accentColor: dyn.accent,
                                onSleepTimer: () => showSleepTimerSheet(context),
                                onShare: () => SystemChannel.shareText(
                                  FullPlayerRules.buildShareText(track),
                                ),
                                onQueue: () => showQueueSheet(context),
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              if (hasCachedLyrics) ...[
                                _LyricsPreviewCard(
                                  syncedLines: _syncedLines,
                                  plainText: _plainLyrics,
                                  cardTint: dyn.cardTint,
                                  onShowLyrics: _openLyricsTab,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                              ],
                              _AboutArtistCard(
                                artistName: track.artist,
                                cachedBio: _cachedBio,
                                cardBg: dyn.cardTint,
                                accentColor: dyn.accent,
                                onOpenBio: () => _openArtistBiography(track),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _DiscoverArtistSection(
                                track: track,
                                cachedBio: _cachedBio,
                                cardBg: dyn.cardTint,
                                accentColor: dyn.accent,
                                onOpenArtistSongs: () =>
                                    _openArtistSongsInLibrary(track),
                                onOpenSimilar: () => _openArtistBiography(track),
                              ),
                              const SizedBox(height: AppSpacing.xxl),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Barra compacta fixa no topo ao rolar (30/31)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      ignoring: !_showCompactBar,
                      child: AnimatedOpacity(
                        duration: reduced
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        opacity: _showCompactBar ? 1.0 : 0.0,
                        child: _CompactStickyBar(
                          track: track,
                          backgroundColor: dyn.bgTop,
                          accentColor: dyn.accent,
                          progressFill: dyn.progressFill,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.playbackContext,
    required this.onCollapse,
    required this.onContextTap,
    required this.onMore,
  });

  final PlaybackContext playbackContext;
  final VoidCallback onCollapse;
  final VoidCallback onContextTap;
  final VoidCallback onMore;

  bool get _isNavigable =>
      playbackContext.type == PlaybackContextType.playlist ||
      playbackContext.type == PlaybackContextType.album ||
      playbackContext.type == PlaybackContextType.artist ||
      playbackContext.type == PlaybackContextType.favorites;

  @override
  Widget build(BuildContext context) {
    final subtitle = playbackContext.subtitle;
    return Row(
      children: [
        IconButton(
          tooltip: AppStrings.fullPlayerCollapseTooltip,
          onPressed: onCollapse,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        Expanded(
          child: InkWell(
            onTap: _isNavigable ? onContextTap : null,
            borderRadius: BorderRadius.circular(AppRadii.small),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    playbackContext.headerLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: AppStrings.fullPlayerMoreTooltip,
          onPressed: onMore,
          icon: const Icon(
            Icons.more_vert_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ],
    );
  }
}

class _SwipeableArtwork extends StatefulWidget {
  const _SwipeableArtwork({
    required this.track,
    required this.reduced,
    required this.onNext,
    required this.onPrevious,
  });

  final Track track;
  final bool reduced;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  @override
  State<_SwipeableArtwork> createState() => _SwipeableArtworkState();
}

class _SwipeableArtworkState extends State<_SwipeableArtwork> {
  double _dragX = 0;

  @override
  Widget build(BuildContext context) {
    final artwork = AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, c) => TrackArtwork(
          coverPath: widget.track.coverPath,
          size: c.maxWidth,
          radius: AppRadii.item,
        ),
      ),
    );

    final heroChild = widget.reduced
        ? artwork
        : Hero(tag: kFullPlayerArtworkHeroTag, child: artwork);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragUpdate: (d) {
        setState(() {
          _dragX = (_dragX + d.delta.dx).clamp(-120.0, 120.0);
        });
      },
      onHorizontalDragEnd: (d) {
        final velocity = d.primaryVelocity ?? 0;
        if (_dragX < -52 || velocity < -350) {
          widget.onNext();
        } else if (_dragX > 52 || velocity > 350) {
          widget.onPrevious();
        }
        setState(() => _dragX = 0);
      },
      onHorizontalDragCancel: () => setState(() => _dragX = 0),
      child: AnimatedContainer(
        duration: widget.reduced || _dragX != 0
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(_dragX * 0.45, 0, 0),
        child: AnimatedSwitcher(
          duration:
              widget.reduced ? Duration.zero : const Duration(milliseconds: 220),
          child: KeyedSubtree(
            key: ValueKey('${widget.track.id}_${widget.track.coverPath}'),
            child: heroChild,
          ),
        ),
      ),
    );
  }
}

class _ActiveLyricSingleLine extends ConsumerWidget {
  const _ActiveLyricSingleLine({required this.lines});

  final List<LrcLine> lines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = ref.watch(positionProvider).asData?.value ?? Duration.zero;
    final idx = LrcParser.activeLineIndex(lines, pos);
    if (idx < 0 || idx >= lines.length) return const SizedBox.shrink();
    final text = lines[idx].text.trim();
    if (text.isEmpty) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          height: 1.25,
        ),
      ),
    );
  }
}

class _TitleAndFavoriteRow extends ConsumerWidget {
  const _TitleAndFavoriteRow({
    required this.track,
    required this.accentColor,
  });

  final Track track;
  final Color accentColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                track.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                track.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        FavoriteIconButton(
          isFavorite: track.isFavorite,
          size: 26,
          activeColor: accentColor,
          inactiveColor: Colors.white70,
          onPressed: () =>
              ref.read(playerServiceProvider).toggleFavorite(track),
        ),
      ],
    );
  }
}

class _FullProgressBar extends ConsumerStatefulWidget {
  const _FullProgressBar({
    required this.fallbackDurationMs,
    required this.fillColor,
  });

  final int fallbackDurationMs;
  final Color fillColor;

  @override
  ConsumerState<_FullProgressBar> createState() => _FullProgressBarState();
}

class _FullProgressBarState extends ConsumerState<_FullProgressBar> {
  double? _draggingMs;

  @override
  Widget build(BuildContext context) {
    final pos = ref.watch(positionProvider).asData?.value ?? Duration.zero;
    final dur = ref.watch(durationProvider).asData?.value;
    final totalMs = (dur != null && dur.inMilliseconds > 0)
        ? dur.inMilliseconds
        : widget.fallbackDurationMs;
    final maxMs = totalMs > 0 ? totalMs.toDouble() : 1.0;
    final currentMs = (_draggingMs ?? pos.inMilliseconds.toDouble()).clamp(
      0.0,
      maxMs,
    );
    final elapsed = Duration(milliseconds: currentMs.round());
    final remainingMs = (totalMs - currentMs.round()).clamp(0, totalMs);
    final remaining = Duration(milliseconds: remainingMs);

    return RepaintBoundary(
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: widget.fillColor,
              inactiveTrackColor: Colors.white24,
              thumbColor: widget.fillColor,
              overlayColor: widget.fillColor.withValues(alpha: 0.25),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: currentMs,
              min: 0,
              max: maxMs,
              onChanged: (v) => setState(() => _draggingMs = v),
              onChangeEnd: (v) {
                setState(() => _draggingMs = null);
                ref
                    .read(playerServiceProvider)
                    .seek(Duration(milliseconds: v.round()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDuration(elapsed),
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  totalMs > 0 ? '-${formatDuration(remaining)}' : '0:00',
                  style: const TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FullTransportControls extends ConsumerWidget {
  const _FullTransportControls({
    required this.track,
    required this.accentColor,
  });

  final Track track;
  final Color accentColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final isPlaying = ref.watch(isPlayingProvider).asData?.value ?? false;
    final resolving = ref.watch(resolvingOnlineProvider).asData?.value ?? false;
    final buffering = ref.watch(isBufferingProvider).asData?.value ?? false;
    final queue = ref.watch(queueProvider).asData?.value;
    final shuffle = queue?.shuffle ?? false;
    final repeat = queue?.repeatMode ?? PrumoRepeatMode.off;
    final service = ref.read(playerServiceProvider);

    final showSpinner = FullPlayerRules.shouldShowPlaySpinner(
      isOnlineTrack: track.isOnline,
      isResolvingOnline: resolving,
      isBuffering: buffering,
      isPlaying: isPlaying,
    );

    final repeatIcon = repeat == PrumoRepeatMode.one
        ? Icons.repeat_one_rounded
        : Icons.repeat_rounded;
    final repeatActive = repeat != PrumoRepeatMode.off;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ControlWithDot(
          active: shuffle,
          dotColor: accentColor,
          child: IconButton(
            tooltip: AppStrings.shuffleTooltip,
            onPressed: service.toggleShuffle,
            icon: Icon(
              Icons.shuffle_rounded,
              size: 24,
              color: shuffle ? accentColor : Colors.white70,
            ),
          ),
        ),
        IconButton(
          tooltip: AppStrings.previousTooltip,
          onPressed: service.skipToPrevious,
          icon: const Icon(
            Icons.skip_previous_rounded,
            size: 38,
            color: Colors.white,
          ),
        ),
        if (showSpinner)
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.gold,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: p.onGold,
              ),
            ),
          )
        else
          PrimaryPlayButton(
            isPlaying: isPlaying,
            onPressed: service.togglePlayPause,
            size: 68,
          ),
        IconButton(
          tooltip: AppStrings.nextTooltip,
          onPressed: service.skipToNext,
          icon: const Icon(
            Icons.skip_next_rounded,
            size: 38,
            color: Colors.white,
          ),
        ),
        _ControlWithDot(
          active: repeatActive,
          dotColor: accentColor,
          child: IconButton(
            tooltip: AppStrings.repeatTooltip,
            onPressed: service.cycleRepeatMode,
            icon: Icon(
              repeatIcon,
              size: 24,
              color: repeatActive ? accentColor : Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}

class _ControlWithDot extends StatelessWidget {
  const _ControlWithDot({
    required this.active,
    required this.dotColor,
    required this.child,
  });

  final bool active;
  final Color dotColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        SizedBox(
          height: 5,
          child: active
              ? Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                )
              : null,
        ),
      ],
    );
  }
}

class _BottomUtilityRow extends ConsumerWidget {
  const _BottomUtilityRow({
    required this.track,
    required this.accentColor,
    required this.onSleepTimer,
    required this.onShare,
    required this.onQueue,
  });

  final Track track;
  final Color accentColor;
  final VoidCallback onSleepTimer;
  final VoidCallback onShare;
  final VoidCallback onQueue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleep = ref.watch(sleepTimerProvider).asData?.value;
    final sleepActive = sleep?.isActive ?? false;

    String? badge;
    if (sleep?.endOfTrack == true) {
      badge = AppStrings.sleepTimerEndOfTrack;
    } else if (sleep?.remainingSeconds != null) {
      badge = formatDuration(Duration(seconds: sleep!.remainingSeconds!));
    }

    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: onSleepTimer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  sleepActive
                      ? Icons.bedtime_rounded
                      : Icons.bedtime_outlined,
                  size: 21,
                  color: sleepActive ? accentColor : Colors.white70,
                ),
                if (sleepActive && badge != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    badge,
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: AppStrings.fullPlayerShareTooltip,
          onPressed: onShare,
          icon: const Icon(
            Icons.share_outlined,
            size: 21,
            color: Colors.white70,
          ),
        ),
        IconButton(
          tooltip: AppStrings.fullPlayerQueueTooltip,
          onPressed: onQueue,
          icon: const Icon(
            Icons.queue_music_rounded,
            size: 23,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

class _CompactStickyBar extends ConsumerWidget {
  const _CompactStickyBar({
    required this.track,
    required this.backgroundColor,
    required this.accentColor,
    required this.progressFill,
  });

  final Track track;
  final Color backgroundColor;
  final Color accentColor;
  final Color progressFill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(isPlayingProvider).asData?.value ?? false;
    final service = ref.read(playerServiceProvider);

    return Container(
      color: backgroundColor.withValues(alpha: 0.96),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${track.title} • ${track.artist}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                FavoriteIconButton(
                  isFavorite: track.isFavorite,
                  size: 22,
                  activeColor: accentColor,
                  inactiveColor: Colors.white70,
                  onPressed: () => service.toggleFavorite(track),
                ),
                IconButton(
                  tooltip: isPlaying
                      ? AppStrings.pauseTooltip
                      : AppStrings.playTooltip,
                  onPressed: service.togglePlayPause,
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
          _ThinProgressLine(
            fallbackDurationMs: track.durationMs,
            fillColor: progressFill,
          ),
        ],
      ),
    );
  }
}

class _ThinProgressLine extends ConsumerWidget {
  const _ThinProgressLine({
    required this.fallbackDurationMs,
    required this.fillColor,
  });

  final int fallbackDurationMs;
  final Color fillColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = ref.watch(positionProvider).asData?.value ?? Duration.zero;
    final dur = ref.watch(durationProvider).asData?.value;
    final totalMs = (dur != null && dur.inMilliseconds > 0)
        ? dur.inMilliseconds
        : fallbackDurationMs;
    final fraction = totalMs > 0
        ? (pos.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;

    return RepaintBoundary(
      child: LinearProgressIndicator(
        value: fraction,
        minHeight: 2.5,
        backgroundColor: Colors.white12,
        valueColor: AlwaysStoppedAnimation<Color>(fillColor),
      ),
    );
  }
}

class _LyricsPreviewCard extends ConsumerWidget {
  const _LyricsPreviewCard({
    required this.syncedLines,
    required this.plainText,
    required this.cardTint,
    required this.onShowLyrics,
  });

  final List<LrcLine> syncedLines;
  final String? plainText;
  final Color cardTint;
  final VoidCallback onShowLyrics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pos = syncedLines.isNotEmpty
        ? (ref.watch(positionProvider).asData?.value ?? Duration.zero)
        : Duration.zero;
    final activeIdx = syncedLines.isNotEmpty
        ? LrcParser.activeLineIndex(syncedLines, pos)
        : -1;
    final preview = FullPlayerRules.buildLyricPreview(
      syncedLines: syncedLines,
      plainText: plainText,
      activeSyncedIndex: activeIdx,
      maxLines: 4,
    );
    if (preview.lines.isEmpty) return const SizedBox.shrink();

    return RepaintBoundary(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: Color.lerp(cardTint, Colors.white, 0.08),
          borderRadius: BorderRadius.circular(AppRadii.item),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              AppStrings.fullPlayerLyricsPreviewTitle,
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < preview.lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  preview.lines[i],
                  style: TextStyle(
                    fontFamily: AppFonts.family,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: i == preview.activeLocalIndex
                        ? Colors.white
                        : Colors.white70,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.xs),
            FilledButton(
              onPressed: onShowLyrics,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: 10,
                ),
              ),
              child: const Text(
                AppStrings.fullPlayerShowLyrics,
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutArtistCard extends StatelessWidget {
  const _AboutArtistCard({
    required this.artistName,
    required this.cachedBio,
    required this.cardBg,
    required this.accentColor,
    required this.onOpenBio,
  });

  final String artistName;
  final ArtistBio? cachedBio;
  final Color cardBg;
  final Color accentColor;
  final VoidCallback onOpenBio;

  @override
  Widget build(BuildContext context) {
    final imageUrl = cachedBio?.imageUrl?.trim();
    final bioRaw = (cachedBio?.translatedPt?.trim().isNotEmpty == true)
        ? cachedBio!.translatedPt!.trim()
        : cachedBio?.bioText?.trim();
    final listeners = cachedBio?.listeners;

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.item),
      onTap: onOpenBio,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppRadii.item),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl != null && imageUrl.isNotEmpty)
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      cacheWidth: 720,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.45),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    child: Text(
                      AppStrings.fullPlayerAboutArtist,
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrl == null || imageUrl.isEmpty) ...[
                    const Text(
                      AppStrings.fullPlayerAboutArtist,
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  Text(
                    artistName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  if (listeners != null && listeners > 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${formatCompactPtBr(listeners)}${AppStrings.fullPlayerLastfmListenersSuffix}',
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  if (bioRaw != null && bioRaw.isNotEmpty) ...[
                    Text(
                      bioRaw,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13.5,
                        height: 1.4,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      AppStrings.fullPlayerSeeMore,
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                  ] else
                    Text(
                      AppStrings.fullPlayerViewBio,
                      style: TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoverArtistSection extends StatelessWidget {
  const _DiscoverArtistSection({
    required this.track,
    required this.cachedBio,
    required this.cardBg,
    required this.accentColor,
    required this.onOpenArtistSongs,
    required this.onOpenSimilar,
  });

  final Track track;
  final ArtistBio? cachedBio;
  final Color cardBg;
  final Color accentColor;
  final VoidCallback onOpenArtistSongs;
  final VoidCallback onOpenSimilar;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppRadii.item),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${AppStrings.fullPlayerDiscoverPrefix}${track.artist}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _DiscoverTile(
                  icon: Icons.library_music_rounded,
                  accent: p.gold,
                  label: '${AppStrings.fullPlayerSongsByPrefix}${track.artist}',
                  onTap: onOpenArtistSongs,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DiscoverTile(
                  icon: Icons.people_outline_rounded,
                  accent: accentColor,
                  label:
                      '${AppStrings.fullPlayerSimilarToPrefix}${track.artist}',
                  onTap: onOpenSimilar,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiscoverTile extends StatelessWidget {
  const _DiscoverTile({
    required this.icon,
    required this.accent,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.small),
      onTap: onTap,
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppRadii.small),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: accent, size: 24),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListTile(
      leading: Icon(icon, color: p.textPrimary),
      title: Text(label, style: AppText.itemTitle(p)),
      onTap: onTap,
    );
  }
}
