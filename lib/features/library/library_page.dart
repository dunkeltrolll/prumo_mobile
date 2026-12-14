import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/m3u_codec.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../core/widgets/track_list_tile.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/playback_context.dart';
import '../biography/biography_page.dart';
import '../now_playing/providers/player_providers.dart';
import 'album_page.dart';
import 'folder_import_flow.dart';
import 'playlist_dialogs.dart';
import 'playlist_page.dart';
import 'providers/library_providers.dart';
import 'track_menu_sheet.dart';

enum _LibraryViewMode { artists, playlists }

/// Tela Biblioteca completa (Parte 1: Artistas > Álbuns > Faixas, busca em
/// seções e Favoritos). Playlists chegam na Parte 2.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _favoritesActive = false;
  _LibraryViewMode _mode = _LibraryViewMode.artists;

  /// Artistas atualmente expandidos no acordeão.
  final Set<String> _expandedArtists = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAlbum(AlbumSummary album) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AlbumPage(album: album)),
    );
  }

  Future<void> _playAll() async {
    final localOnly = ref.read(libraryLocalOnlyProvider);
    final tracks = await ref
        .read(trackRepositoryProvider)
        .getAll(localOnly: localOnly);
    if (tracks.isNotEmpty) {
      await ref.read(playerServiceProvider).playQueue(
            tracks,
            context: const PlaybackContext.library(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(libraryStatsProvider);
    final localOnly = ref.watch(libraryLocalOnlyProvider);

    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const EmptyState(
        message: AppStrings.libraryEmpty,
        hint: AppStrings.libraryEmptyHint,
      ),
      data: (stats) {
        if (stats.trackCount == 0 && !localOnly) {
          return EmptyState(
            message: AppStrings.libraryEmpty,
            hint: AppStrings.libraryEmptyHint,
            action: PillChip(
              label: AppStrings.addMusicFolder,
              icon: Icons.folder_open_rounded,
              variant: PillChipVariant.gold,
              height: AppSizes.pillButtonHeight,
              onTap: () => importMusicFolder(context, ref),
            ),
          );
        }

        final trimmedQuery = _query.trim();

        return Column(
          children: [
            // Linha 1: Busca + Tocar tudo
            _SearchAndPlayBar(
              controller: _searchController,
              hasQuery: _query.isNotEmpty,
              onChanged: (v) => setState(() => _query = v),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
              onPlayAll: stats.trackCount > 0 ? _playAll : null,
            ),
            const SizedBox(height: AppSpacing.xs + 2),

            // Linha 2: Favoritos | Tudo / Só no aparelho | Artistas / Playlists
            _FilterBar(
              favoritesActive: _favoritesActive,
              localOnly: localOnly,
              mode: _mode,
              onToggleFavorites: () =>
                  setState(() => _favoritesActive = !_favoritesActive),
              onLocalOnlyChanged: (v) =>
                  ref.read(libraryLocalOnlyProvider.notifier).setLocalOnly(v),
              onModeChanged: (m) => setState(() {
                _mode = m;
                _favoritesActive = false;
              }),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Conteúdo principal
            Expanded(
              child: trimmedQuery.isNotEmpty
                  ? _SearchResultsView(
                      query: trimmedQuery,
                      onSelectArtist: (artistName) {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _favoritesActive = false;
                          _mode = _LibraryViewMode.artists;
                          _expandedArtists.add(artistName);
                        });
                      },
                      onSelectAlbum: _openAlbum,
                    )
                  : _favoritesActive
                      ? const _FavoritesView()
                      : _mode == _LibraryViewMode.playlists
                          ? const _PlaylistsView()
                          : _ArtistsView(
                              stats: stats,
                              expandedArtists: _expandedArtists,
                              onToggleArtist: (name) => setState(() {
                                if (!_expandedArtists.remove(name)) {
                                  _expandedArtists.add(name);
                                }
                              }),
                              onOpenAlbum: _openAlbum,
                            ),
            ),
          ],
        );
      },
    );
  }
}

class _SearchAndPlayBar extends StatelessWidget {
  const _SearchAndPlayBar({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
    required this.onPlayAll,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback? onPlayAll;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Container(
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
                    controller: controller,
                    onChanged: onChanged,
                    style: AppText.body(p),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: AppStrings.searchHint,
                      hintStyle: AppText.bodySecondary(p),
                    ),
                  ),
                ),
                if (hasQuery)
                  GestureDetector(
                    onTap: onClear,
                    child: Icon(
                      Icons.close_rounded,
                      size: AppSizes.iconSm,
                      color: p.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        PillChip(
          label: AppStrings.playAll,
          icon: Icons.play_arrow_rounded,
          variant: PillChipVariant.gold,
          height: AppSizes.pillButtonHeight,
          onTap: onPlayAll,
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.favoritesActive,
    required this.localOnly,
    required this.mode,
    required this.onToggleFavorites,
    required this.onLocalOnlyChanged,
    required this.onModeChanged,
  });

  final bool favoritesActive;
  final bool localOnly;
  final _LibraryViewMode mode;
  final VoidCallback onToggleFavorites;
  final ValueChanged<bool> onLocalOnlyChanged;
  final ValueChanged<_LibraryViewMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const barHeight = AppSizes.chipHeight + 6;
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Chip Favoritos (rosado/vermelho quando ativo, ver 11-favoritos.png).
          SizedBox(
            height: barHeight,
            child: Material(
              color: favoritesActive ? AppColors.favoriteActiveBg : p.glassFill,
              shape: StadiumBorder(
                side: BorderSide(
                  color: favoritesActive
                      ? AppColors.favoriteActiveBorder
                      : p.glassBorder,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onToggleFavorites,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        size: AppSizes.iconSm - 4,
                        color: favoritesActive
                            ? AppColors.favoriteActiveFg
                            : p.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xxs + 1),
                      Text(
                        AppStrings.favorites,
                        style: AppText.chip(
                          favoritesActive
                              ? AppColors.favoriteActiveFg
                              : p.textPrimary,
                        ).copyWith(fontSize: AppFontSizes.label),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Tudo / Só no aparelho
          SizedBox(
            height: barHeight,
            child: _PillSegmented<bool>(
              value: localOnly,
              options: const [
                (false, AppStrings.filterAll),
                (true, AppStrings.filterLocalOnly),
              ],
              onChanged: onLocalOnlyChanged,
            ),
          ),

          // Artistas / Playlists
          SizedBox(
            height: barHeight,
            child: _PillSegmented<_LibraryViewMode>(
              value: mode,
              dimmed: favoritesActive,
              options: const [
                (_LibraryViewMode.artists, AppStrings.modeArtists),
                (_LibraryViewMode.playlists, AppStrings.modePlaylists),
              ],
              onChanged: onModeChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillSegmented<T> extends StatelessWidget {
  const _PillSegmented({
    required this.value,
    required this.options,
    required this.onChanged,
    this.dimmed = false,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
        color: p.glassFill,
        shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (v, label) in options)
            GestureDetector(
              onTap: () => onChanged(v),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: (!dimmed && v == value)
                      ? p.accent
                      : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  label,
                  style: AppText.chip(
                    (!dimmed && v == value) ? Colors.white : p.textSecondary,
                  ).copyWith(fontSize: AppFontSizes.label),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nível 1: lista de artistas com acordeão de álbuns (09 e 06).
class _ArtistsView extends ConsumerWidget {
  const _ArtistsView({
    required this.stats,
    required this.expandedArtists,
    required this.onToggleArtist,
    required this.onOpenAlbum,
  });

  final LibraryStats stats;
  final Set<String> expandedArtists;
  final ValueChanged<String> onToggleArtist;
  final ValueChanged<AlbumSummary> onOpenAlbum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final artistsAsync = ref.watch(artistsProvider);

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Text(
                  formatArtistCount(stats.artistCount),
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  formatTrackCount(stats.trackCount),
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),
          Expanded(
            child: artistsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const SizedBox.shrink(),
              data: (artists) {
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: artists.length,
                  itemBuilder: (context, index) {
                    final artist = artists[index];
                    final expanded = expandedArtists.contains(artist.name);
                    return _ArtistAccordionItem(
                      artist: artist,
                      expanded: expanded,
                      onToggle: () => onToggleArtist(artist.name),
                      onOpenAlbum: onOpenAlbum,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtistAccordionItem extends StatelessWidget {
  const _ArtistAccordionItem({
    required this.artist,
    required this.expanded,
    required this.onToggle,
    required this.onOpenAlbum,
  });

  final ArtistSummary artist;
  final bool expanded;
  final VoidCallback onToggle;
  final ValueChanged<AlbumSummary> onOpenAlbum;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.small),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm + 1,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  child: Text(
                    expanded ? '−' : '+',
                    style: AppText.body(p).copyWith(
                      color: p.textSecondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    artist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        AppText.body(p).copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                if (expanded) ...[
                  const SizedBox(width: AppSpacing.xs),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BiographyPage(artistName: artist.name),
                      ),
                    ),
                    child: Tooltip(
                      message: AppStrings.bioInfoTooltip,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxs),
                        child: Icon(
                          Icons.info_outline_rounded,
                          size: AppSizes.iconSm,
                          color: p.accentSoft,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${artist.trackCount}',
                  style: AppText.caption(p).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (expanded)
          _ExpandedAlbumsList(
            artistGroup: artist.name,
            onOpenAlbum: onOpenAlbum,
          ),
      ],
    );
  }
}

/// Carrega os álbuns do artista sob demanda somente quando expandido.
///
/// Cada linha começa alinhada ao nome do artista (`left = 36 dp`), tem altura
/// fixa de 64 dp, capa 48x48 com borda sutil e destaque dourado quando for o
/// álbum em reprodução.
class _ExpandedAlbumsList extends ConsumerWidget {
  const _ExpandedAlbumsList({
    required this.artistGroup,
    required this.onOpenAlbum,
  });

  final String artistGroup;
  final ValueChanged<AlbumSummary> onOpenAlbum;

  // Alinhamento horizontal exato com o início do nome do artista:
  // padding esquerdo (AppSpacing.sm = 10) + largura do "+/−" (20) + espaço (AppSpacing.xs = 6).
  static const double _indentLeft = AppSpacing.sm + 20 + AppSpacing.xs;
  static const double _rowHeight = 64;
  static const double _coverSize = 48;
  static const double _coverRadius = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final albumsAsync = ref.watch(albumsByArtistProvider(artistGroup));

    // Escuta apenas (artista, álbum) da faixa atual para não reconstruir por posição.
    final playingKey = ref.watch(
      currentTrackProvider.select((v) {
        final t = v.asData?.value;
        if (t == null) return null;
        final group = (t.albumArtist?.trim().isNotEmpty ?? false)
            ? t.albumArtist!.trim()
            : (t.artist.trim().isNotEmpty
                ? t.artist.trim()
                : AppStrings.unknownArtist);
        return (
          artistLower: group.toLowerCase(),
          albumLower: t.album.trim().toLowerCase(),
        );
      }),
    );

    return albumsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (albums) => ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemExtent: _rowHeight,
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          final isPlayingAlbum = playingKey != null &&
              playingKey.artistLower == album.artistGroup.trim().toLowerCase() &&
              playingKey.albumLower == album.album.trim().toLowerCase();

          return RepaintBoundary(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.small),
              onTap: () => onOpenAlbum(album),
              child: Padding(
                padding: const EdgeInsets.only(
                  left: _indentLeft,
                  right: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        TrackArtwork(
                          coverPath: album.coverPath,
                          size: _coverSize,
                          radius: _coverRadius,
                          showBorder: true,
                        ),
                        if (isPlayingAlbum)
                          Positioned(
                            right: 3,
                            bottom: 3,
                            child: Container(
                              width: 18,
                              height: 18,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.72),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: p.gold.withValues(alpha: 0.55),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.music_note_rounded,
                                size: 11,
                                color: p.gold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: AppSpacing.md - 2),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            album.album,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(p).copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.18,
                              color: isPlayingAlbum ? p.gold : p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatAlbumSubtitle(album.year, album.trackCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption(p).copyWith(
                              fontSize: AppFontSizes.label,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: AppSizes.iconSm,
                      color: p.textTertiary,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Lista plana de favoritos (ver 11-favoritos.png).
class _FavoritesView extends ConsumerWidget {
  const _FavoritesView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final favsAsync = ref.watch(favoritesProvider);
    final currentTrackId = ref.watch(currentTrackIdProvider);

    return favsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const SizedBox.shrink(),
      data: (tracks) {
        if (tracks.isEmpty) {
          return const EmptyState(
            message: AppStrings.favoritesEmpty,
            hint: AppStrings.favoritesEmptyHint,
            mascotSize: AppSizes.mascotSmall,
          );
        }

        return GlassCard(
          blur: false,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(
                  '${AppStrings.favorites} (${tracks.length})',
                  style: AppText.itemTitle(p)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: tracks.length,
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    return TrackListTile(
                      track: track,
                      isCurrent: track.id == currentTrackId,
                      subtitle: '${track.artist} — ${track.album}',
                      onTap: () => ref.read(playerServiceProvider).playQueue(
                            tracks,
                            startIndex: index,
                            context: const PlaybackContext.favorites(),
                          ),
                      onLongPress: () => showTrackMenuSheet(context, track),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Resultados da busca em seções: Artistas, Álbuns, Faixas.
class _SearchResultsView extends ConsumerWidget {
  const _SearchResultsView({
    required this.query,
    required this.onSelectArtist,
    required this.onSelectAlbum,
  });

  final String query;
  final ValueChanged<String> onSelectArtist;
  final ValueChanged<AlbumSummary> onSelectAlbum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final resultsAsync = ref.watch(librarySearchProvider(query));
    final currentTrackId = ref.watch(currentTrackIdProvider);

    return resultsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const SizedBox.shrink(),
      data: (results) {
        if (results.isEmpty) {
          return const EmptyState(
            message: AppStrings.noSearchResults,
            mascotSize: AppSizes.mascotSmall,
          );
        }

        return GlassCard(
          blur: false,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              if (results.artists.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: SectionLabel(AppStrings.searchSectionArtists),
                ),
                for (final artist in results.artists)
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    onTap: () => onSelectArtist(artist.name),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_rounded,
                            size: AppSizes.iconSm,
                            color: p.accentSoft,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              artist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(p)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            formatTrackCount(artist.trackCount),
                            style: AppText.caption(p),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],

              if (results.albums.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: SectionLabel(AppStrings.searchSectionAlbums),
                ),
                for (final album in results.albums)
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    onTap: () => onSelectAlbum(album),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs + 2,
                      ),
                      child: Row(
                        children: [
                          TrackArtwork(
                            coverPath: album.coverPath,
                            size: 42,
                            radius: AppRadii.small - 2,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  album.album,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(p)
                                      .copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  album.artistGroup,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.caption(p),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatTrackCount(album.trackCount),
                            style: AppText.caption(p),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
              ],

              if (results.tracks.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: SectionLabel(AppStrings.searchSectionTracks),
                ),
                for (final (index, track) in results.tracks.indexed)
                  TrackListTile(
                    track: track,
                    isCurrent: track.id == currentTrackId,
                    subtitle: '${track.artist} — ${track.album}',
                    onTap: () => ref.read(playerServiceProvider).playQueue(
                          results.tracks,
                          startIndex: index,
                          context: PlaybackContext.search(query),
                        ),
                    onLongPress: () => showTrackMenuSheet(context, track),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Tela Playlists na aba Biblioteca (ver 10-playlists.png):
/// "Playlists (N)", "+ Nova playlist" em lilás, playlists do usuário e
/// seção "Automáticas" com ícones dourados.
class _PlaylistsView extends ConsumerWidget {
  const _PlaylistsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final playlistsAsync = ref.watch(userPlaylistsProvider);

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: playlistsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const SizedBox.shrink(),
        data: (playlists) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              Text(
                '${AppStrings.modePlaylists} (${playlists.length})',
                style: AppText.itemTitle(p)
                    .copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),

              // "+ Nova playlist" e "Importar .m3u"
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      onTap: () => showCreatePlaylistDialog(context, ref),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.sm + 2,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: AppSizes.iconSm,
                              color: p.accentSoft,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              AppStrings.newPlaylist,
                              style: AppText.body(p).copyWith(
                                color: p.accentSoft,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PillChip(
                    label: 'Importar .m3u',
                    icon: Icons.file_open_outlined,
                    onTap: () => _importM3uPlaylist(context, ref),
                  ),
                ],
              ),

              // Playlists do usuário (com capa igual ao Spotify)
              for (final pl in playlists)
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlaylistPage.user(userPlaylist: pl),
                    ),
                  ),
                  onLongPress: () => _showPlaylistOptions(context, ref, pl),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs + 2,
                    ),
                    child: Row(
                      children: [
                        TrackArtwork(
                          coverPath: pl.coverPath,
                          size: 48,
                          radius: AppRadii.small,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pl.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(p).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Playlist · ${formatTrackCount(pl.trackCount)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption(p),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: AppSpacing.lg),

              // Seção "Automáticas" com ícones dourados
              Text(
                AppStrings.automaticPlaylists,
                style: AppText.itemTitle(p)
                    .copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),

              for (final kind in AutoPlaylistKind.values)
                InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlaylistPage.auto(autoKind: kind),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.sm + 2,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          autoPlaylistIcon(kind),
                          size: AppSizes.iconSm,
                          color: p.gold,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            autoPlaylistTitle(kind),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(p),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _importM3uPlaylist(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['m3u', 'm3u8', 'txt'],
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final content = utf8.decode(bytes, allowMalformed: true);
      final entries = M3uCodec.decodePaths(content);
      final library = await ref.read(trackRepositoryProvider).getAll();
      final matched = M3uCodec.matchLibraryTracks(entries, library);
      if (!context.mounted) return;
      if (matched.isEmpty) {
        showPrumoSnack(
          context,
          'Nenhuma música do arquivo .m3u foi encontrada na Biblioteca.',
        );
        return;
      }
      final rawName = picked.name
          .replaceAll(RegExp(r'\.(m3u8?|txt)$', caseSensitive: false), '');
      final plRepo = ref.read(playlistRepositoryProvider);
      final plId = await plRepo.createPlaylist(
        rawName.trim().isEmpty ? 'Playlist importada' : rawName.trim(),
      );
      for (final t in matched) {
        await plRepo.addTrack(plId, t.id);
      }
      if (context.mounted) {
        showPrumoSnack(
          context,
          'Playlist importada com ${matched.length} faixas.',
        );
      }
    } catch (_) {
      if (context.mounted) {
        showPrumoSnack(context, 'Não foi possível importar o arquivo .m3u.');
      }
    }
  }

  void _showPlaylistOptions(
    BuildContext context,
    WidgetRef ref,
    PlaylistSummary playlist,
  ) {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        child: GlassCard(
          color: p.sheetFill,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(playlist.name, style: AppText.title(p)),
              Divider(color: p.glassBorder, height: AppSpacing.lg),
              ListTile(
                dense: true,
                leading: Icon(Icons.edit_rounded, color: p.textPrimary),
                title: Text(AppStrings.rename, style: AppText.body(p)),
                onTap: () {
                  Navigator.of(ctx).pop();
                  showRenamePlaylistDialog(context, ref, playlist);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.accentPink,
                ),
                title: Text(
                  AppStrings.delete,
                  style: AppText.body(p).copyWith(color: AppColors.accentPink),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  showDeletePlaylistDialog(context, ref, playlist);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
