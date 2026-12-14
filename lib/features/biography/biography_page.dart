import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/blurred_cover_background.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/pill_chip.dart';
import '../../core/widgets/section_label.dart';
import '../../core/widgets/track_artwork.dart';
import '../../domain/models/biography.dart';
import '../../domain/models/visual_settings.dart';
import '../now_playing/widgets/mini_player.dart';
import '../settings/providers/settings_providers.dart';
import 'providers/biography_providers.dart';
import 'widgets/translatable_bio_text.dart';

/// Tela Biografia (14-biografia.png e 15-biografia-album.png adaptadas para
/// rolagem vertical única no celular).
class BiographyPage extends ConsumerWidget {
  const BiographyPage({
    super.key,
    required this.artistName,
    this.albumName,
    this.albumCoverPath,
    this.albumDominantColor,
  });

  final String artistName;
  final String? albumName;
  final String? albumCoverPath;
  final int? albumDominantColor;

  bool get _showAlbumCard =>
      albumName != null &&
      albumName!.trim().isNotEmpty &&
      albumName!.trim() != AppStrings.unknownAlbum;

  Future<void> _refresh(WidgetRef ref) async {
    final allowOnline = ref.read(playbackSettingsProvider).fetchBioOnline;
    final apiKey = ref.read(lastfmSettingsProvider).apiKey;
    final repo = ref.read(biographyRepositoryProvider);
    await repo.getArtistBio(
      artistName,
      allowOnline: allowOnline,
      lastFmApiKey: apiKey,
      forceRefresh: true,
    );
    ref.invalidate(artistBioProvider(artistName));
    ref.invalidate(artistLocalPlaysProvider(artistName));

    if (_showAlbumCard) {
      await repo.getAlbumInfo(
        artistName,
        albumName!,
        allowOnline: allowOnline,
        lastFmApiKey: apiKey,
        forceRefresh: true,
      );
      final key = (artistName: artistName, albumName: albumName!);
      ref.invalidate(albumInfoProvider(key));
      ref.invalidate(albumLocalPlaysProvider(key));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final style = ref.watch(visualSettingsProvider.select((s) => s.style));
    final accentChoice =
        ref.watch(visualSettingsProvider.select((s) => s.accent));

    // Fundo desfocado: capa do álbum (se vier de Tocando/Álbum) ou de um álbum
    // local do artista.
    final fallbackCover = albumCoverPath == null
        ? ref.watch(artistFallbackCoverProvider(artistName)).asData?.value
        : null;
    final bgCoverPath = albumCoverPath ?? fallbackCover?.coverPath;
    final bgDomColor = albumDominantColor ?? fallbackCover?.dominantColor;
    final hasBgCover = bgCoverPath != null && bgCoverPath.isNotEmpty;
    final tint = (accentChoice == AccentChoice.fromCover && bgDomColor != null)
        ? Color(bgDomColor)
        : null;

    final bioAsync = ref.watch(artistBioProvider(artistName));
    final localPlays =
        ref.watch(artistLocalPlaysProvider(artistName)).asData?.value ?? 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          BlurredCoverBackground(
            solid: style == BackgroundStyle.normal,
            cover: hasBgCover ? FileImage(File(bgCoverPath)) : null,
            coverKey: bgCoverPath ?? artistName,
            tint: tint,
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabeçalho com botão voltar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: Icon(
                          Icons.arrow_back_rounded,
                          color: p.textPrimary,
                        ),
                        tooltip:
                            MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Expanded(
                        child: Text(
                          AppStrings.biographyTitle,
                          style: AppText.title(p),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    color: p.gold,
                    backgroundColor: p.sheetFill,
                    onRefresh: () => _refresh(ref),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screen,
                        AppSpacing.xs,
                        AppSpacing.screen,
                        AppSpacing.lg,
                      ),
                      children: [
                        // Cartão 1: Artista (foto, tags, 3 números, Parecidos)
                        _ArtistCard(
                          artistName: artistName,
                          bio: bioAsync.asData?.value,
                          isLoading: bioAsync.isLoading,
                          localPlays: localPlays,
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // Cartão 2: "SOBRE <ARTISTA>" + rodapé de fonte com link
                        _AboutArtistCard(
                          artistName: artistName,
                          bio: bioAsync.asData?.value,
                          isLoading: bioAsync.isLoading,
                        ),

                        // Cartão 3: "ÁLBUM" (carregado de forma independente)
                        if (_showAlbumCard) ...[
                          const SizedBox(height: AppSpacing.md),
                          _AlbumBioCard(
                            artistName: artistName,
                            albumName: albumName!,
                            coverPath: albumCoverPath,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Mini player na base
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xs,
                    AppSpacing.screen,
                    AppSpacing.sm,
                  ),
                  child: MiniPlayer(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtistCard extends StatelessWidget {
  const _ArtistCard({
    required this.artistName,
    required this.bio,
    required this.isLoading,
    required this.localPlays,
  });

  final String artistName;
  final ArtistBioData? bio;
  final bool isLoading;
  final int localPlays;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tags = bio?.tags ?? const <String>[];
    final similar = bio?.similar ?? const <String>[];

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          // Foto redonda (~140 dp) com anel degradê dourado -> lilás.
          _ArtistAvatar(
            name: artistName,
            imageUrl: bio?.imageUrl,
            size: 140,
            withGradientRing: true,
          ),
          const SizedBox(height: AppSpacing.md),

          const SectionLabel(AppStrings.bioArtistLabel),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            artistName,
            textAlign: TextAlign.center,
            style: AppText.headline(p),
          ),

          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tag in tags.take(5)) PillChip(label: tag),
              ],
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Três cartões de números: ouvintes, scrobbles, suas vezes (dourado)
          _StatsRow(
            listeners: bio?.listeners,
            scrobbles: bio?.playcount,
            localPlays: localPlays,
          ),

          if (similar.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const Align(
              alignment: Alignment.centerLeft,
              child: SectionLabel(AppStrings.bioSimilarLabel),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: similar.length.clamp(0, 6),
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) => _SimilarArtistItem(
                  name: similar[index],
                ),
              ),
            ),
          ] else if (isLoading) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: p.accent,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SimilarArtistItem extends ConsumerWidget {
  const _SimilarArtistItem({required this.name});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    // Carregamento preguiçoso: só dispara quando este item entra na tela.
    final imageUrl = ref.watch(similarArtistImageProvider(name)).asData?.value;
    final matchedName =
        ref.watch(libraryArtistMatchProvider(name)).asData?.value;
    final isInLibrary = matchedName != null;

    return GestureDetector(
      onTap: isInLibrary
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BiographyPage(artistName: matchedName),
                ),
              )
          : null,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ArtistAvatar(
              name: name,
              imageUrl: imageUrl,
              size: 62,
              withGradientRing: isInLibrary,
            ),
            const SizedBox(height: AppSpacing.xxs + 1),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppText.caption(p).copyWith(
                fontSize: AppFontSizes.label,
                color: isInLibrary ? p.textPrimary : p.textSecondary,
                fontWeight: isInLibrary ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtistAvatar extends StatelessWidget {
  const _ArtistAvatar({
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.withGradientRing,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final bool withGradientRing;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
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
        style: AppText.headline(p).copyWith(
          fontSize: size * 0.42,
          color: AppColors.onGold,
        ),
      ),
    );

    final inner = ClipOval(
      child: (imageUrl != null && imageUrl!.isNotEmpty)
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, _, _) => fallback,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : fallback,
            )
          : fallback,
    );

    if (!withGradientRing) {
      return SizedBox.square(dimension: size, child: inner);
    }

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
        child: inner,
      ),
    );
  }
}

class _AboutArtistCard extends ConsumerWidget {
  const _AboutArtistCard({
    required this.artistName,
    required this.bio,
    required this.isLoading,
  });

  final String artistName;
  final ArtistBioData? bio;
  final bool isLoading;

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final hasBio = bio?.hasBio ?? false;
    final source = bio?.source;
    final sourceUrl = bio?.sourceUrl;

    final linkLabel = switch (source) {
      AppStrings.bioSourceWikipedia => AppStrings.bioReadOnWikipedia,
      AppStrings.bioSourceLastfm => AppStrings.bioReadOnLastfm,
      'TheAudioDB' => 'Ler no TheAudioDB →',
      'MusicBrainz' => 'Ver no MusicBrainz →',
      _ => 'Abrir fonte →',
    };

    final encodedArtist = Uri.encodeQueryComponent(artistName.trim());
    final metallumUrl =
        'https://www.metal-archives.com/search?searchString=$encodedArtist&type=band_name';
    final lastfmUrl =
        'https://www.last.fm/music/${Uri.encodeComponent(artistName.trim())}';

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel('${AppStrings.bioAboutPrefix}$artistName'),
          const SizedBox(height: AppSpacing.sm),

          if (isLoading && !hasBio)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: p.accent,
                  ),
                ),
              ),
            )
          else if (!hasBio)
            Text(
              AppStrings.bioUnavailable,
              style: AppText.bodySecondary(p),
            )
          else
            TranslatableBioText(
              originalText: bio!.bioText!,
              cachedTranslation: bio!.translatedPt,
              onSaveTranslation: (translated) => ref
                  .read(biographyRepositoryProvider)
                  .saveArtistTranslation(artistName, translated),
            ),

          // Rodapé de fonte com chip + link clicável (15-biografia-album.png)
          if (source != null) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PillChip(label: source),
                if (sourceUrl != null && sourceUrl.isNotEmpty)
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.small),
                    onTap: () => _openUrl(sourceUrl),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      child: Text(
                        linkLabel,
                        style: AppText.caption(p).copyWith(
                          color: p.accentSoft,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],

          // Atalhos rápidos para pesquisas externas (Metallum e Last.fm),
          // úteis para bandas de metal / underground.
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ActionChip(
                avatar: Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: p.textSecondary,
                ),
                label: Text(
                  'Metal Archives',
                  style: AppText.caption(p),
                ),
                backgroundColor: p.glassFill,
                side: BorderSide(color: p.glassBorder),
                visualDensity: VisualDensity.compact,
                onPressed: () => _openUrl(metallumUrl),
              ),
              if (source != AppStrings.bioSourceLastfm)
                ActionChip(
                  avatar: Icon(
                    Icons.open_in_new_rounded,
                    size: 14,
                    color: p.textSecondary,
                  ),
                  label: Text(
                    'Last.fm',
                    style: AppText.caption(p),
                  ),
                  backgroundColor: p.glassFill,
                  side: BorderSide(color: p.glassBorder),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _openUrl(lastfmUrl),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cartão de ÁLBUM (adendo `15-biografia-album.png`), carregado de forma
/// independente do cartão do artista.
class _AlbumBioCard extends ConsumerWidget {
  const _AlbumBioCard({
    required this.artistName,
    required this.albumName,
    required this.coverPath,
  });

  final String artistName;
  final String albumName;
  final String? coverPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final key = (artistName: artistName, albumName: albumName);
    final infoAsync = ref.watch(albumInfoProvider(key));
    final info = infoAsync.asData?.value;
    final localPlays =
        ref.watch(albumLocalPlaysProvider(key)).asData?.value ?? 0;

    final tags = info?.tags ?? const <String>[];

    return GlassCard(
      blur: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(AppStrings.bioAlbumLabel),
          const SizedBox(height: AppSpacing.sm),

          // Cabeçalho: capa (~96 dp) + título em negrito + artista em lilás
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              TrackArtwork(
                coverPath: coverPath,
                size: 96,
                radius: AppRadii.item - 2,
                shadow: true,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      albumName,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.title(p).copyWith(fontSize: 19),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      artistName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(p).copyWith(color: p.accentSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final tag in tags.take(5)) PillChip(label: tag),
              ],
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // Três cartões de números: ouvintes, scrobbles, suas vezes (dourado)
          _StatsRow(
            listeners: info?.listeners,
            scrobbles: info?.playcount,
            localPlays: localPlays,
          ),

          const SizedBox(height: AppSpacing.md),

          if (infoAsync.isLoading && info == null)
            Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: p.accent,
                ),
              ),
            )
          else if (info != null && info.hasSummary)
            TranslatableBioText(
              originalText: info.summary!,
              cachedTranslation: info.translatedPt,
              fontSize: 14.5,
              onSaveTranslation: (translated) => ref
                  .read(biographyRepositoryProvider)
                  .saveAlbumTranslation(artistName, albumName, translated),
            )
          else
            Text(
              AppStrings.bioAlbumUnavailable,
              style: AppText.bodySecondary(p),
            ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.listeners,
    required this.scrobbles,
    required this.localPlays,
  });

  final int? listeners;
  final int? scrobbles;
  final int localPlays;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            value: formatCompactPtBr(listeners),
            label: AppStrings.bioListeners,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _StatTile(
            value: formatCompactPtBr(scrobbles),
            label: AppStrings.bioScrobbles,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: _StatTile(
            value: formatCompactPtBr(localPlays),
            label: AppStrings.bioYourPlays,
            highlightGold: true,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    this.highlightGold = false,
  });

  final String value;
  final String label;
  final bool highlightGold;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: highlightGold ? AppColors.playingRowBg : p.chipFill,
        borderRadius: BorderRadius.circular(AppRadii.small),
        border: Border.all(
          color: highlightGold
              ? p.gold.withValues(alpha: 0.35)
              : p.glassBorder,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.itemTitle(p).copyWith(
              fontWeight: FontWeight.w800,
              color: highlightGold ? p.gold : p.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(p).copyWith(
              fontSize: AppFontSizes.label,
              color: highlightGold
                  ? p.gold.withValues(alpha: 0.85)
                  : p.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
