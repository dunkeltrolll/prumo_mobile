import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../data/online/download_service.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';
import 'providers/settings_providers.dart';

/// Configurações > Downloader (`21-downloader-config.png` adaptada ao Android).
///
/// Sem Soulseek/slskd, sem `yt-dlp` e sem conversão de formato.
class DownloaderSettingsPage extends ConsumerStatefulWidget {
  const DownloaderSettingsPage({super.key});

  @override
  ConsumerState<DownloaderSettingsPage> createState() =>
      _DownloaderSettingsPageState();
}

class _DownloaderSettingsPageState
    extends ConsumerState<DownloaderSettingsPage> {
  final _linkCtrl = TextEditingController();
  bool _addingLink = false;

  @override
  void dispose() {
    _linkCtrl.dispose();
    super.dispose();
  }

  Future<void> _addLink() async {
    final text = _linkCtrl.text.trim();
    if (text.isEmpty || _addingLink) return;
    setState(() => _addingLink = true);
    try {
      final err =
          await ref.read(downloadServiceProvider).enqueueFromLink(text);
      if (!mounted) return;
      if (err != null) {
        showPrumoSnack(context, err);
      } else {
        _linkCtrl.clear();
        showPrumoSnack(context, AppStrings.downloaderAddedToast);
      }
    } finally {
      if (mounted) setState(() => _addingLink = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final playback = ref.watch(playbackSettingsProvider);
    final playbackNotifier = ref.read(playbackSettingsProvider.notifier);
    final queueAsync = ref.watch(downloadQueueProvider);

    return SubpageScaffold(
      title: AppStrings.sectionDownloader,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          const SectionLabel(AppStrings.downloaderHeader),
          const SizedBox(height: AppSpacing.sm),

          // Pasta dos downloads + Baixar só no Wi-Fi + Formato
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.downloaderFolderLabel, style: AppText.caption(p)),
                const SizedBox(height: AppSpacing.xxs),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: p.chipFill,
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    border: Border.all(color: p.glassBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.folder_rounded,
                        size: AppSizes.iconSm,
                        color: p.accentSoft,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          AppStrings.downloaderFolderValue,
                          style: AppText.body(p).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(color: p.glassBorder, height: AppSpacing.lg),

                // Baixar só no Wi-Fi (padrão ligado)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.playbackDownloadWifiOnlyTitle,
                        style: AppText.body(p).copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Switch(
                      value: playback.downloadWifiOnly,
                      activeTrackColor: p.accent,
                      activeThumbColor: Colors.white,
                      onChanged: (v) {
                        playbackNotifier.update(
                          (cur) => cur.copyWith(downloadWifiOnly: v),
                        );
                        if (!v) {
                          unawaited(
                            ref
                                .read(downloadServiceProvider)
                                .resumePendingIfAllowed(),
                          );
                        }
                      },
                    ),
                  ],
                ),

                Divider(color: p.glassBorder, height: AppSpacing.lg),

                // Formato do áudio (somente Original no Android)
                Text(
                  AppStrings.downloaderFormatLabel,
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                _FormatRow(
                  label: AppStrings.downloaderFormatOriginal,
                  selected: true,
                  enabled: true,
                ),
                const _FormatRow(label: 'FLAC', selected: false, enabled: false),
                const _FormatRow(label: 'WAV', selected: false, enabled: false),
                const _FormatRow(label: 'MP3', selected: false, enabled: false),
                const SizedBox(height: AppSpacing.xs),
                Text(AppStrings.downloaderFormatNote, style: AppText.caption(p)),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Campo para colar link + Adicionar à fila
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _linkCtrl,
                  style: AppText.body(p),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => unawaited(_addLink()),
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: p.chipFill,
                    hintText: AppStrings.downloaderLinkHint,
                    hintStyle: AppText.bodySecondary(p),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      borderSide: BorderSide(color: p.glassBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      borderSide: BorderSide(color: p.accent),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: Alignment.centerRight,
                  child: PillChip(
                    label: _addingLink ? '...' : AppStrings.downloaderAddQueue,
                    icon: _addingLink ? null : Icons.download_rounded,
                    variant: PillChipVariant.accent,
                    height: AppSizes.pillButtonHeight - 4,
                    onTap: _addingLink ? null : () => unawaited(_addLink()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Fila de downloads
          queueAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => const SizedBox.shrink(),
            data: (items) {
              final hasClearable = items.any(
                (i) =>
                    i.status == DownloadStatus.completed ||
                    i.status == DownloadStatus.cancelled,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: SectionLabel(AppStrings.queueTitle),
                      ),
                      if (hasClearable)
                        TextButton(
                          onPressed: () => unawaited(
                            ref.read(downloadServiceProvider).clearCompleted(),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: p.accentSoft,
                            visualDensity: VisualDensity.compact,
                          ),
                          child: const Text(AppStrings.downloaderClearDone),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (items.isEmpty)
                    GlassCard(
                      radius: AppRadii.item,
                      blur: false,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        AppStrings.downloaderQueueEmpty,
                        style: AppText.caption(p),
                      ),
                    )
                  else
                    GlassCard(
                      radius: AppRadii.item,
                      blur: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final (i, item) in items.indexed) ...[
                            if (i > 0) Divider(color: p.glassBorder, height: 1),
                            _DownloadItemTile(item: item),
                          ],
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FormatRow extends StatelessWidget {
  const _FormatRow({
    required this.label,
    required this.selected,
    required this.enabled,
  });

  final String label;
  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            size: 18,
            color: selected
                ? p.accent
                : (enabled ? p.textSecondary : p.textTertiary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppText.body(p).copyWith(
                color: enabled ? p.textPrimary : p.textTertiary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (!enabled)
            const PillChip(label: AppStrings.downloaderUnavailableAndroid),
        ],
      ),
    );
  }
}

class _DownloadItemTile extends ConsumerWidget {
  const _DownloadItemTile({required this.item});

  final DownloadQueueItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final statusLabel = switch (item.status) {
      DownloadStatus.queued => AppStrings.downloaderStatusQueued,
      DownloadStatus.downloading =>
        '${AppStrings.downloaderStatusDownloading} ${(item.progress * 100).round()}%',
      DownloadStatus.completed => AppStrings.downloaderStatusCompleted,
      DownloadStatus.waitingWifi => AppStrings.downloaderStatusWaitingWifi,
      DownloadStatus.cancelled => AppStrings.downloaderStatusCancelled,
      _ => item.errorMessage ?? AppStrings.downloaderStatusFailed,
    };

    final statusColor = switch (item.status) {
      DownloadStatus.completed => p.accentSoft,
      DownloadStatus.failed || DownloadStatus.waitingWifi => p.gold,
      _ => p.textSecondary,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(p).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.artist} · $statusLabel',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption(p).copyWith(color: statusColor),
                    ),
                  ],
                ),
              ),
              if (item.canRetry)
                IconButton(
                  tooltip: AppStrings.downloaderRetry,
                  icon: Icon(Icons.refresh_rounded, color: p.accent),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => unawaited(
                    ref.read(downloadServiceProvider).retryItem(item.id),
                  ),
                ),
              if (item.canCancel)
                IconButton(
                  tooltip: AppStrings.cancel,
                  icon: Icon(Icons.close_rounded, color: p.textSecondary),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => unawaited(
                    ref.read(downloadServiceProvider).cancelItem(item.id),
                  ),
                ),
            ],
          ),
          if (item.status == DownloadStatus.downloading) ...[
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: item.progress > 0 ? item.progress : null,
                minHeight: 4,
                backgroundColor: p.chipFill,
                valueColor: AlwaysStoppedAnimation<Color>(p.accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
