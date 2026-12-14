// Preferências de Configurações > Visual.

/// Tema da interface. "Auto" = claro de dia (6h–18h), escuro à noite,
/// igual ao app de desktop.
enum ThemeChoice { light, dark, auto }

/// Estilo do fundo. "Acrílico" existe só no desktop (Windows) e foi omitido.
enum BackgroundStyle { normal, blurredCover }

/// Cor de destaque. [fromCover] mantém o roxo padrão e deixa a cor
/// dominante de cada capa tingir o fundo; as demais trocam o roxo do app.
enum AccentChoice { fromCover, purple, blue, orange, green, pink }

/// Nível de animações.
enum AnimationLevel { full, reduced }

class VisualSettings {
  const VisualSettings({
    this.theme = ThemeChoice.dark,
    this.style = BackgroundStyle.blurredCover,
    this.accent = AccentChoice.fromCover,
    this.animations = AnimationLevel.full,
    this.cardShowYear = true,
    this.cardShowCodec = true,
    this.cardShowBitrate = false,
    this.cardShowPlayCount = true,
  });

  final ThemeChoice theme;
  final BackgroundStyle style;
  final AccentChoice accent;
  final AnimationLevel animations;

  // Cartão da música (quais chips exibir na tela Tocando; favorito e origem ficam sempre visíveis).
  final bool cardShowYear;
  final bool cardShowCodec;
  final bool cardShowBitrate;
  final bool cardShowPlayCount;

  bool get reducedMotion => animations == AnimationLevel.reduced;

  VisualSettings copyWith({
    ThemeChoice? theme,
    BackgroundStyle? style,
    AccentChoice? accent,
    AnimationLevel? animations,
    bool? cardShowYear,
    bool? cardShowCodec,
    bool? cardShowBitrate,
    bool? cardShowPlayCount,
  }) =>
      VisualSettings(
        theme: theme ?? this.theme,
        style: style ?? this.style,
        accent: accent ?? this.accent,
        animations: animations ?? this.animations,
        cardShowYear: cardShowYear ?? this.cardShowYear,
        cardShowCodec: cardShowCodec ?? this.cardShowCodec,
        cardShowBitrate: cardShowBitrate ?? this.cardShowBitrate,
        cardShowPlayCount: cardShowPlayCount ?? this.cardShowPlayCount,
      );

  @override
  bool operator ==(Object other) =>
      other is VisualSettings &&
      other.theme == theme &&
      other.style == style &&
      other.accent == accent &&
      other.animations == animations &&
      other.cardShowYear == cardShowYear &&
      other.cardShowCodec == cardShowCodec &&
      other.cardShowBitrate == cardShowBitrate &&
      other.cardShowPlayCount == cardShowPlayCount;

  @override
  int get hashCode => Object.hash(
        theme,
        style,
        accent,
        animations,
        cardShowYear,
        cardShowCodec,
        cardShowBitrate,
        cardShowPlayCount,
      );
}
