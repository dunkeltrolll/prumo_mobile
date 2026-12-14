import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/player_color_palette.dart';
import '../../../core/widgets/favorite_icon_button.dart';
import '../../../core/widgets/track_artwork.dart';
import '../../../domain/models/playback_context.dart';
import '../../settings/providers/settings_providers.dart';
import '../full_player_page.dart';
import '../providers/player_providers.dart';

/// Mini player exibido acima da navegação inferior em todas as abas exceto
/// Tocando (e oculto enquanto o player em tela cheia está aberto).
///
/// - Acompanha a cor dominante da capa (coerente com o player em tela cheia e
///   respeitando "Cor de destaque" e "Estilo" em Configurações > Visual).
/// - Tocar abre o player em tela cheia (com Hero na capa se animações completas).
/// - Deslizar para os lados troca para a próxima/anterior.
class MiniPlayer extends ConsumerStatefulWidget {
  const MiniPlayer({super.key});

  @override
  ConsumerState<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends ConsumerState<MiniPlayer> {
  double _swipeDx = 0;
  String? _extractingPath;
  int? _extractedColor;

  void _ensureColor(String? coverPath, int? dominantColor) {
    final needs = coverPath != null &&
        coverPath.isNotEmpty &&
        (dominantColor == null || dominantColor == 0xFF4285F4);
    if (needs && _extractingPath != coverPath) {
      _extractingPath = coverPath;
      final hit = CoverColorCache.getCached(coverPath);
      if (hit != null) {
        _extractedColor = hit;
      } else {
        _extractedColor = null;
        unawaited(_loadColor(coverPath));
      }
    } else if (!needs && _extractingPath != null) {
      _extractingPath = null;
      _extractedColor = null;
    }
  }

  Future<void> _loadColor(String coverPath) async {
    final c = await CoverColorCache.resolveFromFile(coverPath);
    if (mounted && _extractingPath == coverPath && c != null) {
      setState(() => _extractedColor = c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fullOpen = ref.watch(fullPlayerOpenProvider);
    if (fullOpen) return const SizedBox.shrink();

    final track = ref.watch(currentTrackProvider).asData?.value;
    if (track == null) return const SizedBox.shrink();

    _ensureColor(track.coverPath, track.dominantColor);

    final isPlaying = ref.watch(isPlayingProvider).asData?.value ?? false;
    final resolving = ref.watch(resolvingOnlineProvider).asData?.value ?? false;
    final buffering = ref.watch(isBufferingProvider).asData?.value ?? false;
    final showSpinner = FullPlayerRules.shouldShowPlaySpinner(
      isOnlineTrack: track.isOnline,
      isResolvingOnline: resolving,
      isBuffering: buffering,
      isPlaying: isPlaying,
    );
    final reduced = Theme.of(context).extension<PrumoMotion>()?.reduced ?? false;
    final visual = ref.watch(visualSettingsProvider);
    final p = context.palette;

    final effectiveDominant =
        (_extractingPath == track.coverPath && _extractedColor != null)
            ? _extractedColor
            : (CoverColorCache.getCached(track.coverPath) ?? track.dominantColor);
    final dyn = PlayerColorPalette.resolve(
      dominantColor: effectiveDominant,
      visual: visual,
      themePalette: p,
    );

    final titleColor = dyn.isTinted ? Colors.white : p.textPrimary;
    final artistColor = dyn.isTinted ? Colors.white70 : p.accentSoft;

    final artwork = TrackArtwork(
      coverPath: track.coverPath,
      size: 40,
      radius: AppRadii.small - 2,
    );

    return RepaintBoundary(
      child: GestureDetector(
        onHorizontalDragUpdate: (d) {
          setState(() {
            _swipeDx = (_swipeDx + d.delta.dx).clamp(-72.0, 72.0);
          });
        },
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (_swipeDx < -36 || v < -300) {
            ref.read(playerServiceProvider).skipToNext();
          } else if (_swipeDx > 36 || v > 300) {
            ref.read(playerServiceProvider).skipToPrevious();
          }
          setState(() => _swipeDx = 0);
        },
        onHorizontalDragCancel: () => setState(() => _swipeDx = 0),
        child: Transform.translate(
          offset: Offset(_swipeDx * 0.35, 0),
          child: AnimatedContainer(
            duration: reduced ? Duration.zero : const Duration(milliseconds: 280),
            decoration: BoxDecoration(
              color: dyn.miniBg,
              borderRadius: BorderRadius.circular(AppRadii.item),
              border: Border.all(
                color: dyn.isTinted ? Colors.white12 : p.glassBorder,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => openFullPlayer(context, ref),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.sm,
                        AppSpacing.xs + 2,
                        AppSpacing.xs,
                        AppSpacing.xs + 2,
                      ),
                      child: Row(
                        children: [
                          reduced
                              ? artwork
                              : Hero(
                                  tag: kFullPlayerArtworkHeroTag,
                                  child: artwork,
                                ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  track.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body(p).copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                  ),
                                ),
                                Text(
                                  track.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.caption(p).copyWith(
                                    color: artistColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          FavoriteIconButton(
                            isFavorite: track.isFavorite,
                            size: AppSizes.iconMd,
                            activeColor: dyn.accent,
                            inactiveColor:
                                dyn.isTinted ? Colors.white70 : p.textSecondary,
                            onPressed: () => ref
                                .read(playerServiceProvider)
                                .toggleFavorite(track),
                          ),
                          if (showSpinner)
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: p.gold,
                                ),
                              ),
                            )
                          else
                            IconButton(
                              tooltip: isPlaying
                                  ? AppStrings.pauseTooltip
                                  : AppStrings.playTooltip,
                              onPressed: () => ref
                                  .read(playerServiceProvider)
                                  .togglePlayPause(),
                              icon: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: p.gold,
                                size: AppSizes.iconLg,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _MiniProgressBar(
                      fallbackDurationMs: track.durationMs,
                      fillColor: dyn.progressFill,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniProgressBar extends ConsumerWidget {
  const _MiniProgressBar({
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
