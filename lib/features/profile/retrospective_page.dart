import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/db/app_database.dart';
import '../../data/platform/system_channel.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';

enum RetrospectivePeriod { last30Days, thisYear, allTime }

/// Dados agregados da Retrospectiva local do usuário.
class RetrospectiveSummary {
  const RetrospectiveSummary({
    required this.totalPlays,
    required this.totalDurationMs,
    required this.uniqueTracks,
    this.topArtist,
    this.topArtistPlays = 0,
    this.topAlbum,
    this.topAlbumArtist,
    this.topAlbumCover,
    this.topAlbumPlays = 0,
    this.topTracks = const [],
    this.topGenres = const [],
    this.topWeekday,
  });

  final int totalPlays;
  final int totalDurationMs;
  final int uniqueTracks;
  final String? topArtist;
  final int topArtistPlays;
  final String? topAlbum;
  final String? topAlbumArtist;
  final String? topAlbumCover;
  final int topAlbumPlays;
  final List<RetrospectiveTrackItem> topTracks;
  final List<String> topGenres;
  final String? topWeekday;

  bool get isEmpty => totalPlays == 0;

  /// Formata o tempo total ouvido em horas/minutos em português simples.
  static String formatListeningTime(int totalMs) {
    final totalMin = (totalMs / 60000).round();
    if (totalMin < 60) return '$totalMin min';
    final hours = totalMin ~/ 60;
    final mins = totalMin % 60;
    return mins == 0 ? '${hours}h' : '${hours}h ${mins}min';
  }

  /// Gera texto curto e seguro para compartilhamento (sem caminhos locais).
  String buildShareText(String periodLabel) {
    final buf = StringBuffer()
      ..writeln('Minha Retrospectiva no Prumo ($periodLabel)')
      ..writeln('• $totalPlays reproduções (${formatListeningTime(totalDurationMs)})');
    if (topArtist != null) {
      buf.writeln('• Artista #1: $topArtist (${topArtistPlays}x)');
    }
    if (topAlbum != null) {
      buf.writeln('• Álbum #1: $topAlbum');
    }
    if (topTracks.isNotEmpty) {
      buf.writeln('• Faixa #1: ${topTracks.first.title} - ${topTracks.first.artist}');
    }
    return buf.toString().trim();
  }
}

class RetrospectiveTrackItem {
  const RetrospectiveTrackItem({
    required this.title,
    required this.artist,
    required this.plays,
    this.coverPath,
  });

  final String title;
  final String artist;
  final int plays;
  final String? coverPath;
}

/// Tela de Retrospectiva local do Perfil (últimos 30 dias, este ano ou tudo).
class RetrospectivePage extends ConsumerStatefulWidget {
  const RetrospectivePage({super.key});

  @override
  ConsumerState<RetrospectivePage> createState() => _RetrospectivePageState();
}

class _RetrospectivePageState extends ConsumerState<RetrospectivePage> {
  RetrospectivePeriod _period = RetrospectivePeriod.last30Days;
  RetrospectiveSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final db = ref.read(appDatabaseProvider);
    final summary = await computeRetrospective(db, _period);
    if (!mounted) return;
    setState(() {
      _summary = summary;
      _loading = false;
    });
  }

  String _periodLabel(RetrospectivePeriod p) => switch (p) {
        RetrospectivePeriod.last30Days => AppStrings.retrospectivePeriod30d,
        RetrospectivePeriod.thisYear => AppStrings.retrospectivePeriodYear,
        RetrospectivePeriod.allTime => AppStrings.retrospectivePeriodAll,
      };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final summary = _summary;

    return SubpageScaffold(
      title: AppStrings.retrospectiveTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final period in RetrospectivePeriod.values) ...[
                  PillChip(
                    label: _periodLabel(period),
                    variant: _period == period
                        ? PillChipVariant.gold
                        : PillChipVariant.neutral,
                    onTap: () {
                      if (_period == period) return;
                      setState(() => _period = period);
                      _load();
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (summary == null || summary.isEmpty)
            const EmptyState(
              message: AppStrings.retrospectiveEmpty,
              mascotSize: AppSizes.mascotSmall,
            )
          else ...[
            // Métricas principais
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    value: '${summary.totalPlays}',
                    label: AppStrings.retrospectiveTotalPlays,
                    highlight: p.gold,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    value: RetrospectiveSummary.formatListeningTime(
                      summary.totalDurationMs,
                    ),
                    label: AppStrings.retrospectiveListeningTime,
                    highlight: p.accentSoft,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _StatCard(
                    value: '${summary.uniqueTracks}',
                    label: AppStrings.retrospectiveUniqueTracks,
                    highlight: p.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            if (summary.topArtist != null) ...[
              const SectionLabel(AppStrings.retrospectiveTopArtist),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                blur: false,
                radius: AppRadii.item,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.star_rounded, color: p.gold, size: 28),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.topArtist!,
                            style: AppText.title(p).copyWith(fontSize: 18),
                          ),
                          Text(
                            '${summary.topArtistPlays} reproduções',
                            style: AppText.caption(p),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            if (summary.topAlbum != null) ...[
              const SectionLabel(AppStrings.retrospectiveTopAlbum),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                blur: false,
                radius: AppRadii.item,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    TrackArtwork(
                      coverPath: summary.topAlbumCover,
                      size: 52,
                      radius: AppRadii.small,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            summary.topAlbum!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.itemTitle(p),
                          ),
                          Text(
                            '${summary.topAlbumArtist ?? ''} · ${summary.topAlbumPlays}x',
                            style: AppText.caption(p),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            if (summary.topTracks.isNotEmpty) ...[
              const SectionLabel(AppStrings.retrospectiveTopTracks),
              const SizedBox(height: AppSpacing.xs),
              GlassCard(
                blur: false,
                radius: AppRadii.item,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  children: [
                    for (var i = 0; i < summary.topTracks.length; i++)
                      ListTile(
                        dense: true,
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 22,
                              child: Text(
                                '#${i + 1}',
                                style: AppText.caption(p).copyWith(
                                  color: i == 0 ? p.gold : p.textSecondary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            TrackArtwork(
                              coverPath: summary.topTracks[i].coverPath,
                              size: 40,
                              radius: AppRadii.small,
                            ),
                          ],
                        ),
                        title: Text(
                          summary.topTracks[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.body(p).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          summary.topTracks[i].artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption(p),
                        ),
                        trailing: Text(
                          '${summary.topTracks[i].plays}x',
                          style: AppText.caption(p).copyWith(
                            color: p.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            if (summary.topWeekday != null || summary.topGenres.isNotEmpty) ...[
              GlassCard(
                blur: false,
                radius: AppRadii.item,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (summary.topWeekday != null) ...[
                      Text(
                        'Dia que você mais ouve: ${summary.topWeekday}',
                        style: AppText.body(p)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (summary.topGenres.isNotEmpty)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                    if (summary.topGenres.isNotEmpty) ...[
                      Text('Gêneros em destaque', style: AppText.caption(p)),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final g in summary.topGenres)
                            PillChip(
                              label: g,
                              variant: PillChipVariant.accent,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            Center(
              child: PillChip(
                label: AppStrings.retrospectiveShare,
                icon: Icons.share_rounded,
                variant: PillChipVariant.gold,
                height: AppSizes.pillButtonHeight,
                onTap: () => SystemChannel.shareText(
                  summary.buildShareText(_periodLabel(_period)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Calcula a Retrospectiva a partir de `play_events` e `tracks`.
Future<RetrospectiveSummary> computeRetrospective(
  AppDatabase db,
  RetrospectivePeriod period, {
  DateTime? now,
}) async {
  final ref = now ?? DateTime.now();
  int? cutoffSec;
  if (period == RetrospectivePeriod.last30Days) {
    cutoffSec =
        ref.subtract(const Duration(days: 30)).millisecondsSinceEpoch ~/ 1000;
  } else if (period == RetrospectivePeriod.thisYear) {
    cutoffSec = DateTime(ref.year, 1, 1).millisecondsSinceEpoch ~/ 1000;
  }

  final where = cutoffSec == null ? '' : 'WHERE pe.played_at >= ?';
  final vars = cutoffSec == null
      ? const <Variable<Object>>[]
      : [Variable.withInt(cutoffSec)];

  final totalsRow = await db
      .customSelect(
        'SELECT COUNT(pe.id) AS total_plays, '
        'COALESCE(SUM(t.duration_ms), 0) AS total_ms, '
        'COUNT(DISTINCT pe.track_id) AS unique_tracks '
        'FROM play_events pe INNER JOIN tracks t ON t.id = pe.track_id $where',
        variables: vars,
      )
      .getSingle();

  final totalPlays = totalsRow.read<int>('total_plays');
  if (totalPlays == 0) {
    return const RetrospectiveSummary(
      totalPlays: 0,
      totalDurationMs: 0,
      uniqueTracks: 0,
    );
  }

  final topArtistRow = await db
      .customSelect(
        'SELECT t.artist AS artist, COUNT(pe.id) AS cnt '
        'FROM play_events pe INNER JOIN tracks t ON t.id = pe.track_id $where '
        'GROUP BY t.artist ORDER BY cnt DESC LIMIT 1',
        variables: vars,
      )
      .getSingleOrNull();

  final topAlbumRow = await db
      .customSelect(
        'SELECT t.album AS album, t.artist AS artist, MAX(t.cover_path) AS cover, '
        'COUNT(pe.id) AS cnt '
        'FROM play_events pe INNER JOIN tracks t ON t.id = pe.track_id $where '
        'GROUP BY t.album, t.artist ORDER BY cnt DESC LIMIT 1',
        variables: vars,
      )
      .getSingleOrNull();

  final topTrackRows = await db
      .customSelect(
        'SELECT t.title AS title, t.artist AS artist, t.cover_path AS cover, '
        'COUNT(pe.id) AS cnt '
        'FROM play_events pe INNER JOIN tracks t ON t.id = pe.track_id $where '
        'GROUP BY t.id ORDER BY cnt DESC LIMIT 5',
        variables: vars,
      )
      .get();

  // Dia da semana mais ativo a partir dos timestamps de play_events.
  final playTimes = await db
      .customSelect(
        'SELECT pe.played_at AS ts FROM play_events pe $where',
        variables: vars,
      )
      .get();
  final weekdayCounts = List<int>.filled(7, 0);
  for (final r in playTimes) {
    final ts = r.read<int>('ts');
    final dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000).toLocal();
    weekdayCounts[dt.weekday - 1]++;
  }
  const weekdayNames = [
    'Segunda-feira',
    'Terça-feira',
    'Quarta-feira',
    'Quinta-feira',
    'Sexta-feira',
    'Sábado',
    'Domingo',
  ];
  String? topWeekday;
  var maxDayCount = 0;
  for (var i = 0; i < 7; i++) {
    if (weekdayCounts[i] > maxDayCount) {
      maxDayCount = weekdayCounts[i];
      topWeekday = weekdayNames[i];
    }
  }

  // Gêneros favoritos (tags em cache dos artistas mais ouvidos).
  final tagRows = await db
      .customSelect(
        'SELECT ab.tags_json AS tags FROM artist_bios ab '
        'WHERE ab.tags_json IS NOT NULL AND ab.tags_json != \'[]\' LIMIT 25',
      )
      .get();
  final tagFreq = <String, int>{};
  for (final r in tagRows) {
    try {
      final list = (jsonDecode(r.read<String>('tags')) as List<dynamic>)
          .cast<String>();
      for (final tag in list) {
        final clean = tag.trim();
        if (clean.isNotEmpty) {
          tagFreq[clean] = (tagFreq[clean] ?? 0) + 1;
        }
      }
    } catch (_) {}
  }
  final topGenres = tagFreq.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return RetrospectiveSummary(
    totalPlays: totalPlays,
    totalDurationMs: totalsRow.read<int>('total_ms'),
    uniqueTracks: totalsRow.read<int>('unique_tracks'),
    topArtist: topArtistRow?.read<String>('artist'),
    topArtistPlays: topArtistRow?.read<int>('cnt') ?? 0,
    topAlbum: topAlbumRow?.read<String>('album'),
    topAlbumArtist: topAlbumRow?.read<String>('artist'),
    topAlbumCover: topAlbumRow?.readNullable<String>('cover'),
    topAlbumPlays: topAlbumRow?.read<int>('cnt') ?? 0,
    topTracks: topTrackRows
        .map(
          (r) => RetrospectiveTrackItem(
            title: r.read<String>('title'),
            artist: r.read<String>('artist'),
            plays: r.read<int>('cnt'),
            coverPath: r.readNullable<String>('cover'),
          ),
        )
        .toList(),
    topGenres: topGenres.take(5).map((e) => e.key).toList(),
    topWeekday: topWeekday,
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.highlight,
  });

  final String value;
  final String label;
  final Color highlight;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassCard(
      blur: false,
      radius: AppRadii.item,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.title(p).copyWith(fontSize: 18, color: highlight),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(p),
          ),
        ],
      ),
    );
  }
}
