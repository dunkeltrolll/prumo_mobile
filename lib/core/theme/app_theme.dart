// Design system do Prumo Mobile.
//
// TODOS os valores visuais (cores, raios, espaçamentos, blur, opacidades,
// tipografia e durações) vivem neste arquivo. As telas e componentes nunca
// devem declarar cores ou tamanhos "soltos": usam estas constantes ou o
// [PrumoPalette] obtido via `context.palette`.
//
// Valores derivados das capturas em docs/referencia/ (app de desktop).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/models/visual_settings.dart';

/// Cores-base da marca (independentes de tema claro/escuro).
abstract final class AppColors {
  /// Roxo/lilás de destaque: itens ativos, sliders, chips selecionados.
  static const accent = Color(0xFF8B7BFF);

  /// Lilás claro para o texto de artista/álbum.
  static const accentSoft = Color(0xFFA99BFF);

  /// Dourado: botão play, rótulos de seção, badge de plays.
  static const gold = Color(0xFFF5B73D);

  /// Sombra inferior amarelada do botão play.
  static const goldShadow = Color(0xFFB9831C);

  /// Texto escuro usado sobre o dourado e sobre a pílula branca da navegação.
  static const onGold = Color(0xFF1A1426);

  /// Degradê de fundo quando não há faixa tocando (tema escuro).
  static const bgGradientTop = Color(0xFF0E0B1F);
  static const bgGradientBottom = Color(0xFF1B1636);

  /// Degradê de fundo do tema claro.
  static const bgLightTop = Color(0xFFF4F1FF);
  static const bgLightBottom = Color(0xFFE3DDFB);

  /// Cores fixas de destaque oferecidas em Configurações > Visual
  /// (lidas de 04-config-visual.png).
  static const accentPurple = Color(0xFF7B68F0);
  static const accentBlue = Color(0xFF2F74C8);
  static const accentOrange = Color(0xFFD4541C);
  static const accentGreen = Color(0xFF1F8C42);
  static const accentPink = Color(0xFFE1356F);

  /// Prévias dos cards de Configurações > Visual.
  static const previewLight = Color(0xFFF4F2FF);
  static const previewDark = Color(0xFF09080F);
  static const previewNormal = Color(0xFF1A1824);
  static const previewBlurInner = Color(0xFFF5B73D);
  static const previewBlurOuter = Color(0xFF5B4BD6);

  /// Corpo do mascote placeholder.
  static const mascotBody = Color(0xFF8E7BFF);
  static const mascotBodyDark = Color(0xFF6A55E8);
  static const mascotCheek = Color(0xFFFF8FB8);

  /// Chip "Favoritos" quando ativo (11-favoritos.png).
  static const favoriteActiveBg = Color(0x38E1356F);
  static const favoriteActiveBorder = Color(0x80E1356F);
  static const favoriteActiveFg = Color(0xFFFF6B9A);

  /// Fundo marrom-dourado translúcido da faixa tocando na lista (12-biblioteca-tocando.png).
  static const playingRowBg = Color(0x38F5B73D);
}

/// Raios de borda.
abstract final class AppRadii {
  static const double card = 28; // cards grandes, sheets
  static const double cover = 28; // capa grande na tela Tocando
  static const double item = 18; // itens de lista, cards de opção
  static const double small = 12; // capas pequenas
  static const double pill = 999; // chips e botões pílula
}

/// Espaçamentos.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 32;

  /// Margem lateral das telas.
  static const double screen = 16;
}

/// Tamanhos fixos de componentes.
abstract final class AppSizes {
  static const double topBarHeight = 44;
  static const double pillButtonHeight = 40;
  static const double navBarHeight = 56;
  static const double navItemHeight = 42;
  static const double chipHeight = 28;
  static const double playButton = 64;
  static const double playButtonSmall = 44;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double mascot = 120;
  static const double mascotSmall = 84;
  static const double optionPreview = 34;
  static const double colorSwatch = 26;
  static const double borderWidth = 1;
  static const double selectedBorderWidth = 2;
  static const double sheetHandleWidth = 40;
  static const double sheetHandleHeight = 4;
}

/// Intensidades de desfoque (sigma).
abstract final class AppBlur {
  /// Desfoque dos painéis de vidro (BackdropFilter).
  /// Valor moderado para manter boa fluidez em GPUs de entrada.
  static const double glass = 18;

  /// Desfoque da capa no fundo de tela cheia. Aplicado sobre uma versão
  /// bem reduzida da imagem (ver [BlurredCoverBackground]), o que produz o
  /// mesmo efeito difuso com custo mínimo de GPU.
  static const double cover = 36;

  /// Largura (px) para a qual a capa é reduzida antes do blur do fundo.
  static const int coverDecodeWidth = 64;
}

/// Opacidades recorrentes.
abstract final class AppOpacity {
  static const double scrim = 0.6; // camada escura sobre a capa desfocada
  static const double coverTint = 0.22; // força da cor dominante no fundo
  static const double glassDark = 0.42; // preenchimento do vidro escuro
  static const double glassLight = 0.55; // preenchimento do vidro claro
  static const double border = 0.10; // borda do vidro
  static const double secondaryText = 0.70;
  static const double tertiaryText = 0.50;
  static const double chip = 0.12;
  static const double disabled = 0.38;
}

/// Durações de animação. Use sempre via `context.motion` para respeitar a
/// opção "Animações: Reduzidas".
abstract final class AppDurations {
  static const fast = Duration(milliseconds: 200);
  static const normal = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 300);

  /// Duração usada no modo "Reduzidas" (quase instantâneo, sem movimento).
  static const reduced = Duration(milliseconds: 1);
}

/// Família tipográfica.
abstract final class AppFonts {
  static const family = 'Nunito';
}

/// Tamanhos de fonte.
abstract final class AppFontSizes {
  static const double label = 11.5; // rótulos de seção em caixa alta
  static const double chip = 12;
  static const double caption = 12.5;
  static const double body = 14;
  static const double bodyLarge = 15.5;
  static const double title = 18;
  static const double headline = 24;
  static const double display = 28;
  static const double sectionLetterSpacing = 1.6;
}

/// Paleta resolvida para o tema atual (claro/escuro + cor de destaque).
/// Disponível em qualquer widget via `context.palette`.
@immutable
class PrumoPalette extends ThemeExtension<PrumoPalette> {
  const PrumoPalette({
    required this.brightness,
    required this.accent,
    required this.accentSoft,
    required this.gold,
    required this.onGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.glassFill,
    required this.glassBorder,
    required this.sheetFill,
    required this.chipFill,
    required this.navActiveFill,
    required this.navActiveText,
    required this.scrim,
    required this.bgTop,
    required this.bgBottom,
    required this.solidBackground,
  });

  final Brightness brightness;
  final Color accent;
  final Color accentSoft;
  final Color gold;
  final Color onGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color glassFill;
  final Color glassBorder;
  final Color sheetFill;
  final Color chipFill;
  final Color navActiveFill;
  final Color navActiveText;
  final Color scrim;
  final Color bgTop;
  final Color bgBottom;

  /// Fundo sólido usado no estilo "Normal".
  final Color solidBackground;

  bool get isDark => brightness == Brightness.dark;

  factory PrumoPalette.dark(Color accent) => PrumoPalette(
        brightness: Brightness.dark,
        accent: accent,
        accentSoft: _soften(accent, Colors.white, AppColors.accentSoft),
        gold: AppColors.gold,
        onGold: AppColors.onGold,
        textPrimary: Colors.white,
        textSecondary: Colors.white.withValues(alpha: AppOpacity.secondaryText),
        textTertiary: Colors.white.withValues(alpha: AppOpacity.tertiaryText),
        glassFill: const Color(0xFF0B0916).withValues(alpha: AppOpacity.glassDark),
        glassBorder: Colors.white.withValues(alpha: AppOpacity.border),
        sheetFill: const Color(0xFF1C1830).withValues(alpha: 0.92),
        chipFill: Colors.white.withValues(alpha: AppOpacity.chip),
        navActiveFill: Colors.white,
        navActiveText: AppColors.onGold,
        scrim: Colors.black.withValues(alpha: AppOpacity.scrim),
        bgTop: AppColors.bgGradientTop,
        bgBottom: AppColors.bgGradientBottom,
        solidBackground: const Color(0xFF141122),
      );

  factory PrumoPalette.light(Color accent) => PrumoPalette(
        brightness: Brightness.light,
        accent: accent,
        accentSoft: _soften(accent, Colors.black, const Color(0xFF5E4FD8)),
        gold: AppColors.gold,
        onGold: AppColors.onGold,
        textPrimary: const Color(0xFF1B1636),
        textSecondary: const Color(0xFF1B1636).withValues(alpha: AppOpacity.secondaryText),
        textTertiary: const Color(0xFF1B1636).withValues(alpha: AppOpacity.tertiaryText),
        glassFill: Colors.white.withValues(alpha: AppOpacity.glassLight),
        glassBorder: const Color(0xFF1B1636).withValues(alpha: AppOpacity.border),
        sheetFill: const Color(0xFFF7F5FF).withValues(alpha: 0.95),
        chipFill: const Color(0xFF1B1636).withValues(alpha: 0.08),
        navActiveFill: const Color(0xFF1B1636),
        navActiveText: Colors.white,
        scrim: Colors.white.withValues(alpha: 0.55),
        bgTop: AppColors.bgLightTop,
        bgBottom: AppColors.bgLightBottom,
        solidBackground: const Color(0xFFF1EEFB),
      );

  /// Para o roxo padrão usamos exatamente o lilás das referências; para as
  /// outras cores de destaque, derivamos uma versão mais clara/escura.
  static Color _soften(Color accent, Color towards, Color fallback) =>
      accent == AppColors.accent ? fallback : Color.lerp(accent, towards, 0.3)!;

  @override
  PrumoPalette copyWith() => this;

  @override
  PrumoPalette lerp(ThemeExtension<PrumoPalette>? other, double t) {
    if (other is! PrumoPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PrumoPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      gold: l(gold, other.gold),
      onGold: l(onGold, other.onGold),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      glassFill: l(glassFill, other.glassFill),
      glassBorder: l(glassBorder, other.glassBorder),
      sheetFill: l(sheetFill, other.sheetFill),
      chipFill: l(chipFill, other.chipFill),
      navActiveFill: l(navActiveFill, other.navActiveFill),
      navActiveText: l(navActiveText, other.navActiveText),
      scrim: l(scrim, other.scrim),
      bgTop: l(bgTop, other.bgTop),
      bgBottom: l(bgBottom, other.bgBottom),
      solidBackground: l(solidBackground, other.solidBackground),
    );
  }
}

/// Preferência de movimento ("Completas" ou "Reduzidas").
@immutable
class PrumoMotion extends ThemeExtension<PrumoMotion> {
  const PrumoMotion({required this.reduced});

  final bool reduced;

  Duration get fast => reduced ? AppDurations.reduced : AppDurations.fast;
  Duration get normal => reduced ? AppDurations.reduced : AppDurations.normal;
  Duration get slow => reduced ? AppDurations.reduced : AppDurations.slow;

  @override
  PrumoMotion copyWith({bool? reduced}) =>
      PrumoMotion(reduced: reduced ?? this.reduced);

  @override
  PrumoMotion lerp(ThemeExtension<PrumoMotion>? other, double t) =>
      other is PrumoMotion && t >= 0.5 ? other : this;
}

/// Estilos de texto. Recebem a paleta para escolher a cor certa.
abstract final class AppText {
  static TextStyle sectionLabel(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.label,
        fontWeight: FontWeight.w800,
        letterSpacing: AppFontSizes.sectionLetterSpacing,
        color: p.gold,
      );

  static TextStyle display(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.display,
        fontWeight: FontWeight.w800,
        height: 1.15,
        color: p.textPrimary,
      );

  static TextStyle headline(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.headline,
        fontWeight: FontWeight.w800,
        color: p.textPrimary,
      );

  static TextStyle title(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.title,
        fontWeight: FontWeight.w800,
        color: p.textPrimary,
      );

  static TextStyle itemTitle(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.bodyLarge,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
      );

  static TextStyle body(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.body,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      );

  static TextStyle bodySecondary(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.body,
        fontWeight: FontWeight.w500,
        color: p.textSecondary,
      );

  static TextStyle caption(PrumoPalette p) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.caption,
        fontWeight: FontWeight.w500,
        color: p.textSecondary,
      );

  static TextStyle chip(Color color) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.chip,
        fontWeight: FontWeight.w800,
        color: color,
      );

  static TextStyle button(Color color) => TextStyle(
        fontFamily: AppFonts.family,
        fontSize: AppFontSizes.body,
        fontWeight: FontWeight.w800,
        color: color,
      );
}

/// Monta o [ThemeData] completo a partir das preferências visuais.
abstract final class AppTheme {
  static Color accentFor(AccentChoice choice) => switch (choice) {
        AccentChoice.fromCover => AppColors.accent,
        AccentChoice.purple => AppColors.accentPurple,
        AccentChoice.blue => AppColors.accentBlue,
        AccentChoice.orange => AppColors.accentOrange,
        AccentChoice.green => AppColors.accentGreen,
        AccentChoice.pink => AppColors.accentPink,
      };

  static ThemeData build({
    required Brightness brightness,
    required AccentChoice accent,
    required bool reducedMotion,
  }) {
    final accentColor = accentFor(accent);
    final palette = brightness == Brightness.dark
        ? PrumoPalette.dark(accentColor)
        : PrumoPalette.light(accentColor);

    final scheme = ColorScheme.fromSeed(
      seedColor: accentColor,
      brightness: brightness,
    ).copyWith(
      primary: accentColor,
      secondary: AppColors.gold,
      surface: palette.solidBackground,
      onSurface: palette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.family,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: Colors.transparent,
      splashFactory: InkSparkle.splashFactory,
      extensions: [palette, PrumoMotion(reduced: reducedMotion)],
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
            fontFamily: AppFonts.family,
            bodyColor: palette.textPrimary,
            displayColor: palette.textPrimary,
          ),
      iconTheme: IconThemeData(color: palette.textPrimary, size: AppSizes.iconMd),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.isDark ? const Color(0xFF2A2440) : const Color(0xFF1B1636),
        contentTextStyle: AppText.body(PrumoPalette.dark(accentColor)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.item),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          TargetPlatform.android: reducedMotion
              ? const _NoTransitionsBuilder()
              : const FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Ícones da barra de status de acordo com o tema.
  static SystemUiOverlayStyle overlayStyle(Brightness brightness) =>
      (brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
          .copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      );
}

/// Transição instantânea usada com "Animações: Reduzidas".
class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) =>
      child;
}

/// Atalhos de acesso ao design system.
extension PrumoThemeContext on BuildContext {
  PrumoPalette get palette => Theme.of(this).extension<PrumoPalette>()!;
  PrumoMotion get motion => Theme.of(this).extension<PrumoMotion>()!;
}
