import 'package:flutter/foundation.dart';
import 'package:google_mlkit_language_id/google_mlkit_language_id.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../core/utils/text_chunker.dart';
import '../../core/utils/translation_decision.dart';

/// Serviço de detecção de idioma e tradução no aparelho via Google ML Kit.
///
/// Nenhum texto é enviado a servidores externos: tudo roda localmente após o
/// download único do modelo de idioma (~30 MB), sempre com confirmação prévia.
/// Logs de diagnóstico NUNCA incluem o conteúdo do texto.
class TranslationService {
  final _modelManager = OnDeviceTranslatorModelManager();

  /// Identifica o idioma real de [text] e aplica a regra de decisão.
  /// Nunca assume português a partir do idioma pedido ao Last.fm; se a
  /// detecção falhar ou retornar `und`, ainda oferece o botão de tradução.
  Future<TranslationDecision> analyzeTextLanguage(String text) async {
    final sample = text.trim();
    if (sample.isEmpty) {
      return const TranslationDecision(
        showButton: false,
        sourceLanguage: null,
        unsupportedLanguage: false,
      );
    }

    final identifier = LanguageIdentifier(confidenceThreshold: 0.45);
    try {
      final slice = sample.length > 600 ? sample.substring(0, 600) : sample;
      final code = await identifier.identifyLanguage(slice);
      debugPrint(
        '[PrumoTranslate] detect ok: chars=${sample.length}, code=$code',
      );
      return decideTranslationAction(code);
    } catch (e) {
      debugPrint(
        '[PrumoTranslate] detect error: chars=${sample.length}, err=${e.runtimeType}',
      );
      // Mesmo em falha de detecção, oferece o botão com fallback inglês.
      return decideTranslationAction(null);
    } finally {
      try {
        await identifier.close();
      } catch (_) {}
    }
  }

  /// Verifica se os modelos necessários (origem + português) já estão baixados.
  Future<bool> areModelsDownloaded(TranslateLanguage source) async {
    try {
      final srcOk = await _modelManager.isModelDownloaded(source.bcpCode);
      if (!srcOk) return false;
      return await _modelManager
          .isModelDownloaded(TranslateLanguage.portuguese.bcpCode);
    } catch (e) {
      debugPrint(
        '[PrumoTranslate] isModelDownloaded error: src=${source.bcpCode}, err=${e.runtimeType}',
      );
      return false;
    }
  }

  /// Baixa os modelos que faltam (origem e/ou português).
  Future<bool> downloadModels(TranslateLanguage source) async {
    try {
      final srcOk = await _modelManager.isModelDownloaded(source.bcpCode);
      if (!srcOk) {
        debugPrint('[PrumoTranslate] downloading model: ${source.bcpCode}');
        final ok = await _modelManager.downloadModel(
          source.bcpCode,
          isWifiRequired: false,
        );
        if (!ok) return false;
      }
      final ptOk = await _modelManager
          .isModelDownloaded(TranslateLanguage.portuguese.bcpCode);
      if (!ptOk) {
        debugPrint('[PrumoTranslate] downloading model: pt');
        final ok = await _modelManager.downloadModel(
          TranslateLanguage.portuguese.bcpCode,
          isWifiRequired: false,
        );
        if (!ok) return false;
      }
      debugPrint('[PrumoTranslate] models ready: ${source.bcpCode}->pt');
      return true;
    } catch (e) {
      debugPrint(
        '[PrumoTranslate] downloadModels error: src=${source.bcpCode}, err=${e.runtimeType}',
      );
      return false;
    }
  }

  /// Traduz [text] bloco a bloco (preservando parágrafos) para português.
  /// Retorna `null` se for cancelado no meio ou se ocorrer erro.
  Future<String?> translateToPortuguese(
    String text, {
    required TranslateLanguage source,
    required bool Function() isCancelled,
    required void Function(int done, int total) onProgress,
  }) async {
    final chunks = splitTextIntoChunks(text);
    if (chunks.isEmpty) return null;

    debugPrint(
      '[PrumoTranslate] start: src=${source.bcpCode}, chunks=${chunks.length}',
    );
    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: TranslateLanguage.portuguese,
    );

    try {
      final translatedParts = <String>[];
      onProgress(0, chunks.length);

      for (var i = 0; i < chunks.length; i++) {
        if (isCancelled()) return null;
        final translated = await translator.translateText(chunks[i]);
        if (isCancelled()) return null;
        translatedParts.add(translated.trim());
        onProgress(i + 1, chunks.length);
      }

      debugPrint('[PrumoTranslate] done: chunks=${chunks.length}');
      return translatedParts.join('\n\n');
    } catch (e) {
      debugPrint(
        '[PrumoTranslate] translate error: src=${source.bcpCode}, err=${e.runtimeType}',
      );
      return null;
    } finally {
      try {
        await translator.close();
      } catch (_) {}
    }
  }

  /// Traduz uma lista de versos (preservando a ordem linha a linha) para português,
  /// usando uma única instância de `OnDeviceTranslator` para máxima velocidade.
  Future<List<String>?> translateLinesToPortuguese(
    List<String> lines, {
    required TranslateLanguage source,
    required bool Function() isCancelled,
  }) async {
    if (lines.isEmpty) return const [];
    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: TranslateLanguage.portuguese,
    );
    try {
      final out = <String>[];
      for (final raw in lines) {
        if (isCancelled()) return null;
        final trimmed = raw.trim();
        if (trimmed.isEmpty) {
          out.add('');
          continue;
        }
        final t = await translator.translateText(trimmed);
        if (isCancelled()) return null;
        out.add(t.trim());
      }
      return out;
    } catch (_) {
      return null;
    } finally {
      try {
        await translator.close();
      } catch (_) {}
    }
  }
}
