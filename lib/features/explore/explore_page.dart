import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/glass_sheet.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../data/online/online_media_service.dart';
import '../../data/online/online_source.dart';
import '../../domain/models/playback_context.dart';
import '../library/playlist_dialogs.dart';
import '../library/providers/library_providers.dart';
import '../now_playing/providers/player_providers.dart';
import '../settings/providers/settings_providers.dart';
import '../shell/providers/shell_providers.dart';

/// Aba Explorar (`19-explorar.png` e `20-explorar-menu.png`, adaptada ao celular).
///
/// - Sem busca: seções "PORQUE VOCÊ OUVE `<ARTISTA>`" (cache 12h, carregadas
///   sob demanda somente quando a aba é aberta, nunca refeitas a cada retorno).
/// - Com busca: resultados paginados do YouTube Music e SoundCloud, sem
///   disparar busca a cada letra digitada (debounce + confirmação no teclado).
class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  Timer? _debounce;
  String _activeQuery = '';

  // Estado das recomendações (carregadas uma vez por fonte e cacheadas 12h no SQLite).
  OnlineSearchFilter? _loadedRecsFilter;
  bool _recsLoading = false;
  bool _recsHasHistory = true;
  String? _recsError;
  List<ExploreSection> _sections = const [];

  // Estado da busca paginada.
  bool _searchLoading = false;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 0;
  List<OnlineTrack> _results = const [];
  List<String> _searchErrors = const [];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_activeQuery.isEmpty || _loadingMore || _searchLoading || !_hasMore) {
      return;
    }
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 220) {
      unawaited(_loadNextPage());
    }
  }

  Future<void> _ensureRecommendationsLoaded({
    OnlineSearchFilter? filterOverride,
    bool forceRefresh = false,
  }) async {
    final OnlineSearchFilter targetFilter =
        filterOverride ?? ref.read(exploreFilterProvider);
    if (_recsLoading && _loadedRecsFilter == targetFilter) return;
    if (_loadedRecsFilter == targetFilter && !forceRefresh) return;
    _loadedRecsFilter = targetFilter;
    setState(() {
      _recsLoading = true;
      _recsError = null;
    });
    try {
      final res = await ref.read(onlineMediaServiceProvider).loadRecommendations(
            filter: targetFilter,
            forceRefresh: forceRefresh,
          );
      if (!mounted || _loadedRecsFilter != targetFilter) return;
      setState(() {
        _sections = res.sections;
        _recsError = res.error;
        _recsHasHistory = res.hasHistory;
      });
    } catch (_) {
      if (!mounted || _loadedRecsFilter != targetFilter) return;
      setState(() => _recsError = AppStrings.exploreSoundCloudUnavailable);
    } finally {
      if (mounted && _loadedRecsFilter == targetFilter) {
        setState(() => _recsLoading = false);
      }
    }
  }

  void _onSearchChanged(String raw) {
    _debounce?.cancel();
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _activeQuery = '';
        _results = const [];
        _searchErrors = const [];
        _hasMore = false;
        _page = 0;
      });
      return;
    }
    // Pausa longa (700 ms) para não disparar busca a cada letra digitada.
    _debounce = Timer(const Duration(milliseconds: 700), () {
      if (mounted) unawaited(_runSearch(trimmed));
    });
  }

  Future<void> _runSearch(String query) async {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _activeQuery = trimmed;
      _searchLoading = true;
      _loadingMore = false;
      _page = 0;
      _results = const [];
      _searchErrors = const [];
    });

    final res = await ref.read(onlineMediaServiceProvider).search(
          query: trimmed,
          filter: ref.read(exploreFilterProvider),
          page: 0,
        );
    if (!mounted || _activeQuery != trimmed) return;
    setState(() {
      _results = res.tracks;
      _searchErrors = res.errors;
      _hasMore = res.hasMore;
      _searchLoading = false;
    });
  }

  Future<void> _loadNextPage() async {
    if (_loadingMore || !_hasMore || _activeQuery.isEmpty) return;
    setState(() => _loadingMore = true);
    final nextPage = _page + 1;
    final querySnapshot = _activeQuery;
    final res = await ref.read(onlineMediaServiceProvider).search(
          query: querySnapshot,
          filter: ref.read(exploreFilterProvider),
          page: nextPage,
        );
    if (!mounted || _activeQuery != querySnapshot) return;
    final seen = {for (final t in _results) t.onlineKey};
    final added = [
      for (final t in res.tracks)
        if (seen.add(t.onlineKey)) t,
    ];
    setState(() {
      _page = nextPage;
      _results = [..._results, ...added];
      _hasMore = res.hasMore && added.isNotEmpty;
      _loadingMore = false;
    });
  }

  void _setFilter(OnlineSearchFilter next) {
    final current = ref.read(exploreFilterProvider);
    if (current == next) return;
    ref.read(exploreFilterProvider.notifier).select(next);
    if (_activeQuery.isNotEmpty) {
      unawaited(_runSearch(_activeQuery));
    } else {
      unawaited(_ensureRecommendationsLoaded(filterOverride: next));
    }
  }

  Future<void> _playOnlineList(List<OnlineTrack> list, int index) async {
    final favKeys =
        ref.read(favoriteOnlineKeysProvider).asData?.value ?? const <String>{};
    final queue = [
      for (final item in list)
        item.toTrack(isFavorite: favKeys.contains(item.onlineKey)),
    ];
    await ref.read(playerServiceProvider).playQueue(
          queue,
          startIndex: index,
          context: PlaybackContext.explore(
            _activeQuery.isNotEmpty ? _activeQuery : null,
          ),
        );
  }

  Future<void> _toggleFavoriteOnline(OnlineTrack item) async {
    final favKeys =
        ref.read(favoriteOnlineKeysProvider).asData?.value ?? const <String>{};
    final isFav = favKeys.contains(item.onlineKey);
    final onlineSvc = ref.read(onlineMediaServiceProvider);
    final coverPath = await onlineSvc.cacheThumbnail(
      item.thumbnailUrl,
      '${item.provider.sourceKey}_${item.onlineId}',
    );
    await ref.read(trackRepositoryProvider).upsertOnlineTrack(
          item.toTrack(coverPath: coverPath),
          isFavorite: !isFav,
        );
    if (mounted) {
      showPrumoSnack(
        context,
        !isFav
            ? AppStrings.exploreAddedToFavorites
            : AppStrings.exploreRemovedFromFavorites,
      );
    }
  }

  Future<void> _addToPlaylistOnline(OnlineTrack item) async {
    final onlineSvc = ref.read(onlineMediaServiceProvider);
    final coverPath = await onlineSvc.cacheThumbnail(
      item.thumbnailUrl,
      '${item.provider.sourceKey}_${item.onlineId}',
    );
    final saved = await ref.read(trackRepositoryProvider).upsertOnlineTrack(
          item.toTrack(coverPath: coverPath),
        );
    if (mounted) {
      await showAddToPlaylistSheet(context, saved);
    }
  }

  Future<void> _showTrackMenu(OnlineTrack item, bool isFav) async {
    final rootContext = context;
    await showGlassSheet<void>(
      context,
      builder: (ctx) {
        final p = ctx.palette;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.itemTitle(p),
              ),
              const SizedBox(height: 2),
              Text(
                '${item.artist} · ${item.provider.displayLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption(p),
              ),
              Divider(color: p.glassBorder, height: AppSpacing.lg),
              _SheetAction(
                icon: Icons.queue_play_next_rounded,
                label: AppStrings.playNext,
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(
                    ref
                        .read(playerServiceProvider)
                        .insertNext(item.toTrack(isFavorite: isFav)),
                  );
                  showPrumoSnack(rootContext, AppStrings.playNextToast);
                },
              ),
              _SheetAction(
                icon: Icons.playlist_add_rounded,
                label: AppStrings.addToPlaylist,
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(_addToPlaylistOnline(item));
                },
              ),
              _SheetAction(
                icon: isFav
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconColor: isFav ? AppColors.accentPink : null,
                label: isFav
                    ? AppStrings.unfavorite
                    : AppStrings.favorite,
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(_toggleFavoriteOnline(item));
                },
              ),
              _SheetAction(
                icon: Icons.download_rounded,
                label: AppStrings.exploreDownloadToDevice,
                onTap: () {
                  Navigator.of(ctx).pop();
                  unawaited(
                    ref
                        .read(downloadServiceProvider)
                        .enqueueTrack(item.toTrack(isFavorite: isFav)),
                  );
                  showPrumoSnack(rootContext, AppStrings.downloaderAddedToast);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeTab = ref.watch(currentTabProvider);
    final filter = ref.watch(exploreFilterProvider);
    final ytEnabled = ref.watch(
      playbackSettingsProvider.select((s) => s.youtubeExperimentalEnabled),
    );
    if (!ytEnabled && filter == OnlineSearchFilter.youtube) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(exploreFilterProvider.notifier).select(OnlineSearchFilter.all);
        }
      });
    }
    if (activeTab == AppTab.explore && _loadedRecsFilter != filter) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(_ensureRecommendationsLoaded(filterOverride: filter));
        }
      });
    }

    final favKeys =
        ref.watch(favoriteOnlineKeysProvider).asData?.value ?? const <String>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Barra de busca em pílula de vidro (19-explorar.png).
        Container(
          height: AppSizes.pillButtonHeight,
          decoration: ShapeDecoration(
            color: p.glassFill,
            shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              Icon(
                Icons.search_rounded,
                size: AppSizes.iconSm,
                color: p.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  onSubmitted: _runSearch,
                  style: AppText.body(p),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: AppStrings.exploreSearchHint,
                    hintStyle: AppText.bodySecondary(p),
                  ),
                ),
              ),
              if (_searchCtrl.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchCtrl.clear();
                    _onSearchChanged('');
                  },
                  child: Icon(
                    Icons.close_rounded,
                    size: AppSizes.iconSm,
                    color: p.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs + 2),

        // Chips: Tudo · YouTube · SoundCloud
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _SourceChip(
                label: AppStrings.exploreFilterAll,
                selected: filter == OnlineSearchFilter.all,
                onTap: () => _setFilter(OnlineSearchFilter.all),
              ),
              const SizedBox(width: AppSpacing.xs),
              Opacity(
                opacity: ytEnabled ? 1.0 : 0.5,
                child: _SourceChip(
                  label: ytEnabled
                      ? AppStrings.exploreFilterYoutube
                      : AppStrings.exploreYoutubeDisabledChip,
                  selected: ytEnabled && filter == OnlineSearchFilter.youtube,
                  onTap: () {
                    if (!ytEnabled) {
                      showPrumoSnack(
                        context,
                        AppStrings.exploreYoutubeBlockedNotice,
                      );
                      return;
                    }
                    _setFilter(OnlineSearchFilter.youtube);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _SourceChip(
                label: AppStrings.exploreFilterSoundCloud,
                selected: filter == OnlineSearchFilter.soundcloud,
                onTap: () => _setFilter(OnlineSearchFilter.soundcloud),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Conteúdo principal: resultados de busca ou recomendações.
        Expanded(
          child: _activeQuery.isNotEmpty
              ? _buildSearchBody(p, favKeys)
              : _buildRecommendationsBody(p, favKeys),
        ),
      ],
    );
  }

  Widget _buildRecommendationsBody(PrumoPalette p, Set<String> favKeys) {
    if (_recsLoading && _sections.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_recsHasHistory) {
      return const EmptyState(
        message: AppStrings.exploreNoHistory,
        mascotSize: AppSizes.mascotSmall,
      );
    }
    if (_sections.isEmpty && _recsError != null) {
      return EmptyState(
        message: _recsError!,
        hint: AppStrings.exploreNoInternetHint,
        mascotSize: AppSizes.mascotSmall,
        action: PillChip(
          label: AppStrings.exploreTryAgain,
          variant: PillChipVariant.accent,
          height: AppSizes.pillButtonHeight,
          onTap: () =>
              unawaited(_ensureRecommendationsLoaded(forceRefresh: true)),
        ),
      );
    }
    if (_sections.isEmpty) {
      return const EmptyState(
        message: AppStrings.exploreNoHistory,
        mascotSize: AppSizes.mascotSmall,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      itemCount: _sections.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, idx) {
        final section = _sections[idx];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
              child: SectionLabel(section.title),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (section.tracks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  OnlineMediaService.emptySectionMessageFor(
                    ref.read(exploreFilterProvider),
                  ),
                  style: AppText.caption(p),
                ),
              )
            else
              SizedBox(
                height: 188,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: section.tracks.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final item = section.tracks[i];
                    final isFav = favKeys.contains(item.onlineKey);
                    return _ExploreSquareCard(
                      track: item,
                      isFavorite: isFav,
                      onTap: () => _playOnlineList(section.tracks, i),
                      onLongPress: () => _showTrackMenu(item, isFav),
                      onToggleFavorite: () => _toggleFavoriteOnline(item),
                      onAddToPlaylist: () => _addToPlaylistOnline(item),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSearchBody(PrumoPalette p, Set<String> favKeys) {
    if (_searchLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_results.isEmpty) {
      final msg = _searchErrors.isNotEmpty
          ? _searchErrors.first
          : AppStrings.exploreNoResults;
      return EmptyState(
        message: msg,
        mascotSize: AppSizes.mascotSmall,
      );
    }

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          if (_searchErrors.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                0,
                AppSpacing.sm,
                AppSpacing.xs,
              ),
              child: Text(
                _searchErrors.join(' '),
                style: AppText.caption(p).copyWith(color: p.gold),
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: EdgeInsets.zero,
              itemCount: _results.length + (_loadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= _results.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final item = _results[index];
                final isFav = favKeys.contains(item.onlineKey);
                return _ExploreSearchRow(
                  track: item,
                  isFavorite: isFav,
                  onTap: () => _playOnlineList(_results, index),
                  onLongPress: () => _showTrackMenu(item, isFav),
                  onToggleFavorite: () => _toggleFavoriteOnline(item),
                  onAddToPlaylist: () => _addToPlaylistOnline(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PillChip(
      label: label,
      variant: selected ? PillChipVariant.accent : PillChipVariant.neutral,
      height: AppSizes.chipHeight + 4,
      onTap: onTap,
    );
  }
}

class _ExploreSquareCard extends StatelessWidget {
  const _ExploreSquareCard({
    required this.track,
    required this.isFavorite,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleFavorite,
    required this.onAddToPlaylist,
  });

  final OnlineTrack track;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToPlaylist;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 132,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.item),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _OnlineThumb(
                  url: track.thumbnailUrl,
                  size: 132,
                  radius: AppRadii.item - 2,
                ),
                // Botões rápidos de coração e "+" sobre a capa (20-explorar-menu.png).
                Positioned(
                  top: 6,
                  right: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CoverQuickButton(
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isFavorite ? AppColors.accentPink : Colors.white,
                        onTap: onToggleFavorite,
                      ),
                      const SizedBox(width: 4),
                      _CoverQuickButton(
                        icon: Icons.add_rounded,
                        iconColor: Colors.white,
                        onTap: onAddToPlaylist,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(p).copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              '${track.artist} · ${track.provider.displayLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption(p).copyWith(fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverQuickButton extends StatelessWidget {
  const _CoverQuickButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.62),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: iconColor),
      ),
    );
  }
}

class _ExploreSearchRow extends StatelessWidget {
  const _ExploreSearchRow({
    required this.track,
    required this.isFavorite,
    required this.onTap,
    required this.onLongPress,
    required this.onToggleFavorite,
    required this.onAddToPlaylist,
  });

  final OnlineTrack track;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddToPlaylist;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dur = track.durationMs > 0
        ? ' · ${formatDuration(Duration(milliseconds: track.durationMs))}'
        : '';

    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.small),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs + 2,
        ),
        child: Row(
          children: [
            _OnlineThumb(
              url: track.thumbnailUrl,
              size: 46,
              radius: 10,
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    '${track.artist} · ${track.provider.shortLabel}$dur',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption(p).copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: AppSizes.iconSm,
                color: isFavorite ? AppColors.accentPink : p.textSecondary,
              ),
              visualDensity: VisualDensity.compact,
              onPressed: onToggleFavorite,
            ),
            IconButton(
              icon: Icon(
                Icons.playlist_add_rounded,
                size: AppSizes.iconSm + 2,
                color: p.textSecondary,
              ),
              visualDensity: VisualDensity.compact,
              onPressed: onAddToPlaylist,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnlineThumb extends StatelessWidget {
  const _OnlineThumb({
    required this.url,
    required this.size,
    required this.radius,
  });

  final String? url;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: p.chipFill,
        child: url != null && url!.isNotEmpty
            ? Image.network(
                url!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                cacheWidth: (size * 2).round(),
                errorBuilder: (_, _, _) => Icon(
                  Icons.music_note_rounded,
                  color: p.textTertiary,
                  size: size * 0.4,
                ),
              )
            : Icon(
                Icons.music_note_rounded,
                color: p.textTertiary,
                size: size * 0.4,
              ),
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.small),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md - 2,
        ),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconMd, color: iconColor ?? p.textPrimary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppText.body(p).copyWith(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
