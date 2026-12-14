import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/section_label.dart';
import '../../data/lastfm/lastfm_service.dart';
import '../../domain/models/lastfm_settings.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/providers/shell_providers.dart';
import '../shell/widgets/app_background.dart';
import 'providers/settings_providers.dart';

/// Configurações > Last.fm (ver 17-lastfm-config e 18-lastfm-config-2).
class LastfmSettingsPage extends ConsumerStatefulWidget {
  const LastfmSettingsPage({super.key});

  @override
  ConsumerState<LastfmSettingsPage> createState() => _LastfmSettingsPageState();
}

class _LastfmSettingsPageState extends ConsumerState<LastfmSettingsPage> {
  late final TextEditingController _batchCtrl;
  late final TextEditingController _apiKeyCtrl;
  late final TextEditingController _secretCtrl;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(lastfmSettingsProvider);
    _batchCtrl = TextEditingController(text: '${s.loadMoreBatchSize}');
    _apiKeyCtrl = TextEditingController(text: s.apiKey);
    _secretCtrl = TextEditingController();
    _loadSecret();
  }

  Future<void> _loadSecret() async {
    final secret =
        await ref.read(settingsRepositoryProvider).loadLastfmSecret();
    if (mounted && secret.isNotEmpty) {
      _secretCtrl.text = secret;
    }
  }

  @override
  void dispose() {
    _batchCtrl.dispose();
    _apiKeyCtrl.dispose();
    _secretCtrl.dispose();
    super.dispose();
  }

  Future<void> _startConnectFlow() async {
    if (_connecting) return;
    final apiKey = _apiKeyCtrl.text.trim();
    final secret = _secretCtrl.text.trim();
    if (apiKey.isEmpty || secret.isEmpty) {
      showPrumoSnack(context, AppStrings.lastfmMissingCredentials);
      return;
    }

    // Garante que os valores digitados já estejam persistidos no armazenamento seguro.
    ref
        .read(lastfmSettingsProvider.notifier)
        .update((cur) => cur.copyWith(apiKey: apiKey));
    await ref.read(settingsRepositoryProvider).saveLastfmSecret(secret);

    setState(() => _connecting = true);
    final auth = await ref.read(lastfmServiceProvider).startWebAuth();
    if (!mounted) return;
    setState(() => _connecting = false);

    if (auth == null) {
      showPrumoSnack(context, AppStrings.lastfmAuthFailed);
      return;
    }

    await launchUrl(auth.authUri, mode: LaunchMode.externalApplication);
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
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
                Text(AppStrings.lastfmAuthDialogTitle, style: AppText.title(p)),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  AppStrings.lastfmAuthDialogBody,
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
                        AppStrings.lastfmAuthConfirmButton,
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

    if (confirmed != true || !mounted) return;

    setState(() => _connecting = true);
    final ok = await ref.read(lastfmServiceProvider).completeWebAuth(auth.token);
    if (!mounted) return;
    setState(() => _connecting = false);

    showPrumoSnack(
      context,
      ok ? AppStrings.lastfmAuthSuccess : AppStrings.lastfmAuthFailed,
    );
  }

  Future<void> _startImportFlow() async {
    final account = ref.read(lastfmServiceProvider).account;
    if (!account.isConnected) {
      showPrumoSnack(context, AppStrings.lastfmImportConnectFirst);
      return;
    }

    var cancelled = false;
    final progress = ValueNotifier<LastfmImportProgress>(
      const LastfmImportProgress(page: 0, totalPages: 0, matchedTracks: 0),
    );

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (ctx) {
        final p = ctx.palette;
        return PopScope(
          canPop: false,
          child: Dialog(
            backgroundColor: Colors.transparent,
            child: GlassCard(
              color: p.sheetFill,
              child: ValueListenableBuilder<LastfmImportProgress>(
                valueListenable: progress,
                builder: (_, st, _) {
                  final subtitle = st.totalPages > 0
                      ? 'Página ${st.page} / ${st.totalPages} · '
                          '${formatTrackCount(st.matchedTracks)}'
                      : 'Buscando histórico no Last.fm...';
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        AppStrings.lastfmImportDialogTitle,
                        style: AppText.title(p),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                        child: LinearProgressIndicator(
                          value: st.fraction,
                          minHeight: 6,
                          backgroundColor: p.chipFill,
                          valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(subtitle, style: AppText.caption(p)),
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => cancelled = true,
                          child: Text(
                            AppStrings.cancel,
                            style: AppText.button(p.textSecondary),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );

    final result = await ref.read(lastfmServiceProvider).importTopTracks(
          isCancelled: () => cancelled,
          onProgress: (p) => progress.value = p,
        );

    progress.dispose();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    if (result.hadError) {
      showPrumoSnack(context, AppStrings.lastfmImportError);
    } else if (result.cancelled) {
      showPrumoSnack(
        context,
        '${AppStrings.lastfmImportCancelledPrefix}${formatTrackCount(result.matched)}',
      );
    } else {
      showPrumoSnack(
        context,
        '${AppStrings.lastfmImportDonePrefix}${formatTrackCount(result.matched)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = ref.watch(lastfmSettingsProvider);
    final notifier = ref.read(lastfmSettingsProvider.notifier);
    final account = ref.watch(lastfmAccountProvider).asData?.value ??
        const LastfmAccountState();
    final pendingQueue =
        ref.watch(pendingScrobblesCountProvider).asData?.value ?? 0;

    return SubpageScaffold(
      title: AppStrings.sectionLastfm,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          // Aviso discreto quando a sessão expirou
          if (account.sessionExpired) ...[
            GlassCard(
              radius: AppRadii.item,
              blur: false,
              borderColor: p.gold.withValues(alpha: 0.45),
              color: AppColors.playingRowBg,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: AppSizes.iconSm,
                    color: p.gold,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      AppStrings.lastfmReconnectNotice,
                      style: AppText.body(p).copyWith(
                        color: p.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],

          // PERFIL
          const SectionLabel(AppStrings.lastfmProfileSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.lastfmShowProfileTab,
                  value: s.showProfileTab,
                  onChanged: (v) {
                    notifier.update((cur) => cur.copyWith(showProfileTab: v));
                    if (!v &&
                        ref.read(currentTabProvider) == AppTab.profile) {
                      ref
                          .read(currentTabProvider.notifier)
                          .select(AppTab.nowPlaying);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppStrings.lastfmShowProfileDesc,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // CONTA
          const SectionLabel(AppStrings.lastfmAccountSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: account.isConnected
                      ? Text.rich(
                          TextSpan(
                            text: AppStrings.lastfmConnectedAs,
                            style: AppText.bodySecondary(p),
                            children: [
                              TextSpan(
                                text: account.username!,
                                style: AppText.body(p).copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          AppStrings.lastfmNotConnected,
                          style: AppText.body(p),
                        ),
                ),
                const SizedBox(width: AppSpacing.sm),
                if (account.isConnected)
                  PillChip(
                    label: AppStrings.lastfmDisconnect,
                    height: AppSizes.chipHeight + 8,
                    onTap: () async {
                      await ref.read(lastfmServiceProvider).disconnect();
                      if (context.mounted) {
                        showPrumoSnack(
                          context,
                          AppStrings.lastfmDisconnectedToast,
                        );
                      }
                    },
                  )
                else
                  PillChip(
                    label: _connecting ? '...' : AppStrings.lastfmConnect,
                    variant: PillChipVariant.accent,
                    height: AppSizes.chipHeight + 8,
                    onTap: _connecting ? null : _startConnectFlow,
                  ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // SCROBBLE
          const SectionLabel(AppStrings.lastfmScrobbleSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SwitchRow(
                  title: AppStrings.lastfmStopScrobbles,
                  value: s.stopScrobbles,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(stopScrobbles: v)),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppStrings.lastfmStopScrobblesDesc,
                  style: AppText.caption(p),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.lastfmSendOnPlay,
                  value: s.sendScrobbleOnPlay,
                  onChanged: (v) => notifier
                      .update((cur) => cur.copyWith(sendScrobbleOnPlay: v)),
                ),
                Divider(color: p.glassBorder, height: AppSpacing.lg),
                _SwitchRow(
                  title: AppStrings.lastfmPause16h,
                  value: s.pauseAfter16h,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(pauseAfter16h: v)),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  AppStrings.lastfmPause16hDesc,
                  style: AppText.caption(p),
                ),
                if (pendingQueue > 0) ...[
                  Divider(color: p.glassBorder, height: AppSpacing.lg),
                  Text(
                    '${AppStrings.lastfmPendingQueuePrefix}$pendingQueue',
                    style: AppText.caption(p).copyWith(color: p.gold),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // CONTAGEM EXIBIDA
          const SectionLabel(AppStrings.lastfmCountSourceSection),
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
                _RadioRow(
                  label: AppStrings.lastfmCountLocal,
                  selected: s.countSource == PlayCountSource.local,
                  enabled: true,
                  onTap: () => notifier.update(
                    (cur) => cur.copyWith(countSource: PlayCountSource.local),
                  ),
                ),
                Divider(color: p.glassBorder, height: 1),
                _RadioRow(
                  label: AppStrings.lastfmCountImported,
                  selected: s.countSource == PlayCountSource.imported,
                  enabled: true,
                  onTap: () => notifier.update(
                    (cur) =>
                        cur.copyWith(countSource: PlayCountSource.imported),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // TAMANHO DO "CARREGAR MAIS" DO PERFIL
          const SectionLabel(AppStrings.lastfmBatchSizeSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  child: TextField(
                    controller: _batchCtrl,
                    keyboardType: TextInputType.number,
                    style: AppText.body(p),
                    onChanged: (v) {
                      final parsed = int.tryParse(v.trim());
                      if (parsed != null && parsed >= 10 && parsed <= 200) {
                        notifier.update(
                          (cur) => cur.copyWith(loadMoreBatchSize: parsed),
                        );
                      }
                    },
                    onEditingComplete: () {
                      final parsed = int.tryParse(_batchCtrl.text.trim()) ?? 50;
                      final clamped = parsed.clamp(10, 200);
                      _batchCtrl.text = '$clamped';
                      notifier.update(
                        (cur) => cur.copyWith(loadMoreBatchSize: clamped),
                      );
                      FocusScope.of(context).unfocus();
                    },
                    decoration: _inputDecoration(p, '50'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '${AppStrings.lastfmPerBatch} (10–200)',
                  style: AppText.bodySecondary(p),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // IMPORTAR CONTAGENS
          const SectionLabel(AppStrings.lastfmImportSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: PillChip(
                    label: AppStrings.lastfmImportButton,
                    icon: Icons.download_rounded,
                    expand: true,
                    height: AppSizes.pillButtonHeight - 2,
                    onTap: _startImportFlow,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // CHAVE DA API E SEGREDO
          const SectionLabel(AppStrings.lastfmCredentialsSection),
          const SizedBox(height: AppSpacing.sm),
          GlassCard(
            radius: AppRadii.item,
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.lastfmApiKeyLabel,
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _apiKeyCtrl,
                  onChanged: (v) =>
                      notifier.update((cur) => cur.copyWith(apiKey: v.trim())),
                  style: AppText.body(p),
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration:
                      _inputDecoration(p, AppStrings.playbackLastfmKeyHint),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  AppStrings.lastfmApiSecretLabel,
                  style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: _secretCtrl,
                  obscureText: true,
                  onChanged: (v) => ref
                      .read(settingsRepositoryProvider)
                      .saveLastfmSecret(v.trim()),
                  style: AppText.body(p),
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration:
                      _inputDecoration(p, AppStrings.playbackLastfmKeyHint),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  AppStrings.lastfmCredentialsHelp,
                  style: AppText.caption(p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(PrumoPalette p, String hint) =>
      InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: AppText.bodySecondary(p),
        filled: true,
        fillColor: p.glassFill,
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
      );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppText.body(p).copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Switch(
          value: value,
          activeTrackColor: p.accent,
          activeThumbColor: Colors.white,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: AppSizes.iconSm + 2,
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
