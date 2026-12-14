import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/lrc_parser.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/translation/translation_service.dart';
import '../../domain/models/lyrics.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';
import '../queue/queue_sheet.dart';
import '../shell/providers/shell_providers.dart';
import 'providers/lyrics_providers.dart';

/// Tela da aba Letras (13-letras.png adaptada para retrato),
/// com tradução offline (ML Kit) linha a linha e ajuste de sincronia (±0,5s).
class LyricsPage extends ConsumerWidget {
  const LyricsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(currentTrackProvider).asData?.value;
    if (track == null) {
      return const EmptyState(
        message: AppStrings.nothingPlaying,
        hint: AppStrings.nothingPlayingHint,
      );
    }

    final isTabVisible =
        ref.watch(currentTabProvider.select((i) => i == AppTab.lyrics));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LyricsHeader(track: track),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: isTabVisible
              ? _LyricsBody(track: track)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _LyricsHeader extends StatelessWidget {
  const _LyricsHeader({required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassCard(
      radius: AppRadii.item + 4,
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          TrackArtwork(
            coverPath: track.coverPath,
            size: 56,
            radius: AppRadii.small,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SectionLabel(AppStrings.lyricsHeaderLabel),
                const SizedBox(height: 2),
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.itemTitle(p)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${track.artist} — ${track.album}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption(p).copyWith(color: p.accentSoft),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          PillChip(
            label: AppStrings.queueTitle,
            icon: Icons.queue_music_rounded,
            onTap: () => showQueueSheet(context),
          ),
        ],
      ),
    );
  }
}

class _LyricsBody extends ConsumerStatefulWidget {
  const _LyricsBody({required this.track});

  final Track track;

  @override
  ConsumerState<_LyricsBody> createState() => _LyricsBodyState();
}

class _LyricsBodyState extends ConsumerState<_LyricsBody> {
  static final _translator = TranslationService();
  static final Map<int, List<String>> _translationCache = {};

  bool _showTranslation = false;
  bool _translating = false;
  int _syncOffsetMs = 0;
  int _translationEpoch = 0;

  @override
  void didUpdateWidget(covariant _LyricsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.track.id != widget.track.id) {
      ++_translationEpoch;
      _showTranslation = _translationCache.containsKey(widget.track.id);
      _translating = false;
      _syncOffsetMs = 0;
    }
  }

  Future<void> _toggleTranslate(TrackLyrics lyrics) async {
    if (_translating) return;
    if (_showTranslation) {
      setState(() => _showTranslation = false);
      return;
    }
    if (_translationCache.containsKey(widget.track.id)) {
      setState(() => _showTranslation = true);
      return;
    }

    final rawLines = lyrics.hasSynced
        ? lyrics.syncedLines.map((l) => l.text).toList()
        : lyrics.plainText!.replaceAll('\r\n', '\n').split('\n');
    final sample = rawLines.where((l) => l.trim().isNotEmpty).take(12).join('\n');
    if (sample.isEmpty) return;

    final epoch = ++_translationEpoch;
    setState(() => _translating = true);
    try {
      final decision = await _translator.analyzeTextLanguage(sample);
      if (!mounted || epoch != _translationEpoch) return;
      if (!decision.showButton && !decision.unsupportedLanguage) {
        setState(() => _translating = false);
        showPrumoSnack(context, 'Esta letra já está em português.');
        return;
      }
      final sourceLang = decision.sourceLanguage ?? TranslateLanguage.english;
      final ready = await _translator.areModelsDownloaded(sourceLang);
      if (!ready) {
        if (mounted) {
          showPrumoSnack(context, 'Baixando modelo de tradução...');
        }
        final downloaded = await _translator.downloadModels(sourceLang);
        if (!downloaded || !mounted || epoch != _translationEpoch) {
          if (mounted) {
            setState(() => _translating = false);
            showPrumoSnack(context, 'Não foi possível baixar o tradutor.');
          }
          return;
        }
      }

      final translated = await _translator.translateLinesToPortuguese(
        rawLines,
        source: sourceLang,
        isCancelled: () => !mounted || epoch != _translationEpoch,
      );
      if (!mounted || epoch != _translationEpoch) return;
      if (translated == null) {
        setState(() => _translating = false);
        showPrumoSnack(context, 'Não foi possível traduzir esta letra.');
        return;
      }
      _translationCache[widget.track.id] = translated;
      setState(() {
        _translating = false;
        _showTranslation = true;
      });
    } catch (_) {
      if (mounted && epoch == _translationEpoch) {
        setState(() => _translating = false);
        showPrumoSnack(context, 'Não foi possível traduzir esta letra.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lyricsAsync = ref.watch(trackLyricsProvider(widget.track));

    return lyricsAsync.when(
      loading: () => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: p.accent,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(AppStrings.lyricsSearching, style: AppText.caption(p)),
          ],
        ),
      ),
      error: (_, _) => const EmptyState(message: AppStrings.lyricsEmpty),
      data: (lyrics) {
        if (lyrics.isEmpty) {
          return const EmptyState(message: AppStrings.lyricsEmpty);
        }
        final translatedLines =
            _showTranslation ? _translationCache[widget.track.id] : null;
        final offsetSec = (_syncOffsetMs / 1000.0).toStringAsFixed(1);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barra de ferramentas da letra: Traduzir + Sincronia (±0,5s)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    PillChip(
                      label: _translating
                          ? 'Traduzindo...'
                          : (_showTranslation ? 'Ver original' : 'Traduzir'),
                      icon: Icons.translate_rounded,
                      variant: _showTranslation
                          ? PillChipVariant.gold
                          : PillChipVariant.neutral,
                      onTap: _translating ? null : () => _toggleTranslate(lyrics),
                    ),
                    if (lyrics.hasSynced) ...[
                      const SizedBox(width: AppSpacing.xs),
                      PillChip(
                        label: '-0,5s',
                        onTap: () => setState(
                          () => _syncOffsetMs = (_syncOffsetMs - 500).clamp(-10000, 10000),
                        ),
                      ),
                      const SizedBox(width: 4),
                      PillChip(
                        label: _syncOffsetMs == 0
                            ? 'Sinc 0s'
                            : '${_syncOffsetMs > 0 ? '+' : ''}${offsetSec}s',
                        variant: _syncOffsetMs != 0
                            ? PillChipVariant.accent
                            : PillChipVariant.neutral,
                        onTap: _syncOffsetMs == 0
                            ? null
                            : () => setState(() => _syncOffsetMs = 0),
                      ),
                      const SizedBox(width: 4),
                      PillChip(
                        label: '+0,5s',
                        onTap: () => setState(
                          () => _syncOffsetMs = (_syncOffsetMs + 500).clamp(-10000, 10000),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: lyrics.hasSynced
                  ? _SyncedLyricsView(
                      key: ValueKey('synced_${widget.track.id}'),
                      lines: lyrics.syncedLines,
                      translatedLines: translatedLines,
                      syncOffsetMs: _syncOffsetMs,
                    )
                  : _PlainLyricsView(
                      key: ValueKey('plain_${widget.track.id}'),
                      text: lyrics.plainText!,
                      translatedLines: translatedLines,
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Letra simples (sem marcas de tempo), rolável com suporte a tradução abaixo de cada verso.
class _PlainLyricsView extends StatelessWidget {
  const _PlainLyricsView({
    super.key,
    required this.text,
    this.translatedLines,
  });

  final String text;
  final List<String>? translatedLines;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final lines = text.replaceAll('\r\n', '\n').split('\n');

    return RepaintBoundary(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        itemCount: lines.length,
        itemBuilder: (context, index) {
          final line = lines[index].trim();
          if (line.isEmpty) {
            return const SizedBox(height: AppSpacing.lg);
          }
          final translated = (translatedLines != null &&
                  index < translatedLines!.length)
              ? translatedLines![index].trim()
              : '';
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                Text(
                  line,
                  textAlign: TextAlign.center,
                  style: AppText.body(p).copyWith(
                    fontSize: 16.5,
                    height: 1.45,
                    color: p.textPrimary.withValues(alpha: 0.90),
                  ),
                ),
                if (translated.isNotEmpty && translated != line) ...[
                  const SizedBox(height: 2),
                  Text(
                    translated,
                    textAlign: TextAlign.center,
                    style: AppText.caption(p).copyWith(
                      fontSize: 13.5,
                      color: p.gold.withValues(alpha: 0.88),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Letra sincronizada (LRC) com tradução opcional e ajuste de sincronia (±0,5s).
class _SyncedLyricsView extends ConsumerStatefulWidget {
  const _SyncedLyricsView({
    super.key,
    required this.lines,
    this.translatedLines,
    this.syncOffsetMs = 0,
  });

  final List<LrcLine> lines;
  final List<String>? translatedLines;
  final int syncOffsetMs;

  @override
  ConsumerState<_SyncedLyricsView> createState() => _SyncedLyricsViewState();
}

class _SyncedLyricsViewState extends ConsumerState<_SyncedLyricsView> {
  final _scrollController = ScrollController();
  late List<GlobalKey> _lineKeys;
  int _activeIndex = -1;
  bool _userScrolling = false;
  Timer? _resumeTimer;

  static const _resumeDelay = Duration(seconds: 4);
  static const _estimatedLineExtent = 54.0;

  Duration _adjusted(Duration pos) {
    final ms = (pos.inMilliseconds + widget.syncOffsetMs).clamp(0, 1 << 30);
    return Duration(milliseconds: ms);
  }

  @override
  void initState() {
    super.initState();
    _lineKeys = List.generate(widget.lines.length, (_) => GlobalKey());
    final initialPos = ref.read(positionProvider).asData?.value ?? Duration.zero;
    _activeIndex = LrcParser.activeLineIndex(widget.lines, _adjusted(initialPos));
    if (_activeIndex >= 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToActive(animate: false);
      });
    }
  }

  @override
  void didUpdateWidget(covariant _SyncedLyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lines != widget.lines ||
        oldWidget.syncOffsetMs != widget.syncOffsetMs) {
      if (oldWidget.lines != widget.lines) {
        _lineKeys = List.generate(widget.lines.length, (_) => GlobalKey());
      }
      final pos = ref.read(positionProvider).asData?.value ?? Duration.zero;
      _activeIndex = LrcParser.activeLineIndex(widget.lines, _adjusted(pos));
    }
  }

  @override
  void dispose() {
    _resumeTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _pauseAutoScrollTemporarily() {
    _userScrolling = true;
    _resumeTimer?.cancel();
    _resumeTimer = Timer(_resumeDelay, () {
      if (!mounted) return;
      _userScrolling = false;
      _scrollToActive(animate: !context.motion.reduced);
    });
  }

  void _scrollToActive({required bool animate}) {
    if (!mounted || _userScrolling || _activeIndex < 0) return;
    if (!_scrollController.hasClients) return;

    final ctx = _lineKeys[_activeIndex].currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.35,
        duration: animate ? context.motion.slow : Duration.zero,
        curve: Curves.easeOutCubic,
      );
      return;
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final viewport = _scrollController.position.viewportDimension;
    final target = (_activeIndex * _estimatedLineExtent - viewport * 0.32)
        .clamp(0.0, maxScroll);
    if (animate) {
      _scrollController.animateTo(
        target,
        duration: context.motion.slow,
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reducedMotion = context.motion.reduced;

    ref.listen<AsyncValue<Duration>>(positionProvider, (_, next) {
      final pos = next.asData?.value;
      if (pos == null) return;
      final idx = LrcParser.activeLineIndex(widget.lines, _adjusted(pos));
      if (idx != _activeIndex) {
        setState(() => _activeIndex = idx);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToActive(animate: !reducedMotion);
        });
      }
    });

    return RepaintBoundary(
      child: NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          if (notification.direction != ScrollDirection.idle) {
            _pauseAutoScrollTemporarily();
          }
          return false;
        },
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xxl * 2,
          ),
          itemCount: widget.lines.length,
          itemBuilder: (context, index) {
            final line = widget.lines[index];
            final active = index == _activeIndex;

            if (line.isInstrumentalPause) {
              return SizedBox(
                key: _lineKeys[index],
                height: AppSpacing.xl,
              );
            }

            final translated = (widget.translatedLines != null &&
                    index < widget.translatedLines!.length)
                ? widget.translatedLines![index].trim()
                : '';

            return InkWell(
              key: _lineKeys[index],
              borderRadius: BorderRadius.circular(AppRadii.small),
              onTap: () {
                _userScrolling = false;
                _resumeTimer?.cancel();
                final seekMs =
                    (line.timestamp.inMilliseconds - widget.syncOffsetMs)
                        .clamp(0, 1 << 30);
                ref
                    .read(playerServiceProvider)
                    .seek(Duration(milliseconds: seekMs));
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                child: Column(
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: context.motion.fast,
                      style: AppText.body(p).copyWith(
                        fontSize: active ? 19.5 : 16,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        height: 1.35,
                        color: active
                            ? p.textPrimary
                            : p.textPrimary.withValues(alpha: 0.45),
                        shadows: active
                            ? [
                                Shadow(
                                  color: p.accent.withValues(alpha: 0.65),
                                  blurRadius: 14,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        line.text,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    if (translated.isNotEmpty && translated != line.text) ...[
                      const SizedBox(height: 3),
                      Text(
                        translated,
                        textAlign: TextAlign.center,
                        style: AppText.caption(p).copyWith(
                          fontSize: active ? 14.5 : 12.5,
                          fontStyle: FontStyle.italic,
                          color: active
                              ? p.gold
                              : p.gold.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
