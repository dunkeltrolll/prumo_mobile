import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/camelot_wheel.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/platform/audio_analyzer_channel.dart';
import '../../domain/models/playlist_mix.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';
import 'providers/library_providers.dart';

/// Abre o Editor de Transição no formato tela-cheia do Spotify Mix,
/// com cores, tipografia e estética do Prumo.
Future<void> showMixTransitionEditorSheet(
  BuildContext context, {
  required int playlistId,
  required Track fromTrack,
  required Track toTrack,
  required PlaylistTransition initial,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SpotifyStyleMixEditor(
      playlistId: playlistId,
      fromTrack: fromTrack,
      toTrack: toTrack,
      initial: initial,
    ),
  );
}

class _SpotifyStyleMixEditor extends ConsumerStatefulWidget {
  const _SpotifyStyleMixEditor({
    required this.playlistId,
    required this.fromTrack,
    required this.toTrack,
    required this.initial,
  });

  final int playlistId;
  final Track fromTrack;
  final Track toTrack;
  final PlaylistTransition initial;

  @override
  ConsumerState<_SpotifyStyleMixEditor> createState() =>
      _SpotifyStyleMixEditorState();
}

class _SpotifyStyleMixEditorState extends ConsumerState<_SpotifyStyleMixEditor>
    with SingleTickerProviderStateMixin {
  late PlaylistTransition _draft;
  int _activeTab = 0; // 0 = Preset, 1 = Volume, 2 = EQ, 3 = Efeitos
  bool _loadingWaveforms = false;
  List<double>? _peaksFrom;
  List<double>? _peaksTo;

  late final AnimationController _playheadCtrl;
  bool _previewing = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initial;
    _playheadCtrl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _draft.durationMs),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _previewing = false);
        }
      });
    unawaited(_loadWaveforms());
  }

  @override
  void dispose() {
    _playheadCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadWaveforms() async {
    if (!widget.fromTrack.isLocal && !widget.toTrack.isLocal) return;
    setState(() => _loadingWaveforms = true);
    try {
      final results = await Future.wait([
        widget.fromTrack.isLocal
            ? AudioAnalyzerChannel.analyzeTrack(
                trackId: widget.fromTrack.id,
                filePath: widget.fromTrack.path,
                buckets: 400,
              )
            : Future<AudioAnalysisResult?>.value(null),
        widget.toTrack.isLocal
            ? AudioAnalyzerChannel.analyzeTrack(
                trackId: widget.toTrack.id,
                filePath: widget.toTrack.path,
                buckets: 400,
              )
            : Future<AudioAnalysisResult?>.value(null),
      ]);
      if (!mounted) return;
      final resA = results[0];
      final resB = results[1];
      setState(() {
        _peaksFrom = resA?.peaks;
        _peaksTo = resB?.peaks;
        _loadingWaveforms = false;
      });
      final mixRepo = ref.read(mixRepositoryProvider);
      if (resA != null &&
          (widget.fromTrack.bpm == null ||
              widget.fromTrack.musicalKey == null)) {
        unawaited(mixRepo.updateTrackDjMetadata(
          trackId: widget.fromTrack.id,
          bpm: widget.fromTrack.bpm ?? resA.bpm,
          musicalKey: widget.fromTrack.musicalKey ?? resA.camelotKey,
        ));
      }
      if (resB != null &&
          (widget.toTrack.bpm == null || widget.toTrack.musicalKey == null)) {
        unawaited(mixRepo.updateTrackDjMetadata(
          trackId: widget.toTrack.id,
          bpm: widget.toTrack.bpm ?? resB.bpm,
          musicalKey: widget.toTrack.musicalKey ?? resB.camelotKey,
        ));
      }
    } catch (_) {
      if (mounted) setState(() => _loadingWaveforms = false);
    }
  }

  void _applyPreset(MixPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _draft = _draft.copyWith(
        preset: preset,
        volumeCurve: preset.defaultCurve,
        eqMode: preset.defaultEq,
        filterMode: preset.defaultFilter,
        durationMs: preset.defaultDurationMs,
        clearBars: true,
      );
    });
  }

  void _applyBars(int bars) {
    HapticFeedback.selectionClick();
    final bpm = widget.fromTrack.bpm ?? widget.toTrack.bpm ?? 120.0;
    final ms = MixCurveMath.barsToMs(bars: bars, bpm: bpm);
    setState(() {
      _draft = _draft.copyWith(bars: bars, durationMs: ms);
    });
  }

  Future<void> _togglePreview() async {
    final player = ref.read(playerServiceProvider);
    if (_previewing) {
      _playheadCtrl.stop();
      setState(() => _previewing = false);
      if (player.isPlaying) await player.togglePlayPause();
      return;
    }
    _playheadCtrl.duration = Duration(milliseconds: _draft.durationMs + 2000);
    _playheadCtrl.forward(from: 0.0);
    setState(() => _previewing = true);
    await player.previewTransition(
      from: widget.fromTrack,
      to: widget.toTrack,
      transition: _draft,
    );
  }

  Future<void> _save() async {
    final mixRepo = ref.read(mixRepositoryProvider);
    final cfg = await mixRepo.getConfig(widget.playlistId);
    if (cfg.mode != MixMode.custom || !cfg.enabled) {
      await mixRepo
          .saveConfig(cfg.copyWith(enabled: true, mode: MixMode.custom));
    }
    await mixRepo.saveTransition(_draft);
    final player = ref.read(playerServiceProvider);
    if (player.activeMixSession?.config.playlistId == widget.playlistId) {
      final session = await mixRepo.loadActiveSession(widget.playlistId);
      await player.setActiveMixSession(session);
    }
    if (!mounted) return;
    showPrumoSnack(context, AppStrings.mixSavedSnack);
    Navigator.of(context).pop();
  }

  Future<void> _resetToAuto() async {
    HapticFeedback.selectionClick();
    final mixRepo = ref.read(mixRepositoryProvider);
    await mixRepo.deleteTransition(
      playlistId: widget.playlistId,
      fromTrackId: widget.fromTrack.id,
      toTrackId: widget.toTrack.id,
    );
    final auto = MixCurveMath.resolveAutoTransition(
      playlistId: widget.playlistId,
      from: widget.fromTrack,
      to: widget.toTrack,
    );
    if (!mounted) return;
    setState(() => _draft = auto);
  }

  /// Arraste horizontal na PISTA A (superior): desliza a onda da música A para
  /// escolher exatamente em qual trecho ela começa a sair (`cueOutMs`).
  void _onTrackADrag(
    DragUpdateDetails details,
    int fromDurMs,
    int maxCueOut,
    int currentCueOut,
  ) {
    // Arrastar para a esquerda avança no tempo da faixa A (como rolar uma linha do tempo).
    final windowMs = math.max(12000, (_draft.durationMs * 2.2).round());
    final msPerPx = windowMs / 300.0;
    final deltaMs = (-details.delta.dx * msPerPx).round();
    final nextCueOut = (currentCueOut + deltaMs).clamp(1000, maxCueOut);
    if (nextCueOut != currentCueOut) {
      setState(() {
        _draft = _draft.copyWith(cueOutMs: nextCueOut);
      });
    }
  }

  /// Arraste horizontal na PISTA B (inferior): desliza a onda da música B para
  /// escolher exatamente em qual trecho ela entra (`cueInMs`).
  void _onTrackBDrag(
    DragUpdateDetails details,
    int maxCueIn,
    int currentCueIn,
  ) {
    final windowMs = math.max(12000, (_draft.durationMs * 2.2).round());
    final msPerPx = windowMs / 300.0;
    final deltaMs = (-details.delta.dx * msPerPx).round();
    final nextCueIn = (currentCueIn + deltaMs).clamp(0, maxCueIn);
    if (nextCueIn != currentCueIn) {
      setState(() {
        _draft = _draft.copyWith(cueInMs: nextCueIn);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fromDurMs = widget.fromTrack.durationMs > 0
        ? widget.fromTrack.durationMs
        : 180000;
    final toDurMs =
        widget.toTrack.durationMs > 0 ? widget.toTrack.durationMs : 180000;
    final maxCueOut = (fromDurMs - 1500).clamp(2000, fromDurMs);
    final effectiveCueOut = (_draft.cueOutMs ??
            (fromDurMs - _draft.durationMs).clamp(1000, maxCueOut))
        .clamp(1000, maxCueOut);
    final maxCueIn =
        math.min(120000, (toDurMs * 0.65).round()).clamp(1000, 120000);
    final effectiveCueIn = _draft.cueInMs.clamp(0, maxCueIn);
    final compat = CamelotWheel.compatibility(
      widget.fromTrack.musicalKey,
      widget.toTrack.musicalKey,
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: BoxDecoration(
        color: p.solidBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadii.card),
        ),
        border: Border(top: BorderSide(color: p.glassBorder)),
      ),
      child: Column(
        children: [
          // 1) Barra superior estilo Spotify Mix: Cancelar | Personalizar | Auto
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    AppStrings.cancel,
                    style: AppText.body(p).copyWith(color: p.textSecondary),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Personalizar transição',
                    textAlign: TextAlign.center,
                    style: AppText.itemTitle(p).copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _resetToAuto,
                  child: Text(
                    'Auto',
                    style: AppText.body(p).copyWith(
                      color: p.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2) Cabeçalho das duas faixas (A -> B) com capas, BPM e Camelot
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: Row(
              children: [
                Expanded(
                  child: _MiniTrackDeckChip(
                    track: widget.fromTrack,
                    deckColor: p.accent,
                    alignEnd: false,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    children: [
                      Icon(Icons.east_rounded, size: 16, color: p.gold),
                      Text(
                        '${(_draft.durationMs / 1000).toStringAsFixed(1)}s',
                        style: AppText.caption(p).copyWith(
                          color: p.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _MiniTrackDeckChip(
                    track: widget.toTrack,
                    deckColor: p.gold,
                    alignEnd: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // 3) Palco principal interativo de Waveform Dual-Track (estilo Spotify Mix)
          // Pista A (topo) e Pista B (base) deslizam independentemente sob o dedo!
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: GlassCard(
              blur: false,
              radius: AppRadii.item,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        _presetLabel(_draft.preset),
                        style: AppText.caption(p).copyWith(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (_compatBadge(compat).isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: p.gold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _compatBadge(compat),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: p.gold,
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        'Saída ${formatDuration(Duration(milliseconds: effectiveCueOut))} · '
                        'Entrada ${formatDuration(Duration(milliseconds: effectiveCueIn))}',
                        style: AppText.caption(p).copyWith(
                          fontSize: 10.5,
                          color: p.accentSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 144,
                    width: double.infinity,
                    child: _loadingWaveforms
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppStrings.mixWaveformLoading,
                                  style: AppText.caption(p),
                                ),
                              ],
                            ),
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              AnimatedBuilder(
                                animation: _playheadCtrl,
                                builder: (context, _) => CustomPaint(
                                  painter: _SpotifyMixWaveformPainter(
                                    peaksFrom: _peaksFrom,
                                    peaksTo: _peaksTo,
                                    fromDurationMs: fromDurMs,
                                    toDurationMs: toDurMs,
                                    cueOutMs: effectiveCueOut,
                                    cueInMs: effectiveCueIn,
                                    transitionDurationMs: _draft.durationMs,
                                    curve: _draft.volumeCurve,
                                    outColor: p.accent,
                                    inColor: p.gold,
                                    gridColor: p.glassBorder,
                                    playheadProgress: _previewing
                                        ? _playheadCtrl.value
                                        : null,
                                  ),
                                ),
                              ),
                              // Áreas de arraste independentes: topo = Faixa A, base = Faixa B
                              Column(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onHorizontalDragUpdate: (d) =>
                                          _onTrackADrag(
                                        d,
                                        fromDurMs,
                                        maxCueOut,
                                        effectiveCueOut,
                                      ),
                                      child: Align(
                                        alignment: Alignment.topLeft,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 4,
                                            top: 2,
                                          ),
                                          child: Text(
                                            '◀ Arraste faixa A ▶',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: p.accentSoft
                                                  .withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.translucent,
                                      onHorizontalDragUpdate: (d) =>
                                          _onTrackBDrag(
                                        d,
                                        maxCueIn,
                                        effectiveCueIn,
                                      ),
                                      child: Align(
                                        alignment: Alignment.bottomLeft,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            left: 4,
                                            bottom: 2,
                                          ),
                                          child: Text(
                                            '◀ Arraste faixa B ▶',
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              color: p.gold
                                                  .withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Botão circular central de Pré-ouvir / Pausar (igual ao Spotify Mix)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final bars in const [2, 4]) ...[
                        _CompactBarPill(
                          label: '$bars bars',
                          selected: _draft.bars == bars,
                          onTap: () => _applyBars(bars),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Material(
                        color: p.gold,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _togglePreview,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              _previewing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: AppColors.onGold,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      for (final bars in const [8, 12]) ...[
                        _CompactBarPill(
                          label: '$bars bars',
                          selected: _draft.bars == bars,
                          onTap: () => _applyBars(bars),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // 4) Área de controles da aba selecionada (com AnimatedSwitcher suave)
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: SingleChildScrollView(
                key: ValueKey(_activeTab),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                  vertical: AppSpacing.xs,
                ),
                child: _buildTabContent(
                  p,
                  maxCueOut: maxCueOut,
                  effectiveCueOut: effectiveCueOut,
                  maxCueIn: maxCueIn,
                  effectiveCueIn: effectiveCueIn,
                ),
              ),
            ),
          ),

          // 5) Barra inferior de 4 abas (Preset | Volume | EQ | Efeitos) + Salvar
          // SafeArea(top: false) garante que "Salvar" fique SEMPRE acima da barra do Android.
          Container(
            decoration: BoxDecoration(
              color: p.sheetFill,
              border: Border(top: BorderSide(color: p.glassBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  math.max(AppSpacing.md, MediaQuery.paddingOf(context).bottom),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        _BottomDockTab(
                          icon: Icons.auto_awesome_rounded,
                          label: 'Preset',
                          selected: _activeTab == 0,
                          onTap: () => setState(() => _activeTab = 0),
                        ),
                        _BottomDockTab(
                          icon: Icons.show_chart_rounded,
                          label: AppStrings.mixTabVolume,
                          selected: _activeTab == 1,
                          onTap: () => setState(() => _activeTab = 1),
                        ),
                        _BottomDockTab(
                          icon: Icons.equalizer_rounded,
                          label: AppStrings.mixTabEq,
                          selected: _activeTab == 2,
                          onTap: () => setState(() => _activeTab = 2),
                        ),
                        _BottomDockTab(
                          icon: Icons.blur_on_rounded,
                          label: AppStrings.mixTabEffects,
                          selected: _activeTab == 3,
                          onTap: () => setState(() => _activeTab = 3),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: PillChip(
                        label: AppStrings.save,
                        icon: Icons.check_rounded,
                        variant: PillChipVariant.gold,
                        height: AppSizes.pillButtonHeight,
                        onTap: _save,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent(
    PrumoPalette p, {
    required int maxCueOut,
    required int effectiveCueOut,
    required int maxCueIn,
    required int effectiveCueIn,
  }) {
    if (_activeTab == 0) {
      // Presets com mini-curvas reais (estilo Spotify Mix)
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 1.12,
        children: [
          for (final preset in MixPreset.values)
            _PresetCurveCard(
              label: _presetLabel(preset),
              curve: preset.defaultCurve,
              selected: _draft.preset == preset,
              onTap: () => _applyPreset(preset),
            ),
        ],
      );
    }

    if (_activeTab == 1) {
      // Volume: Curva + Duração + Pontos de saída/entrada
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final curve in MixVolumeCurve.values)
                PillChip(
                  label: _curveLabel(curve),
                  variant: _draft.volumeCurve == curve
                      ? PillChipVariant.accent
                      : PillChipVariant.neutral,
                  onTap: () => setState(
                    () => _draft = _draft.copyWith(volumeCurve: curve),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text(AppStrings.mixDurationLabel, style: AppText.caption(p)),
              const Spacer(),
              Text(
                '${(_draft.durationMs / 1000).toStringAsFixed(1)} s',
                style: AppText.caption(p).copyWith(
                  color: p.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: (_draft.durationMs / 1000.0).clamp(1.0, 16.0),
            min: 1.0,
            max: 16.0,
            divisions: 30,
            activeColor: p.gold,
            onChanged: (v) => setState(() {
              _draft = _draft.copyWith(
                durationMs: (v * 1000).round(),
                clearBars: true,
              );
            }),
          ),
          Row(
            children: [
              Text(AppStrings.mixCueOutLabel, style: AppText.caption(p)),
              const Spacer(),
              Text(
                formatDuration(Duration(milliseconds: effectiveCueOut)),
                style: AppText.caption(p).copyWith(color: p.textPrimary),
              ),
            ],
          ),
          Slider(
            value: effectiveCueOut.toDouble(),
            min: 1000,
            max: maxCueOut.toDouble(),
            activeColor: p.accent,
            onChanged: (v) => setState(() {
              _draft = _draft.copyWith(cueOutMs: v.round());
            }),
          ),
          Row(
            children: [
              Text(AppStrings.mixCueInLabel, style: AppText.caption(p)),
              const Spacer(),
              Text(
                formatDuration(Duration(milliseconds: effectiveCueIn)),
                style: AppText.caption(p).copyWith(color: p.textPrimary),
              ),
            ],
          ),
          Slider(
            value: effectiveCueIn.toDouble(),
            min: 0,
            max: maxCueIn.toDouble(),
            activeColor: p.gold,
            onChanged: (v) => setState(() {
              _draft = _draft.copyWith(cueInMs: v.round());
            }),
          ),
        ],
      );
    }

    if (_activeTab == 2) {
      // EQ visual (Bass Swap / Mid Swap / Full Swap) + Beatmatch ±6%
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
            childAspectRatio: 2.1,
            children: [
              for (final eq in MixEqMode.values)
                _SelectableDeckOption(
                  label: _eqLabel(eq),
                  icon: Icons.equalizer_rounded,
                  selected: _draft.eqMode == eq,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _draft = _draft.copyWith(eqMode: eq));
                  },
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            blur: false,
            radius: AppRadii.item,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.mixTempoMatchTitle,
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AppStrings.mixTempoMatchDesc,
                        style: AppText.caption(p),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _draft.tempoMatch,
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(tempoMatch: v),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Efeitos (Sweep Passa-Baixa / Passa-Alta)
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.sm,
      mainAxisSpacing: AppSpacing.sm,
      childAspectRatio: 2.2,
      children: [
        for (final f in MixFilterMode.values)
          _SelectableDeckOption(
            label: _filterLabel(f),
            icon: Icons.waves_rounded,
            selected: _draft.filterMode == f,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _draft = _draft.copyWith(filterMode: f));
            },
          ),
      ],
    );
  }

  static String _presetLabel(MixPreset p) => switch (p) {
        MixPreset.fade => 'Fade',
        MixPreset.rise => 'Rise',
        MixPreset.blend => 'Blend',
        MixPreset.overlap => 'Overlap',
        MixPreset.wave => 'Wave',
        MixPreset.slam => 'Slam',
      };

  static String _curveLabel(MixVolumeCurve c) => switch (c) {
        MixVolumeCurve.linear => 'Linear',
        MixVolumeCurve.equalPower => 'Blend',
        MixVolumeCurve.exponential => 'Rise',
        MixVolumeCurve.overlap => 'Overlap',
        MixVolumeCurve.sCurve => 'Wave',
        MixVolumeCurve.slam => 'Slam',
      };

  static String _eqLabel(MixEqMode e) => switch (e) {
        MixEqMode.none => 'Sem EQ extra',
        MixEqMode.bassSwap => 'Bass Swap',
        MixEqMode.midSwap => 'Troca de médios',
        MixEqMode.fullSwap => 'Troca completa',
      };

  static String _filterLabel(MixFilterMode f) => switch (f) {
        MixFilterMode.none => 'Sem filtro',
        MixFilterMode.lowPassOut => 'Passa-baixa saída',
        MixFilterMode.highPassOut => 'Passa-alta saída',
        MixFilterMode.lowPassIn => 'Passa-baixa entrada',
        MixFilterMode.highPassIn => 'Passa-alta entrada',
      };

  static String _compatBadge(CamelotCompatibility c) => switch (c) {
        CamelotCompatibility.perfect => 'Tom idêntico',
        CamelotCompatibility.harmonic => 'Harmônico',
        CamelotCompatibility.energyBoost => '+Energia',
        CamelotCompatibility.neutral => '',
      };
}

class _MiniTrackDeckChip extends StatelessWidget {
  const _MiniTrackDeckChip({
    required this.track,
    required this.deckColor,
    required this.alignEnd,
  });

  final Track track;
  final Color deckColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final meta = [
      if (track.bpm != null) '${track.bpm!.round()} BPM',
      if (track.musicalKey != null) track.musicalKey!,
    ].join(' · ');
    final info = Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(p).copyWith(
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            meta.isNotEmpty ? meta : track.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(p).copyWith(
              color: deckColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    final art = TrackArtwork(
      coverPath: track.coverPath,
      size: 34,
      radius: 6,
    );
    return Row(
      children: alignEnd
          ? [info, const SizedBox(width: 8), art]
          : [art, const SizedBox(width: 8), info],
    );
  }
}

class _CompactBarPill extends StatelessWidget {
  const _CompactBarPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? p.accent : p.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: selected ? p.accent : p.glassBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : p.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _BottomDockTab extends StatelessWidget {
  const _BottomDockTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? p.gold : p.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PresetCurveCard extends StatelessWidget {
  const _PresetCurveCard({
    required this.label,
    required this.curve,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final MixVolumeCurve curve;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: selected ? p.accent.withValues(alpha: 0.22) : p.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.item),
          border: Border.all(
            color: selected ? p.gold : p.glassBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _MiniCurvePainter(
                  curve: curve,
                  outColor: p.accentSoft,
                  inColor: p.gold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppText.caption(p).copyWith(
                color: selected ? p.gold : p.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableDeckOption extends StatelessWidget {
  const _SelectableDeckOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? p.accent.withValues(alpha: 0.22) : p.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.item),
          border: Border.all(
            color: selected ? p.gold : p.glassBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: selected ? p.gold : p.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption(p).copyWith(
                  color: selected ? p.gold : p.textPrimary,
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

class _MiniCurvePainter extends CustomPainter {
  const _MiniCurvePainter({
    required this.curve,
    required this.outColor,
    required this.inColor,
  });

  final MixVolumeCurve curve;
  final Color outColor;
  final Color inColor;

  @override
  void paint(Canvas canvas, Size size) {
    final outPath = Path();
    final inPath = Path();
    const steps = 20;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final (og, ig) = MixCurveMath.evaluateVolumes(curve: curve, t: t);
      final x = t * size.width;
      final yo = size.height - 4 - og * (size.height - 8);
      final yi = size.height - 4 - ig * (size.height - 8);
      if (i == 0) {
        outPath.moveTo(x, yo);
        inPath.moveTo(x, yi);
      } else {
        outPath.lineTo(x, yo);
        inPath.lineTo(x, yi);
      }
    }
    canvas.drawPath(
      outPath,
      Paint()
        ..color = outColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      inPath,
      Paint()
        ..color = inColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniCurvePainter oldDelegate) =>
      oldDelegate.curve != curve;
}

class _SpotifyMixWaveformPainter extends CustomPainter {
  const _SpotifyMixWaveformPainter({
    required this.peaksFrom,
    required this.peaksTo,
    required this.fromDurationMs,
    required this.toDurationMs,
    required this.cueOutMs,
    required this.cueInMs,
    required this.transitionDurationMs,
    required this.curve,
    required this.outColor,
    required this.inColor,
    required this.gridColor,
    this.playheadProgress,
  });

  final List<double>? peaksFrom;
  final List<double>? peaksTo;
  final int fromDurationMs;
  final int toDurationMs;
  final int cueOutMs;
  final int cueInMs;
  final int transitionDurationMs;
  final MixVolumeCurve curve;
  final Color outColor;
  final Color inColor;
  final Color gridColor;
  final double? playheadProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height / 2;

    // Janela total visível = 20% antes da transição + zona de transição + 20% depois.
    const preFrac = 0.18;
    const postFrac = 0.18;
    final zoneStartX = size.width * preFrac;
    final zoneEndX = size.width * (1.0 - postFrac);
    final zoneW = zoneEndX - zoneStartX;
    final preMs = (transitionDurationMs * (preFrac / (1.0 - preFrac - postFrac))).round();
    final totalViewMs =
        (transitionDurationMs / (1.0 - preFrac - postFrac)).round();

    // Destaque suave da zona de mistura (entre zoneStartX e zoneEndX).
    canvas.drawRect(
      Rect.fromLTRB(zoneStartX, 0, zoneEndX, size.height),
      Paint()..color = Colors.white.withValues(alpha: 0.04),
    );

    // Grade vertical de batidas.
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.24)
      ..strokeWidth = 1;
    for (var i = 1; i < 8; i++) {
      final x = size.width * (i / 8);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), gridPaint);

    // Marcadores verticais de início e fim da emenda.
    final edgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.4;
    canvas.drawLine(
        Offset(zoneStartX, 0), Offset(zoneStartX, size.height), edgePaint);
    canvas.drawLine(
        Offset(zoneEndX, 0), Offset(zoneEndX, size.height), edgePaint);

    // Barras da forma de onda REAL deslocando conforme cueOutMs e cueInMs!
    const barCount = 68;
    final barW = (size.width / barCount) * 0.62;

    for (var i = 0; i < barCount; i++) {
      final frac = i / (barCount - 1);
      final x = (i + 0.5) * (size.width / barCount);
      final timeInViewMs = (frac * totalViewMs).round() - preMs;

      // Posição real em ms na faixa A e na faixa B.
      final timeAMs = cueOutMs + timeInViewMs;
      final timeBMs = cueInMs + timeInViewMs;

      // Progresso da curva de volume naquele ponto horizontal.
      final double outGain;
      final double inGain;
      if (timeInViewMs <= 0) {
        outGain = 1.0;
        inGain = 0.0;
      } else if (timeInViewMs >= transitionDurationMs) {
        outGain = 0.0;
        inGain = 1.0;
      } else {
        final t = timeInViewMs / transitionDurationMs;
        final pair = MixCurveMath.evaluateVolumes(curve: curve, t: t);
        outGain = pair.$1;
        inGain = pair.$2;
      }

      // Pista A (metade superior) — visível antes e durante a saída.
      if (timeAMs >= 0 && timeAMs <= fromDurationMs) {
        final rawA = _sampleAtMs(peaksFrom, timeAMs, fromDurationMs, seed: 1);
        final visualA = rawA * (0.20 + 0.80 * outGain);
        final hA = (visualA * (midY - 12)).clamp(2.0, midY - 10);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - barW / 2, midY - hA - 2, barW, hA),
            const Radius.circular(2),
          ),
          Paint()
            ..color = outColor.withValues(
              alpha: (0.20 + 0.65 * outGain).clamp(0.15, 0.85),
            ),
        );
      }

      // Pista B (metade inferior) — visível durante a entrada e depois.
      if (timeBMs >= 0 && timeBMs <= toDurationMs) {
        final rawB = _sampleAtMs(peaksTo, timeBMs, toDurationMs, seed: 2);
        final visualB = rawB * (0.20 + 0.80 * inGain);
        final hB = (visualB * (midY - 12)).clamp(2.0, midY - 10);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - barW / 2, midY + 2, barW, hB),
            const Radius.circular(2),
          ),
          Paint()
            ..color = inColor.withValues(
              alpha: (0.20 + 0.65 * inGain).clamp(0.15, 0.85),
            ),
        );
      }
    }

    // Curvas de volume desenhadas exatamente sobre a zona de transição.
    final outLine = Path()..moveTo(0, 10)..lineTo(zoneStartX, 10);
    final inLine = Path()
      ..moveTo(0, size.height - 10)
      ..lineTo(zoneStartX, size.height - 10);
    const steps = 40;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final (outGain, inGain) =
          MixCurveMath.evaluateVolumes(curve: curve, t: t);
      final x = zoneStartX + t * zoneW;
      final yOut = size.height - 10 - outGain * (size.height - 20);
      final yIn = size.height - 10 - inGain * (size.height - 20);
      outLine.lineTo(x, yOut);
      inLine.lineTo(x, yIn);
    }
    outLine.lineTo(size.width, size.height - 10);
    inLine.lineTo(size.width, 10);

    canvas.drawPath(
      outLine,
      Paint()
        ..color = outColor
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      inLine,
      Paint()
        ..color = inColor
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke,
    );

    // Agulha animada (playhead) durante a pré-escuta.
    if (playheadProgress != null) {
      final px = playheadProgress!.clamp(0.0, 1.0) * size.width;
      canvas.drawLine(
        Offset(px, 0),
        Offset(px, size.height),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.2,
      );
      canvas.drawCircle(
        Offset(px, 4),
        4,
        Paint()..color = Colors.white,
      );
    }
  }

  static double _sampleAtMs(
    List<double>? peaks,
    int timeMs,
    int durationMs, {
    required int seed,
  }) {
    final safeDur = math.max(1, durationMs);
    final posFrac = (timeMs / safeDur).clamp(0.0, 1.0);
    if (peaks == null || peaks.isEmpty) {
      // Fallback determinístico que ainda se move ao arrastar!
      final phase = (timeMs / 420.0) + seed * 1.7;
      return (0.35 + 0.50 * (math.sin(phase) * math.cos(phase * 0.43)).abs())
          .clamp(0.15, 1.0);
    }
    final exactIdx = posFrac * (peaks.length - 1);
    final i0 = exactIdx.floor().clamp(0, peaks.length - 1);
    final i1 = exactIdx.ceil().clamp(0, peaks.length - 1);
    final f = exactIdx - i0;
    return (peaks[i0] * (1.0 - f) + peaks[i1] * f).clamp(0.12, 1.0);
  }

  @override
  bool shouldRepaint(covariant _SpotifyMixWaveformPainter oldDelegate) =>
      oldDelegate.curve != curve ||
      oldDelegate.cueOutMs != cueOutMs ||
      oldDelegate.cueInMs != cueInMs ||
      oldDelegate.transitionDurationMs != transitionDurationMs ||
      oldDelegate.peaksFrom != peaksFrom ||
      oldDelegate.peaksTo != peaksTo ||
      oldDelegate.playheadProgress != playheadProgress;
}
