import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rótulo de seção em CAIXA ALTA, dourado, peso 800, espaçamento largo
/// (ex.: "TOCANDO AGORA", "A SEGUIR").
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing, this.suffix});

  final String text;

  /// Texto menor após o rótulo (ex.: "· arraste para reordenar").
  final String? suffix;

  /// Widget alinhado à direita (ex.: botão "Salvar").
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final label = Text.rich(
      TextSpan(
        text: text.toUpperCase(),
        style: AppText.sectionLabel(p),
        children: [
          if (suffix != null)
            TextSpan(
              text: ' $suffix',
              style: AppText.caption(p).copyWith(fontSize: AppFontSizes.label),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    if (trailing == null) return label;
    return Row(
      children: [
        Expanded(child: label),
        trailing!,
      ],
    );
  }
}
