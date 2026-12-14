import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/translation_decision.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/pill_chip.dart';
import '../../../core/widgets/prumo_snack.dart';
import '../../settings/providers/settings_providers.dart';
import '../providers/biography_providers.dart';

/// Exibe o texto de uma biografia (artista ou álbum) com detecção de idioma e
/// tradução no aparelho via ML Kit, cache no banco e alternância "Ver original".
class TranslatableBioText extends ConsumerStatefulWidget {
  const TranslatableBioText({
    super.key,
    required this.originalText,
    required this.cachedTranslation,
    required this.onSaveTranslation,
    this.fontSize = 15,
  });

  final String originalText;
  final String? cachedTranslation;
  final Future<void> Function(String translatedPt) onSaveTranslation;
  final double fontSize;

  @override
  ConsumerState<TranslatableBioText> createState() =>
      _TranslatableBioTextState();
}

class _TranslatableBioTextState extends ConsumerState<TranslatableBioText> {
  String? _translated;
  bool _showingTranslation = false;
  TranslationDecision? _decision;
  bool _needsModelDownloadHint = false;
  bool _downloadingModel = false;
  bool _translating = false;
  bool _cancelled = false;
  String? _inlineError;
  int _doneChunks = 0;
  int _totalChunks = 0;
  bool _autoTried = false;

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
  }

  @override
  void didUpdateWidget(covariant TranslatableBioText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.originalText != widget.originalText ||
        oldWidget.cachedTranslation != widget.cachedTranslation) {
      _autoTried = false;
      _syncFromWidget();
    }
  }

  void _syncFromWidget() {
    final cached = widget.cachedTranslation;
    if (cached != null && cached.trim().isNotEmpty) {
      _translated = cached;
      _showingTranslation = true;
      _decision = null;
      _needsModelDownloadHint = false;
      _inlineError = null;
      return;
    }

    _translated = null;
    _showingTranslation = false;
    _needsModelDownloadHint = false;
    _inlineError = null;
    _detectLanguage();
  }

  Future<void> _detectLanguage() async {
    final parsed = splitBioParagraphsAndCc(widget.originalText);
    final body = parsed.paragraphs.join('\n\n');
    if (body.isEmpty) return;

    final decision = await ref
        .read(translationServiceProvider)
        .analyzeTextLanguage(body);
    if (!mounted) return;
    setState(() => _decision = decision);

    final autoTranslate = ref.read(playbackSettingsProvider).autoTranslateBio;
    if (autoTranslate &&
        decision.showButton &&
        decision.sourceLanguage != null &&
        !_autoTried) {
      _autoTried = true;
      final modelsReady = await ref
          .read(translationServiceProvider)
          .areModelsDownloaded(decision.sourceLanguage!);
      if (!mounted) return;
      if (modelsReady) {
        await _runTranslation(decision.sourceLanguage!);
      } else {
        // Não desiste em silêncio: mostra aviso clicável para baixar o modelo.
        setState(() => _needsModelDownloadHint = true);
      }
    }
  }

  Future<void> _onUserTapTranslate() async {
    final decision = _decision;
    if (decision == null || _translating || _downloadingModel) return;

    if (decision.unsupportedLanguage || decision.sourceLanguage == null) {
      setState(() => _inlineError = AppStrings.bioLanguageUnsupported);
      showPrumoSnack(context, AppStrings.bioLanguageUnsupported);
      return;
    }

    final source = decision.sourceLanguage!;
    final service = ref.read(translationServiceProvider);
    final modelsReady = await service.areModelsDownloaded(source);
    if (!mounted) return;

    if (!modelsReady) {
      final confirmed = await _askDownloadConfirmation();
      if (confirmed != true || !mounted) return;

      setState(() {
        _downloadingModel = true;
        _inlineError = null;
      });
      final downloaded = await service.downloadModels(source);
      if (!mounted) return;
      setState(() => _downloadingModel = false);

      if (!downloaded) {
        setState(() => _inlineError = AppStrings.bioTranslateFailed);
        showPrumoSnack(context, AppStrings.bioTranslateFailed);
        return;
      }
      setState(() => _needsModelDownloadHint = false);
    }

    await _runTranslation(source);
  }

  Future<void> _runTranslation(TranslateLanguage source) async {
    final parsed = splitBioParagraphsAndCc(widget.originalText);
    final body = parsed.paragraphs.join('\n\n');
    if (body.isEmpty) return;

    setState(() {
      _translating = true;
      _cancelled = false;
      _inlineError = null;
      _doneChunks = 0;
      _totalChunks = 0;
    });

    final result = await ref
        .read(translationServiceProvider)
        .translateToPortuguese(
          body,
          source: source,
          isCancelled: () => _cancelled || !mounted,
          onProgress: (done, total) {
            if (!mounted) return;
            setState(() {
              _doneChunks = done;
              _totalChunks = total;
            });
          },
        );

    if (!mounted) return;
    setState(() => _translating = false);

    if (_cancelled) return;
    if (result == null || result.trim().isEmpty) {
      setState(() => _inlineError = AppStrings.bioTranslateFailed);
      showPrumoSnack(context, AppStrings.bioTranslateFailed);
      return;
    }

    await widget.onSaveTranslation(result);
    if (!mounted) return;
    setState(() {
      _translated = result;
      _showingTranslation = true;
      _needsModelDownloadHint = false;
      _inlineError = null;
    });
  }

  Future<bool?> _askDownloadConfirmation() {
    return showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) {
        final p = ctx.palette;
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GlassCard(
            color: p.sheetFill,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.bioDownloadModelTitle, style: AppText.title(p)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.bioDownloadModelBody,
                  style: AppText.bodySecondary(p),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(
                        AppStrings.cancel,
                        style: AppText.button(p.textSecondary),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(
                        AppStrings.bioDownloadModelAction,
                        style: AppText.button(Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final parsedOriginal = splitBioParagraphsAndCc(widget.originalText);
    final paragraphs = (_showingTranslation && _translated != null)
        ? _translated!
            .split(RegExp(r'\n+'))
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList()
        : parsedOriginal.paragraphs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Barra discreta de controle de tradução
        if (_downloadingModel)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.bioDownloadingModel, style: AppText.caption(p)),
                const SizedBox(height: AppSpacing.xxs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    backgroundColor: p.chipFill,
                    valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                  ),
                ),
              ],
            ),
          )
        else if (_translating)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: p.accent,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    _totalChunks > 0
                        ? '${AppStrings.bioTranslating} ($_doneChunks/$_totalChunks)'
                        : AppStrings.bioTranslating,
                    style: AppText.caption(p),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _cancelled = true),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    AppStrings.cancel,
                    style: AppText.caption(p).copyWith(
                      color: p.accentSoft,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (_translated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_showingTranslation)
                  Text(
                    AppStrings.bioTranslatedAuto,
                    style: AppText.caption(p).copyWith(
                      fontSize: AppFontSizes.label,
                      color: p.textTertiary,
                    ),
                  ),
                PillChip(
                  label: _showingTranslation
                      ? AppStrings.bioViewOriginal
                      : AppStrings.bioViewTranslation,
                  icon: Icons.translate_rounded,
                  onTap: () => setState(
                    () => _showingTranslation = !_showingTranslation,
                  ),
                ),
              ],
            ),
          )
        else if (_decision?.showButton ?? false)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PillChip(
                  label: _needsModelDownloadHint
                      ? AppStrings.bioTapToDownloadModel
                      : AppStrings.bioTranslateButton,
                  icon: _needsModelDownloadHint
                      ? Icons.download_rounded
                      : Icons.translate_rounded,
                  variant: _needsModelDownloadHint
                      ? PillChipVariant.accent
                      : PillChipVariant.neutral,
                  onTap: _onUserTapTranslate,
                ),
                if (_inlineError != null)
                  Text(
                    _inlineError!,
                    style: AppText.caption(p).copyWith(
                      fontSize: AppFontSizes.label,
                      color: AppColors.accentPink,
                    ),
                  ),
              ],
            ),
          ),

        // Parágrafos com espaçamento de 10 dp
        for (final (i, para) in paragraphs.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          Text(
            para,
            style: AppText.body(p).copyWith(
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w500,
              height: 1.55,
              color: p.textPrimary.withValues(alpha: 0.9),
            ),
          ),
        ],

        // Aviso CC BY-SA traduzido em cinza menor
        if (parsedOriginal.hasCcNotice) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.bioCcNoticePt,
            style: AppText.caption(p).copyWith(
              fontSize: AppFontSizes.label,
              color: p.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
