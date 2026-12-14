import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/logging/problem_log_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../shell/widgets/app_background.dart';

/// Configurações > Sobre: nome do app, versão/build, Registro de problemas e
/// licenças de código aberto.
class AboutSettingsPage extends StatefulWidget {
  const AboutSettingsPage({super.key});

  @override
  State<AboutSettingsPage> createState() => _AboutSettingsPageState();
}

class _AboutSettingsPageState extends State<AboutSettingsPage> {
  PackageInfo? _info;
  int _logCount = 0;
  bool _busy = false;
  StreamSubscription<int>? _logSub;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _info = info);
    }).catchError((_) {});

    _refreshLogCount();
    _logSub = ProblemLogService.instance.countStream.listen((count) {
      if (mounted) setState(() => _logCount = count);
    });
  }

  @override
  void dispose() {
    _logSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshLogCount() async {
    final count = await ProblemLogService.instance.entryCount();
    if (mounted) setState(() => _logCount = count);
  }

  Future<void> _copyReport() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final version = _info == null
          ? '1.0.0 (1)'
          : '${_info!.version} (${_info!.buildNumber})';
      final report = await ProblemLogService.instance.buildReport(
        appVersion: version,
        platformSummary:
            '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      );
      await Clipboard.setData(ClipboardData(text: report));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.problemLogCopied)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearLog() async {
    if (_busy || _logCount == 0) return;
    setState(() => _busy = true);
    try {
      await ProblemLogService.instance.clear();
      if (!mounted) return;
      setState(() => _logCount = 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.problemLogCleared)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final versionText = _info == null
        ? '—'
        : '${AppStrings.aboutVersionPrefix}${_info!.version} (${_info!.buildNumber})';

    return SubpageScaffold(
      title: AppStrings.sectionAbout,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.bgGradientTop,
                        borderRadius: BorderRadius.circular(AppRadii.item),
                        border: Border.all(
                          color: p.accent.withValues(alpha: 0.4),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/icone/icone-app.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.music_note_rounded,
                          color: p.accent,
                          size: AppSizes.iconLg,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.appName, style: AppText.title(p)),
                          const SizedBox(height: 2),
                          Text(versionText, style: AppText.caption(p)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(AppStrings.aboutTagline, style: AppText.body(p)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              AppStrings.problemLogSection,
              style: AppText.sectionLabel(p),
            ),
          ),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bug_report_outlined, color: p.accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        AppStrings.problemLogTitle,
                        style: AppText.itemTitle(p),
                      ),
                    ),
                    Text(
                      AppStrings.problemLogCount(_logCount),
                      style: AppText.caption(p),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(AppStrings.problemLogDesc, style: AppText.caption(p)),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy ? null : _copyReport,
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text(AppStrings.problemLogCopy),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton.icon(
                      onPressed: (_busy || _logCount == 0) ? null : _clearLog,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text(AppStrings.problemLogClear),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            onTap: () => showLicensePage(
              context: context,
              applicationName: AppStrings.appName,
              applicationVersion: _info?.version,
            ),
            child: Row(
              children: [
                Icon(Icons.description_outlined, color: p.accent),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    AppStrings.aboutLicenses,
                    style: AppText.itemTitle(p),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
