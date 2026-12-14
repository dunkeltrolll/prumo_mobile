import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path_pkg;
import 'package:path_provider/path_provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/camelot_wheel.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/prumo_snack.dart';
import '../../core/widgets/track_artwork.dart';
import '../../data/scanner/cover_color_extractor.dart';
import '../../domain/models/track.dart';
import '../now_playing/providers/player_providers.dart';
import '../shell/widgets/app_background.dart';
import 'providers/library_providers.dart';

/// Editor de Propriedades da faixa (ver 08-propriedades.png).
///
/// As edições são salvas no banco SQLite com `metadataEdited = true` para
/// preservar as mudanças entre reescaneamentos e atualizar biblioteca,
/// mini player e tela Tocando sem risco de corromper arquivos no Android/SAF.
class TrackPropertiesPage extends ConsumerStatefulWidget {
  const TrackPropertiesPage({super.key, required this.track});

  final Track track;

  @override
  ConsumerState<TrackPropertiesPage> createState() =>
      _TrackPropertiesPageState();
}

class _TrackPropertiesPageState extends ConsumerState<TrackPropertiesPage> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _artistCtrl;
  late final TextEditingController _albumCtrl;
  late final TextEditingController _albumArtistCtrl;
  late final TextEditingController _yearCtrl;
  late final TextEditingController _trackCtrl;
  late final TextEditingController _discCtrl;
  late final TextEditingController _bpmCtrl;
  late final TextEditingController _keyCtrl;

  String? _coverPath;
  int? _dominantColor;
  bool _coverChanged = false;
  bool _saving = false;
  bool _searchingCover = false;

  @override
  void initState() {
    super.initState();
    final t = widget.track;
    _titleCtrl = TextEditingController(text: t.title);
    _artistCtrl = TextEditingController(text: t.artist);
    _albumCtrl = TextEditingController(text: t.album);
    _albumArtistCtrl = TextEditingController(text: t.albumArtist ?? '');
    _yearCtrl = TextEditingController(text: t.year?.toString() ?? '');
    _trackCtrl = TextEditingController(text: t.trackNumber?.toString() ?? '');
    _discCtrl = TextEditingController(text: t.discNumber?.toString() ?? '');
    _bpmCtrl = TextEditingController(
      text: t.bpm != null ? t.bpm!.toStringAsFixed(1).replaceAll('.0', '') : '',
    );
    _keyCtrl = TextEditingController(text: t.musicalKey ?? '');
    _coverPath = t.coverPath;
    _dominantColor = t.dominantColor;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _artistCtrl.dispose();
    _albumCtrl.dispose();
    _albumArtistCtrl.dispose();
    _yearCtrl.dispose();
    _trackCtrl.dispose();
    _discCtrl.dispose();
    _bpmCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    try {
      final picked = await FilePicker.pickFile(type: FileType.image);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) return;

      final supportDir = await getApplicationSupportDirectory();
      final coversDir = Directory(path_pkg.join(supportDir.path, 'covers'));
      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }
      final targetPath = path_pkg.join(
        coversDir.path,
        'custom_${widget.track.id}_${DateTime.now().millisecondsSinceEpoch}.img',
      );
      await File(targetPath).writeAsBytes(bytes, flush: true);

      final color = await Isolate.run(() => extractDominantColor(bytes));
      if (!mounted) return;
      setState(() {
        _coverPath = targetPath;
        _dominantColor = color;
        _coverChanged = true;
      });
    } catch (_) {}
  }

  Future<void> _searchCoverOnline() async {
    if (_searchingCover) return;
    setState(() => _searchingCover = true);
    try {
      final queryParts = [
        _artistCtrl.text.trim(),
        _albumCtrl.text.trim().isNotEmpty
            ? _albumCtrl.text.trim()
            : _titleCtrl.text.trim(),
      ].where((s) => s.isNotEmpty).join(' ');
      if (queryParts.isEmpty) return;

      final uri = Uri.https('itunes.apple.com', '/search', {
        'term': queryParts,
        'entity': 'album',
        'limit': '6',
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (resp.statusCode != 200) {
        showPrumoSnack(context, AppStrings.coverSearchEmpty);
        return;
      }
      final body = jsonDecode(resp.body) as Map<String, dynamic>;
      final results = (body['results'] as List?) ?? const [];
      final candidates = <(String title, String url)>[];
      final seen = <String>{};
      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final rawUrl = (item['artworkUrl100'] as String?) ?? '';
        if (rawUrl.isEmpty) continue;
        final hiRes = rawUrl.replaceAll('100x100bb', '600x600bb');
        if (!seen.add(hiRes)) continue;
        final label = (item['collectionName'] as String?) ??
            (item['artistName'] as String?) ??
            '';
        candidates.add((label, hiRes));
      }
      if (candidates.isEmpty) {
        showPrumoSnack(context, AppStrings.coverSearchEmpty);
        return;
      }

      final chosenUrl = await showDialog<String>(
        context: context,
        builder: (ctx) {
          final p = ctx.palette;
          return AlertDialog(
            backgroundColor: p.sheetFill,
            title: Text(AppStrings.coverSearchTitle, style: AppText.title(p)),
            content: SizedBox(
              width: 300,
              height: 300,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                ),
                itemCount: candidates.length,
                itemBuilder: (_, idx) {
                  final (label, url) = candidates[idx];
                  return InkWell(
                    onTap: () => Navigator.of(ctx).pop(url),
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.small),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(url, fit: BoxFit.cover),
                          if (label.isNotEmpty)
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                width: double.infinity,
                                color: Colors.black54,
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text(AppStrings.cancel),
              ),
            ],
          );
        },
      );
      if (chosenUrl == null || !mounted) return;

      final imgResp = await http
          .get(Uri.parse(chosenUrl))
          .timeout(const Duration(seconds: 12));
      if (imgResp.statusCode != 200 || imgResp.bodyBytes.isEmpty) return;

      final supportDir = await getApplicationSupportDirectory();
      final coversDir = Directory(path_pkg.join(supportDir.path, 'covers'));
      if (!await coversDir.exists()) {
        await coversDir.create(recursive: true);
      }
      final targetPath = path_pkg.join(
        coversDir.path,
        'online_${widget.track.id}_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await File(targetPath).writeAsBytes(imgResp.bodyBytes, flush: true);
      final color =
          await Isolate.run(() => extractDominantColor(imgResp.bodyBytes));
      if (!mounted) return;
      setState(() {
        _coverPath = targetPath;
        _dominantColor = color;
        _coverChanged = true;
      });
      showPrumoSnack(context, AppStrings.coverSearchApplied);
    } catch (_) {
      if (mounted) showPrumoSnack(context, AppStrings.coverSearchEmpty);
    } finally {
      if (mounted) setState(() => _searchingCover = false);
    }
  }

  void _removeCover() {
    setState(() {
      _coverPath = null;
      _dominantColor = null;
      _coverChanged = true;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);

    final title = _titleCtrl.text.trim().isEmpty
        ? widget.track.title
        : _titleCtrl.text.trim();
    final artist = _artistCtrl.text.trim().isEmpty
        ? AppStrings.unknownArtist
        : _artistCtrl.text.trim();
    final album = _albumCtrl.text.trim().isEmpty
        ? AppStrings.unknownAlbum
        : _albumCtrl.text.trim();
    final albumArtistText = _albumArtistCtrl.text.trim();
    final albumArtist = albumArtistText.isEmpty ? null : albumArtistText;
    final year = int.tryParse(_yearCtrl.text.trim());
    final trackNumber = int.tryParse(_trackCtrl.text.trim());
    final discNumber = int.tryParse(_discCtrl.text.trim());

    final updated =
        await ref.read(trackRepositoryProvider).updateTrackMetadata(
              id: widget.track.id,
              title: title,
              artist: artist,
              album: album,
              albumArtist: albumArtist,
              year: year,
              trackNumber: trackNumber,
              discNumber: discNumber,
              updateCover: _coverChanged,
              coverPath: _coverPath,
              dominantColor: _dominantColor,
            );

    // Salva BPM e Tom (Camelot) se preenchidos ou limpos.
    final bpmRaw = _bpmCtrl.text.trim().replaceAll(',', '.');
    final parsedBpm = double.tryParse(bpmRaw);
    final validBpm = (parsedBpm != null && parsedBpm >= 40 && parsedBpm <= 240)
        ? double.parse(parsedBpm.toStringAsFixed(1))
        : null;
    final keyRaw = _keyCtrl.text.trim();
    final validKey =
        keyRaw.isEmpty ? null : (CamelotWheel.toCamelot(keyRaw) ?? keyRaw);
    await ref.read(mixRepositoryProvider).updateTrackDjMetadata(
          trackId: widget.track.id,
          bpm: validBpm,
          musicalKey: validKey,
          clearBpm: bpmRaw.isEmpty,
          clearKey: keyRaw.isEmpty,
        );

    final refreshed =
        await ref.read(trackRepositoryProvider).getById(widget.track.id) ??
            updated;
    if (refreshed != null) {
      ref.read(playerServiceProvider).refreshTrackMetadata(refreshed);
    }

    if (!mounted) return;
    showPrumoSnack(context, AppStrings.propertiesSaved);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = widget.track;

    final formatParts = <String>[
      t.codec,
      if (t.bitrate != null && t.bitrate! > 0) '${t.bitrate} kbps',
      if (t.durationMs > 0) formatDuration(t.duration),
    ];

    return SubpageScaffold(
      title: AppStrings.properties,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.xs,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        children: [
          GlassCard(
            blur: false,
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Capa + botões
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrackArtwork(
                      coverPath: _coverPath,
                      size: 76,
                      radius: AppRadii.small,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.cover, style: AppText.caption(p)),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _OutlinePill(
                                label: AppStrings.changeCover,
                                onTap: _pickCover,
                              ),
                              _OutlinePill(
                                label: _searchingCover
                                    ? AppStrings.coverSearchLoading
                                    : AppStrings.searchOnline,
                                onTap: _searchingCover
                                    ? null
                                    : _searchCoverOnline,
                              ),
                              _OutlinePill(
                                label: AppStrings.remove,
                                onTap:
                                    _coverPath != null ? _removeCover : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Campos editáveis
                _LabeledField(
                  label: AppStrings.fieldTitle,
                  controller: _titleCtrl,
                ),
                const SizedBox(height: AppSpacing.md),
                _LabeledField(
                  label: AppStrings.fieldArtist,
                  controller: _artistCtrl,
                ),
                const SizedBox(height: AppSpacing.md),
                _LabeledField(
                  label: AppStrings.fieldAlbum,
                  controller: _albumCtrl,
                ),
                const SizedBox(height: AppSpacing.md),
                _LabeledField(
                  label: AppStrings.fieldAlbumArtist,
                  controller: _albumArtistCtrl,
                ),
                const SizedBox(height: AppSpacing.md),

                // Ano | Faixa | Disco
                Row(
                  children: [
                    Expanded(
                      child: _LabeledField(
                        label: AppStrings.fieldYear,
                        controller: _yearCtrl,
                        numeric: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _LabeledField(
                        label: AppStrings.fieldTrack,
                        controller: _trackCtrl,
                        numeric: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _LabeledField(
                        label: AppStrings.fieldDisc,
                        controller: _discCtrl,
                        numeric: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // BPM | Tom (Camelot) para Mix de Playlist
                Row(
                  children: [
                    Expanded(
                      child: _LabeledField(
                        label: AppStrings.mixFieldBpm,
                        controller: _bpmCtrl,
                        numeric: true,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _LabeledField(
                        label: AppStrings.mixFieldKey,
                        controller: _keyCtrl,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),
                Divider(color: p.glassBorder),
                const SizedBox(height: AppSpacing.sm),

                // Somente leitura: Arquivo, Formato, Vezes tocada
                _ReadOnlyRow(
                  label: AppStrings.fieldFile,
                  value: _truncateMiddle(t.path, 40),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ReadOnlyRow(
                  label: AppStrings.fieldFormat,
                  value: formatParts.join(' · '),
                ),
                const SizedBox(height: AppSpacing.xs),
                _ReadOnlyRow(
                  label: AppStrings.fieldPlayCount,
                  value: '${t.playCount}',
                ),
                const SizedBox(height: AppSpacing.xs),
                _ReadOnlyRow(
                  label: AppStrings.propertiesReplayGainLabel,
                  value: _formatReplayGainSummary(t),
                ),

                const SizedBox(height: AppSpacing.xl),

                // Cancelar | Salvar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _OutlinePill(
                      label: AppStrings.cancel,
                      height: AppSizes.pillButtonHeight,
                      onTap: _saving ? null : () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    PillChip(
                      label: AppStrings.save,
                      variant: PillChipVariant.accent,
                      height: AppSizes.pillButtonHeight,
                      onTap: _saving ? null : _save,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatReplayGainSummary(Track t) {
    final parts = <String>[];
    if (t.rgTrackGainDb != null) {
      final sign = t.rgTrackGainDb! >= 0 ? '+' : '';
      final gain =
          '$sign${t.rgTrackGainDb!.toStringAsFixed(1).replaceAll('.', ',')} dB';
      final peak = t.rgTrackPeak != null
          ? ' (pico ${t.rgTrackPeak!.toStringAsFixed(2).replaceAll('.', ',')})'
          : '';
      parts.add('Faixa: $gain$peak');
    }
    if (t.rgAlbumGainDb != null) {
      final sign = t.rgAlbumGainDb! >= 0 ? '+' : '';
      final gain =
          '$sign${t.rgAlbumGainDb!.toStringAsFixed(1).replaceAll('.', ',')} dB';
      final peak = t.rgAlbumPeak != null
          ? ' (pico ${t.rgAlbumPeak!.toStringAsFixed(2).replaceAll('.', ',')})'
          : '';
      parts.add('Álbum: $gain$peak');
    }
    return parts.isEmpty ? AppStrings.propertiesReplayGainNone : parts.join('\n');
  }

  static String _truncateMiddle(String text, int maxLen) {
    if (text.length <= maxLen) return text;
    final head = (maxLen * 0.45).floor();
    final tail = maxLen - head - 1;
    return '${text.substring(0, head)}…${text.substring(text.length - tail)}';
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.controller,
    this.numeric = false,
  });

  final String label;
  final TextEditingController controller;
  final bool numeric;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.caption(p)),
        const SizedBox(height: AppSpacing.xxs),
        TextField(
          controller: controller,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          style: AppText.body(p),
          decoration: InputDecoration(
            isDense: true,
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
          ),
        ),
      ],
    );
  }
}

class _ReadOnlyRow extends StatelessWidget {
  const _ReadOnlyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: AppText.caption(p)),
        ),
        Expanded(
          child: Text(
            value,
            style: AppText.body(p).copyWith(fontSize: AppFontSizes.caption + 0.5),
          ),
        ),
      ],
    );
  }
}

class _OutlinePill extends StatelessWidget {
  const _OutlinePill({
    required this.label,
    required this.onTap,
    this.height = AppSizes.chipHeight + 4,
  });

  final String label;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onTap != null;
    return Material(
      color: p.glassFill,
      shape: StadiumBorder(side: BorderSide(color: p.glassBorder)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.chip(
                  enabled ? p.textPrimary : p.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
