import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/player_color_palette.dart';
import '../../../core/widgets/blurred_cover_background.dart';
import '../../../domain/models/visual_settings.dart';
import '../../now_playing/providers/player_providers.dart';
import '../../settings/providers/settings_providers.dart';

/// Fundo global do app: aplica o estilo escolhido em Configurações > Visual
/// e adapta o degradê dinamicamente à cor dominante da capa em reprodução
/// (com extração sob demanda via `CoverColorCache`, igual ao player em tela cheia).
class AppBackground extends ConsumerStatefulWidget {
  const AppBackground({super.key});

  @override
  ConsumerState<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends ConsumerState<AppBackground> {
  String? _extractedForPath;
  int? _extractedColor;

  void _ensureColor(String? coverPath, int? dbColor) {
    final cleanDb = PlayerColorPalette.sanitizeDominantColor(dbColor);
    if (coverPath == null || coverPath.isEmpty || cleanDb != null) return;
    final cached = CoverColorCache.getCached(coverPath);
    if (cached != null) {
      if (_extractedForPath != coverPath || _extractedColor != cached) {
        _extractedForPath = coverPath;
        _extractedColor = cached;
      }
      return;
    }
    if (_extractedForPath == coverPath) return;
    _extractedForPath = coverPath;
    unawaited(
      CoverColorCache.resolveFromFile(coverPath).then((color) {
        if (!mounted || color == null || _extractedForPath != coverPath) return;
        setState(() => _extractedColor = color);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visual = ref.watch(visualSettingsProvider);
    final coverPath = ref.watch(
      currentTrackProvider.select((v) => v.asData?.value?.coverPath),
    );
    final dominantColor = ref.watch(
      currentTrackProvider.select((v) => v.asData?.value?.dominantColor),
    );

    _ensureColor(coverPath, dominantColor);

    final cleanDb = PlayerColorPalette.sanitizeDominantColor(dominantColor);
    final effectiveDominant = cleanDb ??
        (_extractedForPath == coverPath
            ? _extractedColor
            : CoverColorCache.getCached(coverPath));

    final dyn = PlayerColorPalette.resolve(
      dominantColor: effectiveDominant,
      visual: visual,
      themePalette: context.palette,
    );

    final hasCover = coverPath != null && coverPath.isNotEmpty;
    final reduced = Theme.of(context).extension<PrumoMotion>()?.reduced ?? false;

    if (visual.style == BackgroundStyle.normal) {
      return BlurredCoverBackground(
        solid: true,
        cover: hasCover ? FileImage(File(coverPath)) : null,
        coverKey: coverPath,
        tint: null,
      );
    }

    // Quando há capa e cor extraída, usa degradê fiel idêntico ao FullPlayerPage
    // (evitando vazar azul/roxo do fundo padrão em capas P&B ou pretas).
    if (dyn.isTinted) {
      return AnimatedContainer(
        duration:
            reduced ? Duration.zero : const Duration(milliseconds: 320),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              dyn.bgTop,
              Color.lerp(dyn.bgTop, dyn.bgBottom, 0.55)!,
              dyn.bgBottom,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      );
    }

    return BlurredCoverBackground(
      solid: false,
      cover: hasCover ? FileImage(File(coverPath)) : null,
      coverKey: coverPath,
      tint: null,
    );
  }
}

/// Estrutura de telas secundárias (ex.: Configurações): fundo do app,
/// cabeçalho com voltar + título e conteúdo.
class SubpageScaffold extends StatelessWidget {
  const SubpageScaffold({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AppBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(title: title),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: Text(
              title,
              style: AppText.headline(p),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
