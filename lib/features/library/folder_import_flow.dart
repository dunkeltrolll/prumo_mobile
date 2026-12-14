import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../data/scanner/library_scanner.dart';
import '../now_playing/providers/player_providers.dart';

/// Fluxo completo de "Adicionar pasta de música...":
/// 1. Pede permissões de áudio (e imagens/notificações como opcionais).
/// 2. Abre o seletor de pastas nativo do Android.
/// 3. Escaneia recursivamente exibindo progresso em um diálogo.
Future<void> importMusicFolder(BuildContext context, WidgetRef ref) async {
  final granted = await _ensureAudioPermission(context);
  if (!granted || !context.mounted) return;

  String? dirPath;
  try {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: AppStrings.pickFolderTitle,
    );
    if (uri != null) {
      dirPath = _resolveAndroidDirectoryPath(uri);
    }
  } catch (_) {
    if (context.mounted) {
      showPrumoSnack(context, AppStrings.scanError);
    }
    return;
  }

  if (dirPath == null || dirPath.isEmpty || !context.mounted) return;

  final scanner = ref.read(libraryScannerProvider);
  final progressNotifier = ValueNotifier<ScanProgress>(
    const ScanProgress(scanned: 0, total: 0),
  );

  // Exibe diálogo de progresso enquanto o scanner roda.
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _ScanProgressDialog(progress: progressNotifier),
  );

  var totalScanned = 0;
  var hadError = false;
  try {
    await for (final event in scanner.scanDirectory(dirPath)) {
      progressNotifier.value = event;
      totalScanned = event.scanned;
    }
  } catch (_) {
    hadError = true;
  } finally {
    progressNotifier.dispose();
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  if (!context.mounted) return;
  if (hadError) {
    showPrumoSnack(context, AppStrings.scanError);
  } else if (totalScanned == 0) {
    showPrumoSnack(context, AppStrings.scanEmpty);
  } else {
    showPrumoSnack(context, '${AppStrings.scanDonePrefix}$totalScanned');
  }
}

/// Reescaneia todas as pastas cadastradas em Configurações > Biblioteca.
Future<void> rescanAllFolders(BuildContext context, WidgetRef ref) async {
  final granted = await _ensureAudioPermission(context);
  if (!granted || !context.mounted) return;

  final folders = await ref.read(trackRepositoryProvider).getMusicFolders();
  if (!context.mounted) return;
  if (folders.isEmpty) {
    showPrumoSnack(context, AppStrings.foldersEmpty);
    return;
  }

  final scanner = ref.read(libraryScannerProvider);
  final progressNotifier = ValueNotifier<ScanProgress>(
    const ScanProgress(scanned: 0, total: 0),
  );

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => _ScanProgressDialog(progress: progressNotifier),
  );

  var totalScanned = 0;
  try {
    for (final folder in folders) {
      var folderCount = 0;
      await for (final event in scanner.scanDirectory(folder.path)) {
        progressNotifier.value = event;
        folderCount = event.scanned;
      }
      totalScanned += folderCount;
    }
  } finally {
    progressNotifier.dispose();
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  if (context.mounted) {
    showPrumoSnack(
      context,
      '${AppStrings.rescanDonePrefix}${totalScanned == 1 ? '1 faixa' : '$totalScanned faixas'}',
    );
  }
}

/// Converte o URI retornado por `FilePicker.pickDirectory` (ex.:
/// `content://com.android.externalstorage.documents/tree/primary%3AMusic`)
/// em caminho real do sistema de arquivos acessível via `READ_MEDIA_AUDIO`.
String? _resolveAndroidDirectoryPath(Uri uri) {
  if (uri.scheme == 'file') {
    return uri.toFilePath();
  }
  if (uri.scheme != 'content') {
    return uri.path.isEmpty ? null : uri.path;
  }

  final segments = uri.pathSegments;
  if (segments.isEmpty) return null;
  final treeSegment = Uri.decodeComponent(segments.last);
  final colon = treeSegment.indexOf(':');
  if (colon == -1) return null;

  final volume = treeSegment.substring(0, colon);
  final relative = treeSegment.substring(colon + 1);
  final base = volume == 'primary' ? '/storage/emulated/0' : '/storage/$volume';
  return relative.isEmpty ? base : '$base/$relative';
}

Future<bool> _ensureAudioPermission(BuildContext context) async {
  if (!Platform.isAndroid) return true;

  // No Android 13+, READ_MEDIA_AUDIO é Permission.audio; no <=12, Permission.storage.
  final audioStatus = await Permission.audio.status;
  final storageStatus = await Permission.storage.status;
  var hasAudio = audioStatus.isGranted || storageStatus.isGranted;

  if (!hasAudio) {
    final results = await [Permission.audio, Permission.storage].request();
    hasAudio = (results[Permission.audio]?.isGranted ?? false) ||
        (results[Permission.storage]?.isGranted ?? false);
  }

  if (!hasAudio) {
    if (!context.mounted) return false;
    final permanentlyDenied = await Permission.audio.isPermanentlyDenied &&
        await Permission.storage.isPermanentlyDenied;
    if (!context.mounted) return false;

    final retry = await showDialog<bool>(
      context: context,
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
                Text(AppStrings.permissionTitle, style: AppText.title(p)),
                const SizedBox(height: AppSpacing.sm),
                Text(AppStrings.permissionBody, style: AppText.bodySecondary(p)),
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
                      onPressed: () async {
                        if (permanentlyDenied) {
                          await openAppSettings();
                          if (ctx.mounted) Navigator.of(ctx).pop(false);
                        } else {
                          Navigator.of(ctx).pop(true);
                        }
                      },
                      child: Text(
                        permanentlyDenied
                            ? AppStrings.permissionOpenSettings
                            : AppStrings.permissionTryAgain,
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

    if (retry == true && context.mounted) {
      return _ensureAudioPermission(context);
    }
    return false;
  }

  // Permissões opcionais no Android 13+:
  // - READ_MEDIA_IMAGES para fallback cover.jpg/folder.jpg
  // - POST_NOTIFICATIONS para a notificação de mídia
  try {
    if (await Permission.photos.isDenied) {
      await Permission.photos.request();
    }
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  } catch (_) {}

  return true;
}

class _ScanProgressDialog extends StatelessWidget {
  const _ScanProgressDialog({required this.progress});

  final ValueNotifier<ScanProgress> progress;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          color: p.sheetFill,
          child: ValueListenableBuilder<ScanProgress>(
            valueListenable: progress,
            builder: (context, state, _) {
              final subtitle = state.total == 0
                  ? AppStrings.scanningPreparing
                  : '${state.scanned} / ${state.total}';
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.scanningTitle, style: AppText.title(p)),
                  const SizedBox(height: AppSpacing.md),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                    child: LinearProgressIndicator(
                      value: state.fraction,
                      minHeight: 6,
                      backgroundColor: p.chipFill,
                      valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(subtitle, style: AppText.caption(p)),
                      const SizedBox(width: AppSpacing.sm),
                      if (state.currentFile != null)
                        Expanded(
                          child: Text(
                            state.currentFile!,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption(p),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
