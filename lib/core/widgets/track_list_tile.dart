import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../../domain/models/track.dart';

/// Linha de faixa compartilhada entre álbum, favoritos, busca e playlists.
///
/// Quando [isCurrent] é verdadeiro, reproduz exatamente `12-biblioteca-tocando.png`:
/// fundo marrom-dourado translúcido, ícone de nota musical dourada, título
/// dourado em negrito e duração dourada.
class TrackListTile extends StatelessWidget {
  const TrackListTile({
    super.key,
    required this.track,
    required this.isCurrent,
    required this.onTap,
    this.onLongPress,
    this.showTrackNumber = false,
    this.subtitle,
  });

  final Track track;
  final bool isCurrent;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Exibe o número da faixa à esquerda (usado na tela do álbum).
  final bool showTrackNumber;

  /// Subtítulo opcional (ex.: "Artista — Álbum" em Favoritos e Busca).
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final titleColor = isCurrent ? p.gold : p.textPrimary;
    final durationColor = isCurrent ? p.gold : p.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 1.5,
      ),
      child: Material(
        color: isCurrent ? AppColors.playingRowBg : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.small),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md - 2,
              vertical: AppSpacing.sm + 1,
            ),
            child: Row(
              children: [
                if (showTrackNumber)
                  SizedBox(
                    width: 28,
                    child: isCurrent
                        ? Icon(
                            Icons.music_note_rounded,
                            size: AppSizes.iconSm,
                            color: p.gold,
                          )
                        : Text(
                            track.trackNumber != null && track.trackNumber! > 0
                                ? '${track.trackNumber}'
                                : '·',
                            textAlign: TextAlign.center,
                            style: AppText.caption(p),
                          ),
                  )
                else if (isCurrent) ...[
                  Icon(
                    Icons.music_note_rounded,
                    size: AppSizes.iconSm,
                    color: p.gold,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                if (showTrackNumber) const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(p).copyWith(
                          color: titleColor,
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption(p),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Ícone de nuvem preparado para futuras faixas online (11-favoritos.png).
                if (!track.isLocal) ...[
                  Icon(
                    Icons.cloud_outlined,
                    size: AppSizes.iconSm - 2,
                    color: isCurrent ? p.gold : p.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  track.durationMs > 0
                      ? formatDuration(track.duration)
                      : '--:--',
                  style: AppText.caption(p).copyWith(
                    color: durationColor,
                    fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
