import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_label.dart';
import '../../domain/models/visual_settings.dart';
import '../shell/widgets/app_background.dart';
import 'providers/settings_providers.dart';

/// Configurações > Visual (04-config-visual.png e 05-config-visual-2.png),
/// adaptada para retrato. Itens exclusivos do desktop foram omitidos.
class VisualSettingsPage extends ConsumerWidget {
  const VisualSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final s = ref.watch(visualSettingsProvider);
    final notifier = ref.read(visualSettingsProvider.notifier);

    return SubpageScaffold(
      title: AppStrings.sectionVisual,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          // TEMA ("PADRÃO" no desktop)
          const SectionLabel(AppStrings.themeHeader),
          const SizedBox(height: AppSpacing.sm),
          _OptionRow(
            children: [
              _OptionCard(
                preview: const _CirclePreview(color: AppColors.previewLight),
                title: AppStrings.themeLight,
                description: AppStrings.themeLightDesc,
                selected: s.theme == ThemeChoice.light,
                onTap: () => notifier.update((v) => v.copyWith(theme: ThemeChoice.light)),
              ),
              _OptionCard(
                preview: const _CirclePreview(color: AppColors.previewDark),
                title: AppStrings.themeDark,
                description: AppStrings.themeDarkDesc,
                selected: s.theme == ThemeChoice.dark,
                onTap: () => notifier.update((v) => v.copyWith(theme: ThemeChoice.dark)),
              ),
              _OptionCard(
                preview: const _CirclePreview(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.previewLight,
                      AppColors.previewLight,
                      AppColors.previewDark,
                      AppColors.previewDark,
                    ],
                    stops: [0, 0.5, 0.5, 1],
                  ),
                ),
                title: AppStrings.themeAuto,
                description: AppStrings.themeAutoDesc,
                selected: s.theme == ThemeChoice.auto,
                onTap: () => notifier.update((v) => v.copyWith(theme: ThemeChoice.auto)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // ESTILO
          const SectionLabel(AppStrings.styleHeader),
          const SizedBox(height: AppSpacing.sm),
          _OptionRow(
            children: [
              _OptionCard(
                preview: const _CirclePreview(color: AppColors.previewNormal),
                title: AppStrings.styleNormal,
                description: AppStrings.styleNormalDesc,
                selected: s.style == BackgroundStyle.normal,
                onTap: () => notifier.update((v) => v.copyWith(style: BackgroundStyle.normal)),
              ),
              _OptionCard(
                preview: const _CirclePreview(
                  gradient: RadialGradient(
                    center: Alignment(-0.2, -0.3),
                    radius: 0.8,
                    colors: [AppColors.previewBlurInner, AppColors.previewBlurOuter],
                  ),
                ),
                title: AppStrings.styleBlurred,
                description: AppStrings.styleBlurredDesc,
                selected: s.style == BackgroundStyle.blurredCover,
                onTap: () =>
                    notifier.update((v) => v.copyWith(style: BackgroundStyle.blurredCover)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // COR DE DESTAQUE
          const SectionLabel(AppStrings.accentHeader),
          const SizedBox(height: AppSpacing.sm),
          _AccentPicker(
            value: s.accent,
            onChanged: (a) => notifier.update((v) => v.copyWith(accent: a)),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(AppStrings.accentHint, style: AppText.caption(p)),
          const SizedBox(height: AppSpacing.xl),

          // ANIMAÇÕES
          const SectionLabel(AppStrings.animationsHeader),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: _Segmented<AnimationLevel>(
              value: s.animations,
              options: const [
                (AnimationLevel.full, AppStrings.animationsFull),
                (AnimationLevel.reduced, AppStrings.animationsReduced),
              ],
              onChanged: (a) => notifier.update((v) => v.copyWith(animations: a)),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // CARTÃO DA MÚSICA (chips exibidos na tela Tocando)
          const SectionLabel(AppStrings.musicCardHeader),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                _CardChipCheckbox(
                  label: AppStrings.musicCardYear,
                  value: s.cardShowYear,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(cardShowYear: v)),
                ),
                Divider(color: p.glassBorder, height: 1),
                _CardChipCheckbox(
                  label: AppStrings.musicCardCodec,
                  value: s.cardShowCodec,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(cardShowCodec: v)),
                ),
                Divider(color: p.glassBorder, height: 1),
                _CardChipCheckbox(
                  label: AppStrings.musicCardBitrate,
                  value: s.cardShowBitrate,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(cardShowBitrate: v)),
                ),
                Divider(color: p.glassBorder, height: 1),
                _CardChipCheckbox(
                  label: AppStrings.musicCardPlayCount,
                  value: s.cardShowPlayCount,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(cardShowPlayCount: v)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardChipCheckbox extends StatelessWidget {
  const _CardChipCheckbox({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadii.small),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Checkbox(
              value: value,
              activeColor: p.accent,
              checkColor: Colors.white,
              side: BorderSide(color: p.textSecondary, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label,
                style: AppText.body(p).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Linha de cards de opção com larguras iguais.
class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(child: c),
          ],
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.preview,
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final Widget preview;
  final String title;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      selected: selected,
      button: true,
      child: GlassCard(
        radius: AppRadii.item,
        blur: false,
        borderColor: selected ? p.accent : p.glassBorder,
        borderWidth: selected ? AppSizes.selectedBorderWidth : AppSizes.borderWidth,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        onTap: onTap,
        child: Column(
          children: [
            preview,
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.body(p).copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppText.caption(p).copyWith(fontSize: AppFontSizes.chip),
            ),
          ],
        ),
      ),
    );
  }
}

class _CirclePreview extends StatelessWidget {
  const _CirclePreview({this.color, this.gradient});

  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: AppSizes.optionPreview,
      height: AppSizes.optionPreview,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        gradient: gradient,
        border: Border.all(color: p.glassBorder),
      ),
    );
  }
}

/// "Da capa" + 5 cores fixas.
class _AccentPicker extends StatelessWidget {
  const _AccentPicker({required this.value, required this.onChanged});

  final AccentChoice value;
  final ValueChanged<AccentChoice> onChanged;

  static const _labels = {
    AccentChoice.purple: AppStrings.accentPurple,
    AccentChoice.blue: AppStrings.accentBlue,
    AccentChoice.orange: AppStrings.accentOrange,
    AccentChoice.green: AppStrings.accentGreen,
    AccentChoice.pink: AppStrings.accentPink,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fromCoverSelected = value == AccentChoice.fromCover;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // "Da capa": pílula com contorno quando selecionada.
        Material(
          color: p.chipFill,
          shape: StadiumBorder(
            side: BorderSide(
              color: fromCoverSelected ? p.textPrimary : Colors.transparent,
              width: AppSizes.selectedBorderWidth - 0.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(AccentChoice.fromCover),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Text(
                AppStrings.accentFromCover,
                style: AppText.chip(p.textPrimary).copyWith(fontSize: AppFontSizes.body),
              ),
            ),
          ),
        ),
        for (final entry in _labels.entries)
          _Swatch(
            color: AppTheme.accentFor(entry.key),
            label: entry.value,
            selected: value == entry.key,
            onTap: () => onChanged(entry.key),
          ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final motion = context.motion;
    return Semantics(
      label: label,
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: motion.fast,
          padding: const EdgeInsets.all(AppSpacing.xxs - 1),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? p.textPrimary : Colors.transparent,
              width: AppSizes.selectedBorderWidth,
            ),
          ),
          child: Container(
            width: AppSizes.colorSwatch,
            height: AppSizes.colorSwatch,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

/// Controle segmentado em pílula ("Completas" / "Reduzidas").
class _Segmented<T> extends StatelessWidget {
  const _Segmented({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final motion = context.motion;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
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
              child: AnimatedContainer(
                duration: motion.fast,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: ShapeDecoration(
                  color: v == value ? p.accent : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  label,
                  style: AppText.chip(v == value ? Colors.white : p.textPrimary)
                      .copyWith(fontSize: AppFontSizes.caption + 0.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
