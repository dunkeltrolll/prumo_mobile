import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/blurred_cover_background.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/track_artwork.dart';
import '../../core/widgets/track_list_tile.dart';
import '../../domain/models/library_models.dart';
import '../../domain/models/playback_context.dart';
import '../../domain/models/visual_settings.dart';
import '../biography/biography_page.dart';
import '../now_playing/providers/player_providers.dart';
import '../now_playing/widgets/mini_player.dart';
import '../settings/providers/settings_providers.dart';
import 'providers/library_providers.dart';
import 'track_menu_sheet.dart';

/// Tela de Álbum (Nível 2 da Biblioteca, ver 06-biblioteca.png e
/// 12-biblioteca-tocando.png).
///
/// Usa a capa desfocada do próprio álbum como fundo.
class AlbumPage extends ConsumerWidget {
  const AlbumPage({super.key, required this.album});

  final AlbumSummary album;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final style = ref.watch(visualSettingsProvider.select((s) => s.style));
    final accentChoice =
        ref.watch(visualSettingsProvider.select((s) => s.accent));

    final tracksAsync = ref.watch(
      albumTracksProvider((
        artistGroup: album.artistGroup,
        album: album.album,
      )),
    );
    final currentTrackId = ref.watch(currentTrackIdProvider);

    final hasCover = album.coverPath != null && album.coverPath!.isNotEmpty;
    final tint = (accentChoice == AccentChoice.fromCover &&
            album.dominantColor != null)
        ? Color(album.dominantColor!)
        : null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          BlurredCoverBackground(
            solid: style == BackgroundStyle.normal,
            cover: hasCover ? FileImage(File(album.coverPath!)) : null,
            coverKey: album.coverPath ?? album.album,
            tint: tint,
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Barra superior com botão voltar.
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: p.textPrimary,
                        ),
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: tracksAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (tracks) {
                      final headerCodec = tracks.isNotEmpty
                          ? tracks.first.codec
                          : album.codec;
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screen,
                        ),
                        child: GlassCard(
                          blur: false,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: CustomScrollView(
                            slivers: [
                              SliverToBoxAdapter(
                                child: _AlbumHeader(
                                  album: album,
                                  codec: headerCodec,
                                  onPlay: tracks.isEmpty
                                      ? null
                                      : () => ref
                                          .read(playerServiceProvider)
                                          .playQueue(
                                            tracks,
                                            context:
                                                PlaybackContext.album(album.album),
                                          ),
                                  onShuffle: tracks.isEmpty
                                      ? null
                                      : () => ref
                                          .read(playerServiceProvider)
                                          .playShuffled(
                                            tracks,
                                            context:
                                                PlaybackContext.album(album.album),
                                          ),
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: SizedBox(height: AppSpacing.md),
                              ),
                              SliverList.builder(
                                itemCount: tracks.length,
                                itemBuilder: (context, index) {
                                  final track = tracks[index];
                                  return TrackListTile(
                                    track: track,
                                    isCurrent: track.id == currentTrackId,
                                    showTrackNumber: true,
                                    onTap: () => ref
                                        .read(playerServiceProvider)
                                        .playQueue(
                                          tracks,
                                          startIndex: index,
                                          context:
                                              PlaybackContext.album(album.album),
                                        ),
                                    onLongPress: () =>
                                        showTrackMenuSheet(context, track),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Mini player na parte inferior para controle rápido.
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

class _AlbumHeader extends StatelessWidget {
  const _AlbumHeader({
    required this.album,
    required this.codec,
    required this.onPlay,
    required this.onShuffle,
  });

  final AlbumSummary album;
  final String codec;
  final VoidCallback? onPlay;
  final VoidCallback? onShuffle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final meta = album.year != null
        ? '${album.artistGroup} · $codec · ${album.year}'
        : '${album.artistGroup} · $codec';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TrackArtwork(
              coverPath: album.coverPath,
              size: 108,
              radius: AppRadii.item,
              shadow: true,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.album,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title(p).copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BiographyPage(
                          artistName: album.artistGroup,
                          albumName: album.album,
                          albumCoverPath: album.coverPath,
                          albumDominantColor: album.dominantColor,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            meta,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.body(p).copyWith(color: p.accentSoft),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Icon(
                          Icons.info_outline_rounded,
                          size: AppSizes.iconSm - 2,
                          color: p.accentSoft,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            PillChip(
              label: AppStrings.play,
              icon: Icons.play_arrow_rounded,
              variant: PillChipVariant.gold,
              height: AppSizes.pillButtonHeight - 4,
              onTap: onPlay,
            ),
            const SizedBox(width: AppSpacing.sm),
            PillChip(
              label: AppStrings.shuffle,
              icon: Icons.shuffle_rounded,
              height: AppSizes.pillButtonHeight - 4,
              onTap: onShuffle,
            ),
          ],
        ),
      ],
    );
  }
}
