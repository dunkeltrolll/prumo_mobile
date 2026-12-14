import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/logging/problem_log_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/playback_rules.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../data/backup/app_restore_controller.dart';
import '../../data/backup/backup_service.dart';
import '../../data/platform/backup_channel.dart';
import '../../domain/models/equalizer_settings.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';
import 'providers/settings_providers.dart';

/// Configurações > Avançado (23-config-avancado-1.png e 23-config-avancado-2.png):
/// Equalizador de 10 bandas, Cache de imagens e Idioma.
class AdvancedSettingsPage extends ConsumerStatefulWidget {
  const AdvancedSettingsPage({super.key});

  @override
  ConsumerState<AdvancedSettingsPage> createState() =>
      _AdvancedSettingsPageState();
}

class _AdvancedSettingsPageState extends ConsumerState<AdvancedSettingsPage> {
  int? _cacheBytes;
  bool _clearing = false;
  bool _backupBusy = false;
  DateTime? _lastBackupAt;
  DateTime? _reminderDismissedAt;
  int _libraryTrackCount = 0;

  @override
  void initState() {
    super.initState();
    _refreshCacheSize();
    _refreshBackupInfo();
  }

  Future<void> _refreshBackupInfo() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final db = ref.read(appDatabaseProvider);
      final row = await db.customSelect('SELECT COUNT(*) AS c FROM tracks').getSingle();
      final count = row.read<int>('c');
      if (!mounted) return;
      setState(() {
        _lastBackupAt = BackupService.loadLastBackupAt(prefs);
        _reminderDismissedAt = BackupService.loadReminderDismissedAt(prefs);
        _libraryTrackCount = count;
      });
    } catch (_) {}
  }

  Future<void> _dismissReminder() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await BackupService.dismissReminder(prefs);
    if (mounted) {
      setState(() => _reminderDismissedAt = DateTime.now());
    }
  }

  void _showBlockingProgress(String title, String body) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(title),
          content: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(body)),
            ],
          ),
        ),
      ),
    );
  }

  void _closeDialogIfOpen() {
    if (!mounted) return;
    final nav = Navigator.of(context, rootNavigator: false);
    if (nav.canPop()) nav.pop();
  }

  Future<void> _showResultDialog({
    required String title,
    required String body,
  }) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportBackup() async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    File? tempZip;
    var progressOpen = false;
    try {
      _showBlockingProgress(
        AppStrings.backupExportingTitle,
        AppStrings.backupExportingBody,
      );
      progressOpen = true;

      final db = ref.read(appDatabaseProvider);
      final prefs = ref.read(sharedPreferencesProvider);
      final tempDir = await getTemporaryDirectory();
      final info = await PackageInfo.fromPlatform().catchError(
        (_) => PackageInfo(
          appName: AppStrings.appName,
          packageName: 'com.prumo.prumo_mobile',
          version: '1.0.0',
          buildNumber: '1',
        ),
      );
      final appVersion = '${info.version} (${info.buildNumber})';

      final exported = await BackupService.createBackupArchive(
        db: db,
        prefs: prefs,
        workingDir: tempDir,
        appVersion: appVersion,
      );
      tempZip = exported.zipFile;

      // Fecha o diálogo de geração antes de abrir o seletor SAF do Android.
      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }

      final suggestedName = BackupService.buildBackupFileName(
        exported.manifest.exportedAt,
      );
      final savedBytes = await BackupChannel.exportWithSaf(
        tempPath: exported.zipFile.path,
        suggestedName: suggestedName,
      );

      if (savedBytes == null) {
        // Usuário cancelou no seletor SAF.
        return;
      }

      final now = DateTime.now();
      await BackupService.saveLastBackupAt(prefs, now);
      if (mounted) {
        setState(() => _lastBackupAt = now);
      }

      final sizeText = PlaybackRules.formatBytesPtBr(savedBytes);
      await _showResultDialog(
        title: AppStrings.backupSavedTitle,
        body: 'Arquivo salvo com sucesso ($sizeText).\n\n'
            '${exported.manifest.trackCount} faixas, '
            '${exported.manifest.playlistCount} playlists e '
            '${exported.manifest.favoriteCount} favoritos.',
      );
    } on BackupException catch (e) {
      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }
      await _showResultDialog(
        title: AppStrings.backupErrorTitle,
        body: e.userMessage,
      );
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'backup_export',
        error: e,
        stackTrace: st,
        context: 'Erro ao salvar backup pelo seletor',
      );
      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }
      await _showResultDialog(
        title: AppStrings.backupErrorTitle,
        body: 'Não foi possível salvar o arquivo de backup.',
      );
    } finally {
      if (progressOpen) _closeDialogIfOpen();
      try {
        if (tempZip != null && await tempZip.exists()) {
          await tempZip.delete();
        }
      } catch (_) {}
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _restoreBackup() async {
    if (_backupBusy) return;
    setState(() => _backupBusy = true);
    File? pickedTempFile;
    InspectedBackup? inspected;
    var progressOpen = false;
    try {
      final tempDir = await getTemporaryDirectory();
      final destPath = path.join(
        tempDir.path,
        'prumo_import_${DateTime.now().millisecondsSinceEpoch}.prumobackup',
      );

      final pickedPath = await BackupChannel.pickBackupWithSaf(
        destTempPath: destPath,
      );
      if (pickedPath == null) return;
      pickedTempFile = File(pickedPath);

      if (!mounted) return;
      _showBlockingProgress(
        AppStrings.backupValidatingTitle,
        AppStrings.backupValidatingBody,
      );
      progressOpen = true;

      final db = ref.read(appDatabaseProvider);
      inspected = await BackupService.inspectBackupArchive(
        zipFile: pickedTempFile,
        workingDir: tempDir,
        appSchemaVersion: db.schemaVersion,
      );

      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }
      if (!mounted) return;

      final m = inspected.manifest;
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text(AppStrings.backupConfirmTitle),
          content: Text(
            '${m.trackCount} faixas, ${m.playlistCount} playlists, '
            '${m.favoriteCount} favoritos\n'
            'Backup de ${_formatDatePtBr(m.exportedAt)}\n\n'
            '${AppStrings.backupConfirmWarning}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text(AppStrings.backupConfirmAction),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      _showBlockingProgress(
        AppStrings.backupRestoringTitle,
        AppStrings.backupRestoringBody,
      );
      progressOpen = true;

      final restoreController = ref.read(appRestoreControllerProvider);
      await restoreController.restoreFromInspected(inspected);
      // Em caso de sucesso, o PrumoAppHost troca a geração do ProviderScope e
      // recarrega a árvore inteira (o aviso pós-restauração aparece no AppShell).
      progressOpen = false;
    } on BackupException catch (e) {
      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }
      await _showResultDialog(
        title: AppStrings.backupErrorTitle,
        body: e.userMessage,
      );
    } catch (e, st) {
      ProblemLogService.instance.record(
        source: 'backup_restore',
        error: e,
        stackTrace: st,
        context: 'Erro inesperado na restauração',
      );
      if (progressOpen) {
        _closeDialogIfOpen();
        progressOpen = false;
      }
      await _showResultDialog(
        title: AppStrings.backupErrorTitle,
        body: 'Não foi possível restaurar o backup. '
            'Seus dados anteriores foram preservados.',
      );
    } finally {
      if (progressOpen) _closeDialogIfOpen();
      await inspected?.dispose();
      try {
        if (pickedTempFile != null && await pickedTempFile.exists()) {
          await pickedTempFile.delete();
        }
      } catch (_) {}
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  static String _formatDatePtBr(DateTime date) {
    final d = date.toLocal();
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString().padLeft(4, '0');
    return '$dd/$mm/$yyyy';
  }

  Future<void> _refreshCacheSize() async {
    try {
      final dir = await getTemporaryDirectory();
      final total = await _dirSize(dir);
      if (mounted) setState(() => _cacheBytes = total);
    } catch (_) {
      if (mounted) setState(() => _cacheBytes = 0);
    }
  }

  Future<int> _dirSize(Directory dir) async {
    if (!await dir.exists()) return 0;
    var sum = 0;
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          sum += await entity.length();
        } catch (_) {}
      }
    }
    return sum;
  }

  Future<void> _clearCache() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    try {
      // Limpa apenas a pasta temporária do SO e o cache em memória do Flutter.
      // As capas extraídas das faixas ficam em ApplicationSupportDirectory/covers
      // e nunca são apagadas aqui, assim como banco, biografias, letras e traduções.
      final tempDir = await getTemporaryDirectory();
      if (await tempDir.exists()) {
        await for (final entity in tempDir.list(followLinks: false)) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {}
        }
      }
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      await _refreshCacheSize();
      if (mounted) {
        showPrumoSnack(context, AppStrings.advancedCacheCleared);
      }
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  void _applyEqUpdate(EqualizerSettings Function(EqualizerSettings) change) {
    ref.read(equalizerSettingsProvider.notifier).update(change);
    unawaited(ref.read(playerServiceProvider).refreshAudioEffects());
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final eq = ref.watch(equalizerSettingsProvider);
    final eqStatus = ref.watch(equalizerStatusProvider).asData?.value;
    final sizeLabel = _cacheBytes == null
        ? '...'
        : PlaybackRules.formatBytesPtBr(_cacheBytes!);

    final preAmpVal = eq.preAmpDb == 0
        ? '0'
        : eq.preAmpDb.toStringAsFixed(1).replaceAll('.0', '').replaceAll('.', ',');

    return SubpageScaffold(
      title: AppStrings.sectionAdvanced,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          // EQUALIZADOR DE 10 BANDAS (23-config-avancado-1.png)
          const SectionLabel(AppStrings.advancedEqSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.advancedEqEnable,
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Switch(
                      value: eq.enabled,
                      activeTrackColor: p.accent,
                      activeThumbColor: Colors.white,
                      onChanged: (v) =>
                          _applyEqUpdate((cur) => cur.copyWith(enabled: v)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          AppStrings.advancedEqPreset,
                          style: AppText.caption(p),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: p.chipFill,
                            borderRadius: BorderRadius.circular(AppRadii.small),
                            border: Border.all(color: p.glassBorder),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _validPresetId(eq.presetId),
                              isDense: true,
                              dropdownColor: p.solidBackground,
                              style: AppText.body(p).copyWith(
                                fontSize: AppFontSizes.caption + 0.5,
                                fontWeight: FontWeight.w700,
                              ),
                              iconEnabledColor: p.textSecondary,
                              items: [
                                for (final preset in EqualizerSettings.presets)
                                  DropdownMenuItem<String>(
                                    value: preset.id,
                                    child: Text(preset.label),
                                  ),
                                const DropdownMenuItem<String>(
                                  value: EqualizerSettings.presetCustomId,
                                  child: Text(AppStrings.advancedEqCustomPreset),
                                ),
                              ],
                              onChanged: (id) {
                                if (id == null) return;
                                if (id == EqualizerSettings.presetCustomId) {
                                  _applyEqUpdate(
                                    (cur) => cur.copyWith(presetId: id),
                                  );
                                  return;
                                }
                                final preset = EqualizerSettings.presets
                                    .firstWhere((e) => e.id == id);
                                _applyEqUpdate(
                                  (cur) => cur.copyWith(
                                    presetId: preset.id,
                                    bandsDb: preset.bandsDb,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${AppStrings.advancedEqPreAmpPrefix}$preAmpVal${AppStrings.advancedEqPreAmpSuffix}',
                      style: AppText.caption(p).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // 10 sliders verticais compactos (31 Hz .. 16 kHz; ±12 dB)
                Opacity(
                  opacity: eq.enabled ? 1.0 : 0.45,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: p.glassFill,
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      border: Border.all(color: p.glassBorder),
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < 10; i++)
                          Expanded(
                            child: _EqBandSlider(
                              label: EqualizerSettings.frequencyLabels[i],
                              valueDb: eq.bandsDb[i],
                              onChanged: (val) {
                                final next = List<double>.of(eq.bandsDb);
                                next[i] = val;
                                _applyEqUpdate(
                                  (cur) => cur.copyWith(
                                    presetId: EqualizerSettings.presetCustomId,
                                    bandsDb: next,
                                  ),
                                );
                              },
                              onDoubleTap: () {
                                final next = List<double>.of(eq.bandsDb);
                                next[i] = 0.0;
                                _applyEqUpdate(
                                  (cur) => cur.copyWith(
                                    presetId: EqualizerSettings.presetCustomId,
                                    bandsDb: next,
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(AppStrings.advancedEqDesc, style: AppText.caption(p)),
                if (eqStatus != null && eqStatus.isFallbackLimited) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${AppStrings.advancedEqLimitedPrefix}${eqStatus.bandCount}${AppStrings.advancedEqLimitedSuffix}',
                    style: AppText.caption(p).copyWith(color: p.gold),
                  ),
                ] else if (eqStatus != null && eqStatus.isUnavailable) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.advancedEqUnavailable,
                    style: AppText.caption(p).copyWith(color: p.gold),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // BOOST DE SOM (acima do limite padrão com limiter nativo)
          const SectionLabel('BOOST DE SOM'),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.volume_up_rounded, color: p.gold, size: 22),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Amplificar volume',
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      eq.volumeBoostPercent == 0
                          ? 'Desligado'
                          : '+${eq.volumeBoostPercent}% (+${eq.volumeBoostDb.toStringAsFixed(1)} dB)',
                      style: AppText.caption(p).copyWith(
                        color: eq.volumeBoostPercent > 0
                            ? p.gold
                            : p.textSecondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: eq.volumeBoostDb.clamp(0.0, EqualizerSettings.maxBoostDb),
                  min: 0.0,
                  max: EqualizerSettings.maxBoostDb,
                  divisions: 24,
                  activeColor: p.gold,
                  onChanged: (v) {
                    _applyEqUpdate((cur) => cur.copyWith(volumeBoostDb: v));
                  },
                ),
                Text(
                  'Aumenta o volume além do limite padrão do aparelho com limiter '
                  'nativo contra distorção. Use com cuidado em fones de ouvido.',
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // BACKUP E RESTAURAÇÃO
          const SectionLabel(AppStrings.backupSection),
          const SizedBox(height: AppSpacing.sm),
          if (BackupService.shouldShowBackupReminder(
            lastBackupAt: _lastBackupAt,
            dismissedAt: _reminderDismissedAt,
            trackCount: _libraryTrackCount,
          )) ...[
            GlassCard(
              radius: AppRadii.item,
              blur: false,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.backup_outlined, color: p.gold, size: 22),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.backupReminderTitle,
                          style: AppText.body(p).copyWith(
                            fontWeight: FontWeight.w700,
                            color: p.gold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.backupReminderBody,
                          style: AppText.caption(p),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: _dismissReminder,
                    child: const Text(AppStrings.backupReminderDismiss),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.backupLastPrefix}'
                  '${_lastBackupAt == null ? AppStrings.backupNever : _formatDatePtBr(_lastBackupAt!)}',
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(AppStrings.backupPrivacyNote, style: AppText.caption(p)),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _backupBusy ? null : _exportBackup,
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: const Text(AppStrings.backupExportButton),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _backupBusy ? null : _restoreBackup,
                        icon: const Icon(Icons.restore_rounded, size: 18),
                        label: const Text(AppStrings.backupRestoreButton),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // CACHE DE IMAGENS
          const SectionLabel(AppStrings.advancedCacheSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${AppStrings.advancedCacheOccupied}$sizeLabel',
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    PillChip(
                      label: AppStrings.advancedCacheClear,
                      icon: Icons.cleaning_services_rounded,
                      variant: PillChipVariant.accent,
                      onTap: _clearing ? null : _clearCache,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(AppStrings.advancedCacheNote, style: AppText.caption(p)),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // IDIOMA
          const SectionLabel(AppStrings.advancedLanguageSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.advancedLangPtBr,
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const PillChip(
                      label: AppStrings.advancedLangCurrent,
                      variant: PillChipVariant.accent,
                    ),
                  ],
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.advancedLangEn,
                        style: AppText.body(p).copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                    ),
                    const PillChip(label: AppStrings.comingSoon),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _validPresetId(String id) {
    if (id == EqualizerSettings.presetCustomId) return id;
    for (final p in EqualizerSettings.presets) {
      if (p.id == id) return id;
    }
    return EqualizerSettings.presetFlatId;
  }
}

class _EqBandSlider extends StatelessWidget {
  const _EqBandSlider({
    required this.label,
    required this.valueDb,
    required this.onChanged,
    required this.onDoubleTap,
  });

  final String label;
  final double valueDb;
  final ValueChanged<double> onChanged;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final rounded = valueDb.round();
    final valueText = rounded > 0 ? '+$rounded' : '$rounded';

    return GestureDetector(
      onDoubleTap: onDoubleTap,
      behavior: HitTestBehavior.translucent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            valueText,
            style: AppText.caption(p).copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: rounded == 0 ? p.textSecondary : p.accentSoft,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 132,
            child: RotatedBox(
              quarterTurns: 3,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  activeTrackColor: p.accent,
                  inactiveTrackColor: p.chipFill,
                  thumbColor: p.accent,
                  overlayColor: p.accent.withValues(alpha: 0.18),
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 12,
                  ),
                ),
                child: Slider(
                  value: valueDb.clamp(
                    EqualizerSettings.minDb,
                    EqualizerSettings.maxDb,
                  ),
                  min: EqualizerSettings.minDb,
                  max: EqualizerSettings.maxDb,
                  divisions: 24,
                  onChanged: (v) => onChanged(v.roundToDouble()),
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppText.caption(p).copyWith(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
