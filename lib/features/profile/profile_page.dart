import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/lastfm_settings.dart';
import '../../domain/models/profile_models.dart';
import '../biography/biography_page.dart';
import '../library/album_page.dart';
import '../now_playing/providers/player_providers.dart';
import '../settings/lastfm_settings_page.dart';
import '../settings/providers/settings_providers.dart';
import '../shell/providers/shell_providers.dart';
import 'providers/profile_providers.dart';
import 'retrospective_page.dart';

/// Aba Perfil (16-perfil.png adaptada para retrato, 100% local na Parte 1).
/// Só dispara as consultas SQL quando a aba Perfil está visível.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  ProfilePeriod _period = ProfilePeriod.month;

  @override
  Widget build(BuildContext context) {
    final isVisible =
        ref.watch(currentTabProvider.select((i) => i == AppTab.profile));
    if (!isVisible) return const SizedBox.shrink();

    final summaryAsync = ref.watch(profileSummaryProvider);
    final monthsAsync = ref.watch(profileLast12MonthsProvider);
    final favoritesAsync = ref.watch(profilePeriodFavoritesProvider(_period));
    final account =
        ref.watch(lastfmAccountProvider).asData?.value ?? const LastfmAccountState();

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      children: [
        // Aviso discreto quando a sessão do Last.fm expirou (sem pop-ups).
        if (account.sessionExpired) ...[
          _ReconnectBanner(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LastfmSettingsPage(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // 1. Cabeçalho do Perfil
        _ProfileHeaderCard(
          summary: summaryAsync.asData?.value ?? const ProfileSummary(),
          account: account,
        ),
        const SizedBox(height: AppSpacing.md),

        // 2. Gráfico "SUA ESCUTA · ÚLTIMOS 12 MESES"
        _ListeningChartCard(
          months: monthsAsync.asData?.value ?? const [],
          isLoading: monthsAsync.isLoading && !monthsAsync.hasValue,
        ),
        const SizedBox(height: AppSpacing.md),

        // 3. "SEUS FAVORITOS" + seletor de período + carrosséis Top 10
        _FavoritesSection(
          period: _period,
          onPeriodChanged: (p) => setState(() => _period = p),
          favoritesAsync: favoritesAsync,
        ),
        const SizedBox(height: AppSpacing.md),

        // 4. "ÚLTIMAS FAIXAS" paginadas
        const _RecentPlaysCard(),
      ],
    );
  }
}

class _ReconnectBanner extends StatelessWidget {
  const _ReconnectBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassCard(
      radius: AppRadii.item,
      blur: false,
      borderColor: p.gold.withValues(alpha: 0.45),
      color: AppColors.playingRowBg,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: AppSizes.iconSm, color: p.gold),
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
          Icon(Icons.chevron_right_rounded, size: AppSizes.iconSm, color: p.gold),
        ],
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({
    required this.summary,
    required this.account,
  });

  final ProfileSummary summary;
  final LastfmAccountState account;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final displayName = account.isConnected
        ? account.username!
        : AppStrings.profileDefaultName;
    final initial = displayName.trim().isNotEmpty
        ? displayName.trim().substring(0, 1).toUpperCase()
        : 'M';

    final subtitle = summary.hasPlays
        ? 'Escuta música desde ${monthNamePtBr(summary.firstPlayedAt!.month)} '
            'de ${summary.firstPlayedAt!.year}: uma média de '
            '${formatIntPtBr(summary.avgPerDay)} faixas por dia, de '
            '${formatIntPtBr(summary.distinctArtists)} artistas diferentes.'
        : AppStrings.profileNoPlaysYet;

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar redondo (~88 dp) com anel degradê dourado -> lilás.
              _ProfileAvatar(
                initial: initial,
                avatarUrl: account.isConnected ? account.avatarUrl : null,
                size: 84,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.headline(p).copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: AppText.caption(p).copyWith(height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Chips de números com ponto de milhar pt-BR
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              _NumberChip(
                value: formatIntPtBr(summary.totalPlays),
                label: AppStrings.profileScrobbles,
              ),
              _NumberChip(
                value: formatIntPtBr(summary.distinctArtists),
                label: AppStrings.profileArtists,
              ),
              _NumberChip(
                value: formatIntPtBr(summary.distinctAlbums),
                label: AppStrings.profileAlbums,
              ),
              _NumberChip(
                value: formatIntPtBr(summary.distinctTracks),
                label: AppStrings.profileTracks,
              ),
              PillChip(label: formatLikeCount(summary.likesCount)),
              _NumberChip(
                value: formatIntPtBr(summary.avgPerDay),
                label: AppStrings.profilePerDay,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Botões: Retrospectiva (dourado) + Abrir no Last.fm / Conectar ao Last.fm
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              PillChip(
                label: AppStrings.profileRetrospective,
                icon: Icons.auto_awesome_rounded,
                variant: PillChipVariant.gold,
                height: AppSizes.pillButtonHeight - 4,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RetrospectivePage(),
                  ),
                ),
              ),
              if (account.isConnected)
                PillChip(
                  label: AppStrings.profileOpenLastfm,
                  variant: PillChipVariant.accent,
                  height: AppSizes.pillButtonHeight - 4,
                  onTap: () {
                    final uri = Uri.https(
                      'www.last.fm',
                      '/user/${Uri.encodeComponent(account.username!)}',
                    );
                    launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                )
              else
                PillChip(
                  label: AppStrings.profileConnectLastfm,
                  icon: Icons.link_rounded,
                  variant: PillChipVariant.accent,
                  height: AppSizes.pillButtonHeight - 4,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LastfmSettingsPage(),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NumberChip extends StatelessWidget {
  const _NumberChip({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: AppSizes.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: ShapeDecoration(
        color: p.chipFill,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: AppText.chip(p.textPrimary)),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppText.caption(p).copyWith(fontSize: AppFontSizes.chip),
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.initial,
    required this.size,
    this.avatarUrl,
  });

  final String initial;
  final double size;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fallback = Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.accentSoft, p.accent],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppText.headline(p).copyWith(
          fontSize: size * 0.42,
          color: AppColors.onGold,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.gold, p.accent],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: p.solidBackground,
        ),
        child: ClipOval(
          child: (avatarUrl != null && avatarUrl!.isNotEmpty)
              ? Image.network(
                  avatarUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback,
                  loadingBuilder: (_, child, progress) =>
                      progress == null ? child : fallback,
                )
              : fallback,
        ),
      ),
    );
  }
}

/// Gráfico "SUA ESCUTA · ÚLTIMOS 12 MESES" (16-perfil.png).
class _ListeningChartCard extends StatelessWidget {
  const _ListeningChartCard({
    required this.months,
    required this.isLoading,
  });

  final List<MonthlyPlays> months;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final maxCount = months.fold<int>(0, (m, e) => e.count > m ? e.count : m);

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(AppStrings.profileListeningChartTitle),
          const SizedBox(height: AppSpacing.md),
          if (isLoading)
            const SizedBox(
              height: 110,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (maxCount == 0)
            const EmptyState(
              message: AppStrings.profileNoPlaysYet,
              mascotSize: AppSizes.mascotSmall,
            )
          else
            RepaintBoundary(
              child: SizedBox(
                height: 132,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final m in months)
                      Expanded(
                        child: _MonthBar(
                          month: m,
                          maxCount: maxCount,
                          accent: p.accent,
                          gold: p.gold,
                          textPrimary: p.textPrimary,
                          textSecondary: p.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.month,
    required this.maxCount,
    required this.accent,
    required this.gold,
    required this.textPrimary,
    required this.textSecondary,
  });

  final MonthlyPlays month;
  final int maxCount;
  final Color accent;
  final Color gold;
  final Color textPrimary;
  final Color textSecondary;

  @override
  Widget build(BuildContext context) {
    final ratio = maxCount > 0 ? month.count / maxCount : 0.0;
    final barHeight = month.count == 0 ? 3.0 : (ratio * 84).clamp(6.0, 84.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (month.isCurrentMonth && month.count > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                formatIntPtBr(month.count),
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: textPrimary,
                ),
              ),
            ),
          ),
        Container(
          height: barHeight,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: month.isCurrentMonth ? gold : accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          monthShortPtBr(month.month),
          style: TextStyle(
            fontFamily: AppFonts.family,
            fontSize: 10,
            fontWeight:
                month.isCurrentMonth ? FontWeight.w800 : FontWeight.w600,
            color: month.isCurrentMonth ? textPrimary : textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Seção "SEUS FAVORITOS" com filtro de período e Top 10 Artistas, Álbuns e Faixas.
class _FavoritesSection extends ConsumerWidget {
  const _FavoritesSection({
    required this.period,
    required this.onPeriodChanged,
    required this.favoritesAsync,
  });

  final ProfilePeriod period;
  final ValueChanged<ProfilePeriod> onPeriodChanged;
  final AsyncValue<PeriodFavorites> favoritesAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
          child: Row(
            children: [
              const Expanded(
                child: SectionLabel(AppStrings.profileFavoritesTitle),
              ),
              _PeriodSelector(value: period, onChanged: onPeriodChanged),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        favoritesAsync.when(
          loading: () => const GlassCard(
            blur: false,
            child: SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => const GlassCard(
            blur: false,
            child: EmptyState(
              message: AppStrings.profileEmptyPeriod,
              mascotSize: AppSizes.mascotSmall,
            ),
          ),
          data: (favs) {
            if (favs.isEmpty) {
              return const GlassCard(
                blur: false,
                child: EmptyState(
                  message: AppStrings.profileEmptyPeriod,
                  mascotSize: AppSizes.mascotSmall,
                ),
              );
            }

            return Column(
              children: [
                if (favs.artists.isNotEmpty) ...[
                  _TopCarouselCard(
                    label: AppStrings.profileTopArtists,
                    height: 120,
                    itemCount: favs.artists.length,
                    itemBuilder: (context, index) {
                      final item = favs.artists[index];
                      return _RankedArtistItem(
                        rank: index + 1,
                        item: item,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                BiographyPage(artistName: item.name),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (favs.albums.isNotEmpty) ...[
                  _TopCarouselCard(
                    label: AppStrings.profileTopAlbums,
                    height: 124,
                    itemCount: favs.albums.length,
                    itemBuilder: (context, index) {
                      final item = favs.albums[index];
                      return _RankedSquareItem(
                        rank: index + 1,
                        coverPath: item.albumSummary.coverPath,
                        title: item.albumSummary.album,
                        subtitle: formatPlayCount(item.playCount),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                AlbumPage(album: item.albumSummary),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (favs.tracks.isNotEmpty)
                  _TopCarouselCard(
                    label: AppStrings.profileTopTracks,
                    height: 124,
                    itemCount: favs.tracks.length,
                    itemBuilder: (context, index) {
                      final item = favs.tracks[index];
                      return _RankedSquareItem(
                        rank: index + 1,
                        coverPath: item.track.coverPath,
                        title: item.track.title,
                        subtitle: formatPlayCount(item.playCount),
                        onTap: () => ref.read(playerServiceProvider).playQueue(
                              favs.tracks.map((e) => e.track).toList(),
                              startIndex: index,
                            ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
        // Mantém a referência da paleta limpa caso necessário
        SizedBox(height: 0, width: p.isDark ? 0 : 0),
      ],
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.value, required this.onChanged});

  final ProfilePeriod value;
  final ValueChanged<ProfilePeriod> onChanged;

  static const _options = [
    (ProfilePeriod.week, AppStrings.profilePeriod7Days),
    (ProfilePeriod.month, AppStrings.profilePeriodMonth),
    (ProfilePeriod.year, AppStrings.profilePeriodYear),
    (ProfilePeriod.allTime, AppStrings.profilePeriodAllTime),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
        color: p.glassFill,
        shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (opt, label) in _options)
            GestureDetector(
              onTap: () => onChanged(opt),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs + 2,
                  vertical: 4,
                ),
                decoration: ShapeDecoration(
                  color: opt == value ? p.accent : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  label,
                  style: AppText.chip(
                    opt == value ? Colors.white : p.textSecondary,
                  ).copyWith(fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TopCarouselCard extends StatelessWidget {
  const _TopCarouselCard({
    required this.label,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
  });

  final String label;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      blur: false,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(label),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: height + 10,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: const EdgeInsets.only(top: 6, left: 6, right: 6),
              itemCount: itemCount,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
              itemBuilder: itemBuilder,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankedArtistItem extends StatelessWidget {
  const _RankedArtistItem({
    required this.rank,
    required this.item,
    required this.onTap,
  });

  final int rank;
  final TopArtistItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final initial = item.name.trim().isNotEmpty
        ? item.name.trim().substring(0, 1).toUpperCase()
        : '?';

    final fallback = Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.accentSoft, p.accent],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: AppText.title(p).copyWith(color: AppColors.onGold, fontSize: 24),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 80,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(
                  child: SizedBox.square(
                    dimension: 74,
                    child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                        ? Image.network(
                            item.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => fallback,
                          )
                        : fallback,
                  ),
                ),
                Positioned(
                  left: -2,
                  top: -2,
                  child: _RankBadge(rank: rank),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.caption(p).copyWith(
                color: p.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: AppFontSizes.label,
              ),
            ),
            Text(
              formatPlayCount(item.playCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption(p).copyWith(fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankedSquareItem extends StatelessWidget {
  const _RankedSquareItem({
    required this.rank,
    required this.coverPath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int rank;
  final String? coverPath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 82,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                TrackArtwork(
                  coverPath: coverPath,
                  size: 76,
                  radius: AppRadii.small,
                ),
                Positioned(
                  left: -2,
                  top: -2,
                  child: _RankBadge(rank: rank),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.caption(p).copyWith(
                color: p.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: AppFontSizes.label,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption(p).copyWith(fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isTop3 = rank <= 3;
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isTop3 ? p.gold : p.solidBackground,
        shape: BoxShape.circle,
        border: Border.all(
          color: isTop3 ? p.gold : p.glassBorder,
        ),
      ),
      child: Text(
        '$rank',
        style: TextStyle(
          fontFamily: AppFonts.family,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: isTop3 ? AppColors.onGold : p.textPrimary,
        ),
      ),
    );
  }
}

/// "ÚLTIMAS FAIXAS" com carregamento paginado por lote configurado.
class _RecentPlaysCard extends ConsumerStatefulWidget {
  const _RecentPlaysCard();

  @override
  ConsumerState<_RecentPlaysCard> createState() => _RecentPlaysCardState();
}

class _RecentPlaysCardState extends ConsumerState<_RecentPlaysCard> {
  final List<RecentPlayItem> _items = [];
  bool _loading = false;
  bool _hasMore = true;
  int _lastVersion = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  Future<void> _loadInitial() async {
    if (!mounted) return;
    final batchSize = ref.read(lastfmSettingsProvider).loadMoreBatchSize;
    setState(() {
      _loading = true;
      _items.clear();
      _hasMore = true;
    });
    final page = await ref
        .read(profileRepositoryProvider)
        .getRecentPlays(limit: batchSize, offset: 0);
    if (!mounted) return;
    setState(() {
      _items.addAll(page);
      _hasMore = page.length >= batchSize;
      _loading = false;
    });
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final batchSize = ref.read(lastfmSettingsProvider).loadMoreBatchSize;
    setState(() => _loading = true);
    final page = await ref
        .read(profileRepositoryProvider)
        .getRecentPlays(limit: batchSize, offset: _items.length);
    if (!mounted) return;
    setState(() {
      _items.addAll(page);
      _hasMore = page.length >= batchSize;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    // Recarrega automaticamente quando uma nova execução for registrada.
    ref.listen<AsyncValue<int>>(profileEventsVersionProvider, (_, next) {
      final v = next.asData?.value;
      if (v != null && v != _lastVersion) {
        _lastVersion = v;
        _loadInitial();
      }
    });

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: SectionLabel(AppStrings.profileRecentTracks),
          ),
          const SizedBox(height: AppSpacing.sm),

          if (_items.isEmpty && _loading)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_items.isEmpty)
            const EmptyState(
              message: AppStrings.profileRecentEmpty,
              mascotSize: AppSizes.mascotSmall,
            )
          else ...[
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(AppRadii.small),
                  onTap: () => ref.read(playerServiceProvider).playQueue(
                        [item.track],
                        startIndex: 0,
                      ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: AppSpacing.xs + 2,
                    ),
                    child: Row(
                      children: [
                        TrackArtwork(
                          coverPath: item.track.coverPath,
                          size: 42,
                          radius: AppRadii.small - 2,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(p)
                                    .copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '${item.track.artist} — ${item.track.album}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption(p),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          formatRelativeTimePtBr(item.playedAt),
                          style: AppText.caption(p).copyWith(
                            fontSize: AppFontSizes.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_hasMore) ...[
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : PillChip(
                        label: AppStrings.profileLoadMore,
                        height: AppSizes.chipHeight + 8,
                        onTap: _loadMore,
                      ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
