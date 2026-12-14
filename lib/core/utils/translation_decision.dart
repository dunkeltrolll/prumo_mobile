import 'package:google_mlkit_translation/google_mlkit_translation.dart';

/// Resultado da decisão de exibir ou não o botão de tradução a partir do
/// código de idioma retornado pelo `LanguageIdentifier` (ou `null` em erro).
class TranslationDecision {
  const TranslationDecision({
    required this.showButton,
    required this.sourceLanguage,
    required this.unsupportedLanguage,
  });

  /// Se deve mostrar o botão "Traduzir para português".
  final bool showButton;

  /// Idioma de origem a usar no ML Kit (`TranslateLanguage.english` como
  /// fallback seguro quando a detecção retornar `und` ou falhar).
  final TranslateLanguage? sourceLanguage;

  /// Verdadeiro apenas quando um idioma específico foi detectado, mas não tem
  /// suporte no ML Kit.
  final bool unsupportedLanguage;
}

/// Regra pura de decisão para tradução de biografias:
/// - `pt` / `pt-*`: texto já está em português -> NÃO mostra o botão.
/// - `und`, vazio ou `null` (erro na detecção): MOSTRA o botão (fallback inglês).
/// - Qualquer outro idioma suportado: MOSTRA o botão com o idioma detectado.
/// - Idioma detectado fora do ML Kit: MOSTRA o botão (ao tocar, avisa que não é suportado).
TranslationDecision decideTranslationAction(String? detectedCode) {
  final normalized = detectedCode?.trim().toLowerCase() ?? '';
  if (normalized == 'pt' || normalized.startsWith('pt-')) {
    return const TranslationDecision(
      showButton: false,
      sourceLanguage: null,
      unsupportedLanguage: false,
    );
  }

  if (normalized.isEmpty || normalized == 'und') {
    return const TranslationDecision(
      showButton: true,
      sourceLanguage: TranslateLanguage.english,
      unsupportedLanguage: false,
    );
  }

  // Extrai o subtag principal (ex.: "en-us" -> "en") para casar com bcpCode.
  final baseCode = normalized.split('-').first;
  for (final lang in TranslateLanguage.values) {
    final bcp = lang.bcpCode.toLowerCase();
    if (bcp == normalized || bcp == baseCode) {
      return TranslationDecision(
        showButton: true,
        sourceLanguage: lang,
        unsupportedLanguage: false,
      );
    }
  }

  return const TranslationDecision(
    showButton: true,
    sourceLanguage: null,
    unsupportedLanguage: true,
  );
}
