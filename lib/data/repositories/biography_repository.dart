import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../core/l10n/app_strings.dart';
import '../../core/utils/format.dart';
import '../../domain/models/biography.dart';
import '../db/app_database.dart';

/// Busca e faz cache local (TTL 30 dias) de biografia de artistas e
/// informações de álbuns (Last.fm, Wikipedia e Deezer para fotos).
class BiographyRepository {
  BiographyRepository(this._db, {http.Client? client})
      : _client = client ?? http.Client();

  final AppDatabase _db;
  final http.Client _client;

  static const _userAgent = 'PrumoMobile/1.0 (https://prumo.app)';
  static const _timeout = Duration(seconds: 8);
  static const _cacheTtl = Duration(days: 30);
  static const _maxTags = 5;
  static const _maxSimilar = 6;

  /// Carrega biografia do artista (cache 30d -> Last.fm -> Wikipedia -> Deezer foto).
  Future<ArtistBioData> getArtistBio(
    String artistName, {
    required bool allowOnline,
    required String lastFmApiKey,
    bool forceRefresh = false,
  }) async {
    final key = _normalizeKey(artistName);
    final cached = await (_db.select(_db.artistBios)
          ..where((b) => b.artistKey.equals(key)))
        .getSingleOrNull();

    final isCacheFresh = cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl;

    // Se o cache veio da Wikipedia com um artigo NÃO musical (ex.: divindade
    // "Marduk" em vez da banda), invalida o cache automaticamente para rebuscar.
    final cachedLooksNonMusicWiki = cached != null &&
        cached.source == AppStrings.bioSourceWikipedia &&
        cached.bioText != null &&
        !isMusicExtract(cached.bioText!);

    // Se o cache não tem biografia (ou veio de um artigo não musical da
    // Wikipedia), rebusca online automaticamente.
    final hasBioCached =
        cached?.bioText != null && cached!.bioText!.trim().isNotEmpty;
    final hasFullCache = isCacheFresh &&
        !cachedLooksNonMusicWiki &&
        ((cached.source != null && hasBioCached) || !allowOnline);
    if (!forceRefresh && hasFullCache) {
      return _artistFromRow(cached);
    }

    if (!allowOnline) {
      return cached != null
          ? _artistFromRow(cached)
          : ArtistBioData(artistName: artistName);
    }

    String? bioText;
    List<String> tags = const [];
    int? listeners;
    int? playcount;
    List<String> similar = const [];
    String? source;
    String? sourceUrl;
    String? imageUrl = cached?.imageUrl;

    // 1. Last.fm (somente se houver chave nas preferências).
    if (lastFmApiKey.trim().isNotEmpty) {
      final lfm = await _fetchLastFmArtist(artistName, lastFmApiKey.trim());
      if (lfm != null) {
        bioText = lfm.bioText;
        tags = lfm.tags;
        listeners = lfm.listeners;
        playcount = lfm.playcount;
        similar = lfm.similar;
        if (bioText != null && bioText.isNotEmpty) {
          source = AppStrings.bioSourceLastfm;
          sourceUrl = lfm.url;
        }
      }
    }

    // 2. TheAudioDB (base 100% musical: biografia PT/EN, gênero e foto real).
    if (bioText == null || bioText.isEmpty || imageUrl == null || imageUrl.isEmpty) {
      final adb = await _fetchTheAudioDbArtist(artistName);
      if (adb != null) {
        if (bioText == null || bioText.isEmpty) {
          bioText = adb.bioText;
          if (bioText != null && bioText.isNotEmpty) {
            source = 'TheAudioDB';
            sourceUrl = adb.url;
          }
        }
        if (tags.isEmpty && adb.tags.isNotEmpty) {
          tags = adb.tags;
        }
        if ((imageUrl == null || imageUrl.isEmpty) &&
            adb.imageUrl != null &&
            adb.imageUrl!.isNotEmpty) {
          imageUrl = adb.imageUrl;
        }
      }
    }

    // 3. Wikipedia (busca case-insensitive + desambiguação musical obrigatória).
    if (bioText == null || bioText.isEmpty || imageUrl == null || imageUrl.isEmpty) {
      final wiki = await _fetchWikipediaSummary(artistName);
      if (wiki != null) {
        if (bioText == null || bioText.isEmpty) {
          bioText = wiki.extract;
          source = AppStrings.bioSourceWikipedia;
          sourceUrl = wiki.pageUrl;
        }
        if ((imageUrl == null || imageUrl.isEmpty) &&
            wiki.thumbnailUrl != null &&
            wiki.thumbnailUrl!.isNotEmpty) {
          imageUrl = wiki.thumbnailUrl;
        }
      }
    }

    // 4. MusicBrainz (enciclopédia aberta de música; excelente para bandas
    // underground / metal que não têm página na Wikipedia).
    if (bioText == null || bioText.isEmpty || tags.isEmpty) {
      final mb = await _fetchMusicBrainzArtist(artistName);
      if (mb != null) {
        if ((bioText == null || bioText.isEmpty) &&
            mb.summary != null &&
            mb.summary!.isNotEmpty) {
          bioText = mb.summary;
          source = 'MusicBrainz';
          sourceUrl = mb.url;
        }
        if (tags.isEmpty && mb.tags.isNotEmpty) {
          tags = mb.tags;
        }
      }
    }

    // 5. Deezer como fallback de foto do artista.
    if (imageUrl == null || imageUrl.isEmpty) {
      imageUrl = await _fetchDeezerArtistImage(artistName);
    }

    // Mantém tradução em cache somente se o texto original não mudou.
    final sameOriginal = cached != null &&
        cached.bioText != null &&
        cached.bioText == bioText;
    final keptTranslation = sameOriginal ? cached.translatedPt : null;
    final keptTranslatedAt = sameOriginal ? cached.translatedAt : null;

    final result = ArtistBioData(
      artistName: artistName,
      bioText: bioText,
      translatedPt: keptTranslation,
      tags: tags,
      listeners: listeners,
      playcount: playcount,
      similar: similar.take(_maxSimilar).toList(),
      imageUrl: imageUrl,
      source: source,
      sourceUrl: sourceUrl,
    );

    // Salva no cache somente se conseguimos algum dado (ou foto) para não
    // "congelar" uma falha temporária de internet por 30 dias.
    if (result.hasBio ||
        result.listeners != null ||
        result.tags.isNotEmpty ||
        result.imageUrl != null) {
      await _db.into(_db.artistBios).insertOnConflictUpdate(
            ArtistBiosCompanion(
              artistKey: Value(key),
              artistName: Value(artistName),
              bioText: Value(result.bioText),
              translatedPt: Value(keptTranslation),
              translatedAt: Value(keptTranslatedAt),
              tagsJson: Value(jsonEncode(result.tags)),
              listeners: Value(result.listeners),
              playcount: Value(result.playcount),
              similarJson: Value(jsonEncode(result.similar)),
              imageUrl: Value(result.imageUrl),
              source: Value(result.source),
              sourceUrl: Value(result.sourceUrl),
              fetchedAt: Value(DateTime.now()),
            ),
          );
    }

    return result;
  }

  /// Busca preguiçosa da foto de um artista em "PARECIDOS", usando o cache
  /// `artist_bios` antes de ir à rede (Wikipedia -> Deezer).
  Future<String?> getArtistImageLazy(
    String artistName, {
    required bool allowOnline,
  }) async {
    final key = _normalizeKey(artistName);
    final cached = await (_db.select(_db.artistBios)
          ..where((b) => b.artistKey.equals(key)))
        .getSingleOrNull();

    if (cached != null &&
        cached.imageUrl != null &&
        cached.imageUrl!.isNotEmpty) {
      return cached.imageUrl;
    }

    if (!allowOnline) return null;

    String? imageUrl;
    final wiki = await _fetchWikipediaSummary(artistName);
    if (wiki?.thumbnailUrl != null && wiki!.thumbnailUrl!.isNotEmpty) {
      imageUrl = wiki.thumbnailUrl;
    } else {
      imageUrl = await _fetchDeezerArtistImage(artistName);
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      if (cached != null) {
        await (_db.update(_db.artistBios)
              ..where((b) => b.artistKey.equals(key)))
            .write(ArtistBiosCompanion(imageUrl: Value(imageUrl)));
      } else {
        await _db.into(_db.artistBios).insert(
              ArtistBiosCompanion(
                artistKey: Value(key),
                artistName: Value(artistName),
                imageUrl: Value(imageUrl),
                fetchedAt: Value(DateTime.now()),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    }

    return imageUrl;
  }

  /// Carrega informações de um álbum (cache 30d -> Last.fm `album.getInfo`).
  Future<AlbumInfoData> getAlbumInfo(
    String artistName,
    String albumName, {
    required bool allowOnline,
    required String lastFmApiKey,
    bool forceRefresh = false,
  }) async {
    final key = '${_normalizeKey(artistName)}::${_normalizeKey(albumName)}';
    final cached = await (_db.select(_db.albumInfos)
          ..where((a) => a.albumKey.equals(key)))
        .getSingleOrNull();

    final isFresh = cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _cacheTtl;
    if (!forceRefresh && isFresh) {
      return _albumFromRow(cached);
    }

    if (!allowOnline || lastFmApiKey.trim().isEmpty) {
      return cached != null
          ? _albumFromRow(cached)
          : AlbumInfoData(artistName: artistName, albumName: albumName);
    }

    final remote = await _fetchLastFmAlbum(
      artistName,
      albumName,
      lastFmApiKey.trim(),
    );
    if (remote == null) {
      return cached != null
          ? _albumFromRow(cached)
          : AlbumInfoData(artistName: artistName, albumName: albumName);
    }

    // Mantém tradução salva se o resumo original não mudou.
    final sameSummary = cached != null &&
        cached.summary != null &&
        cached.summary == remote.summary;
    final keptTranslation = sameSummary ? cached.translatedPt : null;
    final keptTranslatedAt = sameSummary ? cached.translatedAt : null;

    await _db.into(_db.albumInfos).insertOnConflictUpdate(
          AlbumInfosCompanion(
            albumKey: Value(key),
            artistName: Value(artistName),
            albumName: Value(albumName),
            summary: Value(remote.summary),
            translatedPt: Value(keptTranslation),
            translatedAt: Value(keptTranslatedAt),
            tagsJson: Value(jsonEncode(remote.tags)),
            listeners: Value(remote.listeners),
            playcount: Value(remote.playcount),
            source: Value(remote.source),
            sourceUrl: Value(remote.sourceUrl),
            fetchedAt: Value(DateTime.now()),
          ),
        );

    return AlbumInfoData(
      artistName: remote.artistName,
      albumName: remote.albumName,
      summary: remote.summary,
      translatedPt: keptTranslation,
      tags: remote.tags,
      listeners: remote.listeners,
      playcount: remote.playcount,
      source: remote.source,
      sourceUrl: remote.sourceUrl,
    );
  }

  /// Salva a tradução em português de uma biografia de artista no cache.
  Future<void> saveArtistTranslation(
    String artistName,
    String translatedPt,
  ) async {
    final key = _normalizeKey(artistName);
    await (_db.update(_db.artistBios)..where((b) => b.artistKey.equals(key)))
        .write(
      ArtistBiosCompanion(
        translatedPt: Value(translatedPt),
        translatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Salva a tradução em português do resumo de um álbum no cache.
  Future<void> saveAlbumTranslation(
    String artistName,
    String albumName,
    String translatedPt,
  ) async {
    final key = '${_normalizeKey(artistName)}::${_normalizeKey(albumName)}';
    await (_db.update(_db.albumInfos)..where((a) => a.albumKey.equals(key)))
        .write(
      AlbumInfosCompanion(
        translatedPt: Value(translatedPt),
        translatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<_LastFmArtistResult?> _fetchLastFmArtist(
    String artistName,
    String apiKey,
  ) async {
    final pt = await _callLastFmArtist(artistName, apiKey, lang: 'pt');
    if (pt == null) return null;
    if (pt.bioText != null && pt.bioText!.isNotEmpty) return pt;

    // Fallback para inglês se o texto em português vier vazio.
    final en = await _callLastFmArtist(artistName, apiKey, lang: 'en');
    if (en == null) return pt;
    return _LastFmArtistResult(
      bioText: (en.bioText != null && en.bioText!.isNotEmpty)
          ? en.bioText
          : pt.bioText,
      tags: pt.tags.isNotEmpty ? pt.tags : en.tags,
      listeners: pt.listeners ?? en.listeners,
      playcount: pt.playcount ?? en.playcount,
      similar: pt.similar.isNotEmpty ? pt.similar : en.similar,
      url: en.url ?? pt.url,
    );
  }

  Future<_LastFmArtistResult?> _callLastFmArtist(
    String artistName,
    String apiKey, {
    required String lang,
  }) async {
    try {
      final uri = Uri.https('ws.audioscrobbler.com', '/2.0/', {
        'method': 'artist.getinfo',
        'artist': artistName,
        'api_key': apiKey,
        'lang': lang,
        'format': 'json',
        'autocorrect': '1',
      });
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body) as Map<String, dynamic>;
      final artist = root['artist'];
      if (artist is! Map<String, dynamic>) return null;

      final stats = artist['stats'] as Map<String, dynamic>?;
      final listeners = int.tryParse('${stats?['listeners'] ?? ''}');
      final playcount = int.tryParse('${stats?['playcount'] ?? ''}');

      final tagsList = <String>[];
      final rawTags = (artist['tags'] as Map<String, dynamic>?)?['tag'];
      if (rawTags is List) {
        for (final item in rawTags) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] as String?)?.trim().toLowerCase();
            if (name != null && name.isNotEmpty && !tagsList.contains(name)) {
              tagsList.add(name);
              if (tagsList.length >= _maxTags) break;
            }
          }
        }
      }

      final similarList = <String>[];
      final rawSimilar =
          (artist['similar'] as Map<String, dynamic>?)?['artist'];
      if (rawSimilar is List) {
        for (final item in rawSimilar) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] as String?)?.trim();
            if (name != null && name.isNotEmpty) {
              similarList.add(name);
              if (similarList.length >= _maxSimilar) break;
            }
          }
        }
      }

      final bio = artist['bio'] as Map<String, dynamic>?;
      final rawContent = (bio?['content'] as String?) ??
          (bio?['summary'] as String?) ??
          '';
      final cleaned = cleanLastFmText(rawContent);

      return _LastFmArtistResult(
        bioText: cleaned.isEmpty ? null : cleaned,
        tags: tagsList,
        listeners: listeners,
        playcount: playcount,
        similar: similarList,
        url: artist['url'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Future<AlbumInfoData?> _fetchLastFmAlbum(
    String artistName,
    String albumName,
    String apiKey,
  ) async {
    final pt = await _callLastFmAlbum(artistName, albumName, apiKey, lang: 'pt');
    if (pt == null) return null;
    if (pt.hasSummary) return pt;

    final en = await _callLastFmAlbum(artistName, albumName, apiKey, lang: 'en');
    if (en == null) return pt;
    return AlbumInfoData(
      artistName: artistName,
      albumName: albumName,
      summary: en.hasSummary ? en.summary : pt.summary,
      tags: pt.tags.isNotEmpty ? pt.tags : en.tags,
      listeners: pt.listeners ?? en.listeners,
      playcount: pt.playcount ?? en.playcount,
      source: AppStrings.bioSourceLastfm,
      sourceUrl: en.sourceUrl ?? pt.sourceUrl,
    );
  }

  Future<AlbumInfoData?> _callLastFmAlbum(
    String artistName,
    String albumName,
    String apiKey, {
    required String lang,
  }) async {
    try {
      final uri = Uri.https('ws.audioscrobbler.com', '/2.0/', {
        'method': 'album.getinfo',
        'artist': artistName,
        'album': albumName,
        'api_key': apiKey,
        'lang': lang,
        'format': 'json',
        'autocorrect': '1',
      });
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body) as Map<String, dynamic>;
      final album = root['album'];
      if (album is! Map<String, dynamic>) return null;

      final listeners = int.tryParse('${album['listeners'] ?? ''}');
      final playcount = int.tryParse('${album['playcount'] ?? ''}');

      final tagsList = <String>[];
      final rawTags = (album['tags'] as Map<String, dynamic>?)?['tag'];
      if (rawTags is List) {
        for (final item in rawTags) {
          if (item is Map<String, dynamic>) {
            final name = (item['name'] as String?)?.trim().toLowerCase();
            if (name != null && name.isNotEmpty && !tagsList.contains(name)) {
              tagsList.add(name);
              if (tagsList.length >= _maxTags) break;
            }
          }
        }
      } else if (rawTags is Map<String, dynamic>) {
        final name = (rawTags['name'] as String?)?.trim().toLowerCase();
        if (name != null && name.isNotEmpty) tagsList.add(name);
      }

      final wiki = album['wiki'] as Map<String, dynamic>?;
      final rawSummary = (wiki?['summary'] as String?) ?? '';
      final cleaned = cleanLastFmText(rawSummary);

      return AlbumInfoData(
        artistName: artistName,
        albumName: albumName,
        summary: cleaned.isEmpty ? null : cleaned,
        tags: tagsList,
        listeners: listeners,
        playcount: playcount,
        source: AppStrings.bioSourceLastfm,
        sourceUrl: album['url'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  /// Verifica se um texto/descrição da Wikipedia realmente trata de música
  /// (banda, cantor, álbum, gênero etc.) para evitar artigos homônimos
  /// como divindades, cidades ou filmes (ex.: "Marduk").
  static bool isMusicExtract(String extract, {String? description}) {
    final hay = '${description ?? ''} $extract'.toLowerCase();
    const keywords = [
      'banda',
      'band',
      'músic',
      'music',
      'álbum',
      'album',
      'cantor',
      'cantora',
      'singer',
      'rapper',
      'metal',
      'rock',
      'punk',
      'jazz',
      'hip hop',
      'hip-hop',
      'discografia',
      'discography',
      'gravadora',
      'record label',
      'vocalista',
      'guitarrista',
      'baterista',
      'baixista',
      'compositor',
      'songwriter',
      'dj ',
      'turnê',
      'single',
      'estúdio',
      'studio album',
      'musical',
      'dupla sertaneja',
      'grupo de ',
      'trio ',
      'quarteto',
      'orquestra',
      'orchestra',
    ];
    for (final k in keywords) {
      if (hay.contains(k)) return true;
    }
    return false;
  }

  /// Consulta TheAudioDB (base 100% dedicada a artistas musicais, chave pública gratuita 123).
  Future<_AudioDbResult?> _fetchTheAudioDbArtist(String artistName) async {
    try {
      final uri = Uri.https(
        'www.theaudiodb.com',
        '/api/v1/json/123/search.php',
        {'s': artistName.trim()},
      );
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body);
      if (root is! Map<String, dynamic>) return null;
      final artists = root['artists'];
      if (artists is! List || artists.isEmpty) return null;
      final first = artists.first;
      if (first is! Map<String, dynamic>) return null;

      // Confere se o nome retornado corresponde ao artista pedido.
      final foundName = (first['strArtist'] as String?)?.trim() ?? '';
      if (foundName.isEmpty) return null;

      final bioPt = (first['strBiographyPT'] as String?)?.trim() ?? '';
      final bioEn = (first['strBiographyEN'] as String?)?.trim() ?? '';
      final bio = bioPt.isNotEmpty ? bioPt : bioEn;

      final tags = <String>[];
      for (final raw in [
        first['strGenre'] as String?,
        first['strStyle'] as String?,
      ]) {
        final t = raw?.trim().toLowerCase();
        if (t != null && t.isNotEmpty && t != '...' && !tags.contains(t)) {
          tags.add(t);
        }
      }

      final thumb = (first['strArtistThumb'] as String?)?.trim();
      final artistId = (first['idArtist'] as String?)?.trim();
      final url = (artistId != null && artistId.isNotEmpty)
          ? 'https://www.theaudiodb.com/artist/$artistId'
          : null;

      if (bio.isEmpty && (thumb == null || thumb.isEmpty)) return null;
      return _AudioDbResult(
        bioText: bio.isEmpty ? null : bio,
        tags: tags,
        imageUrl: (thumb != null && thumb.isNotEmpty) ? thumb : null,
        url: url,
      );
    } catch (_) {
      return null;
    }
  }

  Future<_WikiResult?> _fetchWikipediaSummary(String artistName) async {
    final name = artistName.trim();
    if (name.isEmpty) return null;

    // 1. Busca case-insensitive na Wikipedia PT e EN com termos musicais.
    // Resolve tags em MAIÚSCULAS (ex.: "MARDUK", "ARMAGEDDA") e homônimos.
    final searchedPt = await _searchWikipediaMusicTitle(
      'pt.wikipedia.org',
      name,
      musicHint: 'banda',
    );
    if (searchedPt != null) return searchedPt;

    final searchedEn = await _searchWikipediaMusicTitle(
      'en.wikipedia.org',
      name,
      musicHint: 'band',
    );
    if (searchedEn != null) return searchedEn;

    // 2. Fallback para o título direto SOMENTE se o artigo for sobre música.
    final pt = await _callWikipedia('pt.wikipedia.org', name);
    if (pt != null &&
        pt.extract.isNotEmpty &&
        isMusicExtract(pt.extract, description: pt.description)) {
      return pt;
    }
    final en = await _callWikipedia('en.wikipedia.org', name);
    if (en != null &&
        en.extract.isNotEmpty &&
        isMusicExtract(en.extract, description: en.description)) {
      return en;
    }
    return null;
  }

  /// Usa a API oficial de busca da Wikipedia (case-insensitive) para localizar
  /// o artigo exato da banda/artista e então busca o resumo completo.
  Future<_WikiResult?> _searchWikipediaMusicTitle(
    String host,
    String artistName, {
    required String musicHint,
  }) async {
    try {
      final uri = Uri.https(host, '/w/api.php', {
        'action': 'query',
        'list': 'search',
        'srsearch': '"$artistName" $musicHint',
        'format': 'json',
        'srlimit': '5',
      });
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body);
      if (root is! Map<String, dynamic>) return null;
      final results =
          (root['query'] as Map<String, dynamic>?)?['search'] as List?;
      if (results == null || results.isEmpty) return null;

      final normArtist = artistName.toLowerCase();
      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final title = (item['title'] as String?)?.trim() ?? '';
        if (title.isEmpty) continue;
        final lowerTitle = title.toLowerCase();
        // Aceita apenas títulos que começam com o nome do artista (ex.:
        // "Marduk (banda)", "Marduk (band)", "Armagedda") para não puxar
        // artigos de álbuns ou outras bandas.
        final exactOrDisambig = lowerTitle == normArtist ||
            lowerTitle.startsWith('$normArtist (');
        if (!exactOrDisambig) continue;

        final summary = await _callWikipedia(host, title);
        if (summary != null &&
            summary.extract.isNotEmpty &&
            isMusicExtract(summary.extract, description: summary.description)) {
          return summary;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<_WikiResult?> _callWikipedia(String host, String title) async {
    try {
      // Nota: Uri.https já faz percent-encoding do path; não usar
      // Uri.encodeComponent aqui para evitar double-encoding de acentos.
      final pathTitle = title.trim().replaceAll(' ', '_');
      final uri = Uri.https(host, '/api/rest_v1/page/summary/$pathTitle');
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      // Ignora páginas de desambiguação sem conteúdo útil.
      if (data['type'] == 'disambiguation') return null;

      final extract = (data['extract'] as String?)?.trim() ?? '';
      final description = (data['description'] as String?)?.trim();
      final thumb =
          (data['thumbnail'] as Map<String, dynamic>?)?['source'] as String?;
      final pageUrl = ((data['content_urls'] as Map<String, dynamic>?)?[
              'desktop'] as Map<String, dynamic>?)?['page'] as String?;

      if (extract.isEmpty && thumb == null) return null;
      return _WikiResult(
        extract: extract,
        description: description,
        thumbnailUrl: thumb,
        pageUrl: pageUrl,
      );
    } catch (_) {
      return null;
    }
  }

  /// Consulta MusicBrainz (enciclopédia aberta de música) para bandas que não
  /// têm biografia em texto no Last.fm/TheAudioDB/Wikipedia.
  Future<_MusicBrainzResult?> _fetchMusicBrainzArtist(String artistName) async {
    try {
      final clean = artistName.trim().replaceAll('"', '');
      if (clean.isEmpty) return null;
      final uri = Uri.https('musicbrainz.org', '/ws/2/artist/', {
        'query': 'artist:"$clean"',
        'fmt': 'json',
        'limit': '3',
      });
      final res = await _client
          .get(
            uri,
            headers: const {
              'User-Agent': _userAgent,
              'Accept': 'application/json',
            },
          )
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body);
      if (root is! Map<String, dynamic>) return null;
      final artists = root['artists'];
      if (artists is! List || artists.isEmpty) return null;

      final normTarget = clean.toLowerCase();
      Map<String, dynamic>? best;
      for (final item in artists) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String?)?.trim().toLowerCase();
        if (name == normTarget) {
          best = item;
          break;
        }
      }
      best ??= artists.first as Map<String, dynamic>;

      final id = (best['id'] as String?)?.trim();
      final name = (best['name'] as String?)?.trim() ?? artistName;
      final type = (best['type'] as String?)?.trim();
      final country = (best['country'] as String?)?.trim();
      final areaName =
          ((best['area'] as Map<String, dynamic>?)?['name'] as String?)?.trim();
      final disambiguation = (best['disambiguation'] as String?)?.trim();
      final lifeSpan = best['life-span'] as Map<String, dynamic>?;
      final begin = (lifeSpan?['begin'] as String?)?.trim();
      final end = (lifeSpan?['end'] as String?)?.trim();
      final ended = lifeSpan?['ended'] == true;

      final tagsList = <String>[];
      final rawTags = best['tags'];
      if (rawTags is List) {
        for (final t in rawTags) {
          if (t is Map<String, dynamic>) {
            final tn = (t['name'] as String?)?.trim().toLowerCase();
            if (tn != null && tn.isNotEmpty && !tagsList.contains(tn)) {
              tagsList.add(tn);
              if (tagsList.length >= _maxTags) break;
            }
          }
        }
      }

      // Monta um resumo objetivo a partir dos dados estruturados do MusicBrainz.
      final parts = <String>[];
      final typePt = switch (type?.toLowerCase()) {
        'group' => 'Banda / grupo musical',
        'person' => 'Artista solo',
        'orchestra' => 'Orquestra',
        'choir' => 'Coral',
        _ => 'Artista musical',
      };
      parts.add('$name — $typePt');
      if (areaName != null && areaName.isNotEmpty) {
        parts.add('Origem: $areaName.');
      } else if (country != null && country.isNotEmpty) {
        parts.add('País: $country.');
      }
      if (begin != null && begin.isNotEmpty) {
        final period = (end != null && end.isNotEmpty)
            ? '$begin – $end'
            : (ended ? '$begin (encerrado)' : 'desde $begin');
        parts.add('Atividade: $period.');
      }
      if (disambiguation != null && disambiguation.isNotEmpty) {
        parts.add('Nota: $disambiguation.');
      }
      if (tagsList.isNotEmpty) {
        parts.add('Estilos: ${tagsList.join(', ')}.');
      }

      // Só devolve resumo se tiver pelo menos origem, período, nota ou estilo.
      final summary = parts.length > 1 ? parts.join(' ') : null;
      return _MusicBrainzResult(
        summary: summary,
        tags: tagsList,
        url: (id != null && id.isNotEmpty)
            ? 'https://musicbrainz.org/artist/$id'
            : null,
      );
    } catch (_) {
      return null;
    }
  }

  Future<String?> _fetchDeezerArtistImage(String artistName) async {
    try {
      final uri = Uri.https('api.deezer.com', '/search/artist', {
        'q': artistName,
        'limit': '1',
      });
      final res = await _client
          .get(uri, headers: const {'User-Agent': _userAgent})
          .timeout(_timeout);
      if (res.statusCode != 200) return null;

      final root = jsonDecode(res.body) as Map<String, dynamic>;
      final data = root['data'];
      if (data is! List || data.isEmpty) return null;
      final first = data.first;
      if (first is! Map<String, dynamic>) return null;
      final pic = (first['picture_big'] as String?) ??
          (first['picture_medium'] as String?);
      return (pic != null && pic.isNotEmpty) ? pic : null;
    } catch (_) {
      return null;
    }
  }

  static String _normalizeKey(String input) => input.trim().toLowerCase();

  static ArtistBioData _artistFromRow(ArtistBio row) => ArtistBioData(
        artistName: row.artistName,
        bioText: row.bioText,
        translatedPt: row.translatedPt,
        tags: _decodeStringList(row.tagsJson).take(_maxTags).toList(),
        listeners: row.listeners,
        playcount: row.playcount,
        similar: _decodeStringList(row.similarJson).take(_maxSimilar).toList(),
        imageUrl: row.imageUrl,
        source: row.source,
        sourceUrl: row.sourceUrl,
      );

  static AlbumInfoData _albumFromRow(AlbumInfo row) => AlbumInfoData(
        artistName: row.artistName,
        albumName: row.albumName,
        summary: row.summary,
        translatedPt: row.translatedPt,
        tags: _decodeStringList(row.tagsJson).take(_maxTags).toList(),
        listeners: row.listeners,
        playcount: row.playcount,
        source: row.source,
        sourceUrl: row.sourceUrl,
      );

  static List<String> _decodeStringList(String raw) {
    try {
      return (jsonDecode(raw) as List<dynamic>).cast<String>();
    } catch (_) {
      return const [];
    }
  }
}

class _LastFmArtistResult {
  const _LastFmArtistResult({
    required this.bioText,
    required this.tags,
    required this.listeners,
    required this.playcount,
    required this.similar,
    required this.url,
  });

  final String? bioText;
  final List<String> tags;
  final int? listeners;
  final int? playcount;
  final List<String> similar;
  final String? url;
}

class _AudioDbResult {
  const _AudioDbResult({
    required this.bioText,
    required this.tags,
    required this.imageUrl,
    required this.url,
  });

  final String? bioText;
  final List<String> tags;
  final String? imageUrl;
  final String? url;
}

class _WikiResult {
  const _WikiResult({
    required this.extract,
    this.description,
    required this.thumbnailUrl,
    required this.pageUrl,
  });

  final String extract;
  final String? description;
  final String? thumbnailUrl;
  final String? pageUrl;
}

class _MusicBrainzResult {
  const _MusicBrainzResult({
    required this.summary,
    required this.tags,
    required this.url,
  });

  final String? summary;
  final List<String> tags;
  final String? url;
}
