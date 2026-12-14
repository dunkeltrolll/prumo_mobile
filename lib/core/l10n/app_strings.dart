// Todos os textos da interface (pt-BR), centralizados para futura tradução.

abstract final class AppStrings {
  static const appName = 'Prumo';

  // Barra superior
  static const menu = 'Menu';
  static const listenTogether = 'Ouvir junto';
  static const comingSoon = 'em breve';
  static const listenTogetherSoon = 'Ouvir junto: em breve.';

  // Abas
  static const tabNowPlaying = 'Tocando';
  static const tabLibrary = 'Biblioteca';
  static const tabExplore = 'Explorar';
  static const tabLyrics = 'Letras';
  static const tabProfile = 'Perfil';

  // Menu
  static const addMusicFolder = 'Adicionar pasta de música...';
  static const sleepTimer = 'Timer para dormir';
  static const sleepTimerOptions = ['15 min', '30 min', '45 min', '60 min'];
  static const sleepTimerMinutes = [15, 30, 45, 60];
  static const sleepTimerEndOfTrack = 'Fim da música';
  static const sleepTimerInPrefix = 'Dormir em ';
  static const sleepTimerEndActive = 'Dormir no fim da música';
  static const sleepTimerFinished = 'Timer encerrado';
  static const settingsEllipsis = 'Configurações...';

  // Permissões e escaneamento
  static const pickFolderTitle = 'Escolha uma pasta de música';
  static const permissionTitle = 'Permissão necessária';
  static const permissionBody =
      'O Prumo precisa de permissão para acessar os arquivos de áudio do seu aparelho e montar sua biblioteca.';
  static const permissionOpenSettings = 'Abrir configurações';
  static const permissionTryAgain = 'Permitir';
  static const cancel = 'Cancelar';
  static const scanningTitle = 'Escaneando músicas...';
  static const scanningPreparing = 'Procurando arquivos de áudio...';
  static const scanEmpty = 'Nenhum arquivo de áudio suportado encontrado nessa pasta.';
  static const scanDonePrefix = 'Faixas importadas: ';
  static const scanError = 'Não foi possível ler a pasta selecionada.';

  // Biblioteca
  static const searchHint = 'Buscar faixas, artistas, álbuns...';
  static const playAll = 'Tocar tudo';
  static const play = 'Tocar';
  static const shuffle = 'Aleatório';
  static const favorites = 'Favoritos';
  static const filterAll = 'Tudo';
  static const filterLocalOnly = 'Só no aparelho';
  static const modeArtists = 'Artistas';
  static const modePlaylists = 'Playlists';
  static const newPlaylist = 'Nova playlist';
  static const newPlaylistEllipsis = 'Nova playlist...';
  static const playlistNameHint = 'Nome da playlist';
  static const create = 'Criar';
  static const rename = 'Renomear';
  static const delete = 'Apagar';
  static const renamePlaylist = 'Renomear playlist';
  static const deletePlaylistTitle = 'Apagar playlist?';
  static const deletePlaylistBody =
      'A playlist será removida, mas suas músicas continuam na biblioteca.';
  static const automaticPlaylists = 'Automáticas';
  static const autoMostPlayed = 'Mais tocadas';
  static const autoMostPlayedMonth = 'Mais tocadas no mês';
  static const autoRecentlyAdded = 'Adicionadas recentemente';
  static const autoNeverPlayed = 'Nunca tocadas';
  static const autoFavorites = 'Favoritas';
  static const playlistEmpty = 'Esta playlist ainda não tem faixas.';
  static const addedToPlaylist = 'Adicionada à playlist.';
  static const removedFromPlaylist = 'Removida da playlist.';
  static const removeFromPlaylist = 'Remover da playlist';

  // Menu da faixa (long-press)
  static const playNext = 'Tocar a seguir';
  static const playNextToast = 'Vai tocar a seguir';
  static const addToPlaylist = 'Adicionar à playlist';
  static const favorite = 'Favoritar';
  static const unfavorite = 'Desfavoritar';
  static const properties = 'Propriedades';
  static const propertiesEllipsis = 'Propriedades...';

  // Editor de Propriedades
  static const cover = 'Capa';
  static const changeCover = 'Trocar capa...';
  static const searchOnline = 'Buscar online';
  static const remove = 'Remover';
  static const fieldTitle = 'Título';
  static const fieldArtist = 'Artista';
  static const fieldAlbum = 'Álbum';
  static const fieldAlbumArtist = 'Artista do álbum';
  static const fieldYear = 'Ano';
  static const fieldTrack = 'Faixa';
  static const fieldDisc = 'Disco';
  static const fieldFile = 'Arquivo';
  static const fieldFormat = 'Formato';
  static const fieldPlayCount = 'Vezes tocada';
  static const propertiesSaved = 'Propriedades salvas.';

  // Letras
  static const lyricsHeaderLabel = 'Letra';
  static const lyricsSearching = 'Buscando letra...';

  // Biografia
  static const biographyTitle = 'Biografia';
  static const bioArtistLabel = 'Artista';
  static const bioAlbumLabel = 'Álbum';
  static const bioListeners = 'ouvintes';
  static const bioScrobbles = 'scrobbles';
  static const bioYourPlays = 'suas vezes';
  static const bioSimilarLabel = 'Parecidos';
  static const bioAboutPrefix = 'Sobre ';
  static const bioUnavailable = 'Sem biografia disponível.';
  static const bioAlbumUnavailable = 'Sem texto sobre este álbum.';
  static const bioSourceLastfm = 'Last.fm';
  static const bioSourceWikipedia = 'Wikipedia';
  static const bioReadOnLastfm = 'Ler no Last.fm ↗';
  static const bioReadOnWikipedia = 'Ler na Wikipedia ↗';
  static const bioInfoTooltip = 'Biografia do artista';
  static const bioCcNoticePt =
      'Texto colaborativo disponível sob a licença Creative Commons BY-SA; podem existir termos adicionais.';
  static const bioTranslateButton = 'Traduzir para português';
  static const bioTranslating = 'Traduzindo...';
  static const bioTranslatedAuto = 'Traduzido automaticamente';
  static const bioViewOriginal = 'Ver original';
  static const bioViewTranslation = 'Ver tradução';
  static const bioDownloadModelTitle = 'Baixar modelo de tradução';
  static const bioDownloadModelBody =
      'Baixar o modelo de tradução (~30 MB)? Recomendado em Wi-Fi.';
  static const bioDownloadModelAction = 'Baixar';
  static const bioDownloadingModel = 'Baixando modelo de tradução...';
  static const bioTapToDownloadModel = 'Toque para baixar o modelo (~30 MB)';
  static const bioTranslateFailed = 'Não foi possível traduzir';
  static const bioLanguageUnsupported =
      'Idioma não suportado para tradução no aparelho.';
  static const playbackAutoTranslateBioTitle =
      'Traduzir biografias para português automaticamente';

  // Perfil
  static const profileDefaultName = 'Meu perfil';
  static const profileNoPlaysYet =
      'Ainda sem execuções. Toque uma música por mais de 1 minuto para começar.';
  static const profileScrobbles = 'scrobbles';
  static const profileArtists = 'artistas';
  static const profileAlbums = 'álbuns';
  static const profileTracks = 'faixas';
  static const profilePerDay = 'por dia';
  static const profileRetrospective = 'Retrospectiva';
  static const profileRetrospectiveSoon = 'Retrospectiva: em breve.';
  static const profileConnectLastfm = 'Conectar ao Last.fm';
  static const profileOpenLastfm = 'Abrir no Last.fm ↗';
  static const profileListeningChartTitle = 'Sua escuta · últimos 12 meses';
  static const profileFavoritesTitle = 'Seus favoritos';
  static const profilePeriod7Days = '7 dias';
  static const profilePeriodMonth = 'Mês';
  static const profilePeriodYear = 'Ano';
  static const profilePeriodAllTime = 'Sempre';
  static const profileTopArtists = 'Artistas';
  static const profileTopAlbums = 'Álbuns';
  static const profileTopTracks = 'Faixas';
  static const profileEmptyPeriod = 'Nada tocado neste período.';
  static const profileRecentTracks = 'Últimas faixas';
  static const profileRecentEmpty = 'Nenhuma faixa tocada ainda.';
  static const profileLoadMore = 'Carregar mais';

  // Configurações > Last.fm
  static const lastfmProfileSection = 'Perfil';
  static const lastfmShowProfileTab = 'Mostrar a aba Perfil (Last.fm)';
  static const lastfmShowProfileDesc =
      'Seu perfil dentro do app: scrobbles, top do mês e favoritos.';
  static const lastfmAccountSection = 'Conta';
  static const lastfmNotConnected = 'Não conectado';
  static const lastfmConnectedAs = 'Conectado como ';
  static const lastfmConnect = 'Conectar';
  static const lastfmDisconnect = 'Desconectar';
  static const lastfmReconnectNotice = 'Reconecte ao Last.fm';
  static const lastfmMissingCredentials =
      'Preencha a Chave da API e o Segredo compartilhado antes de conectar.';
  static const lastfmAuthDialogTitle = 'Autorizar no Last.fm';
  static const lastfmAuthDialogBody =
      'O navegador foi aberto na página oficial do Last.fm. Após aprovar o acesso, volte ao Prumo e toque em "Já autorizei".';
  static const lastfmAuthConfirmButton = 'Já autorizei';
  static const lastfmAuthSuccess = 'Conectado ao Last.fm!';
  static const lastfmAuthFailed =
      'Não foi possível concluir o login no Last.fm. Tente novamente.';
  static const lastfmDisconnectedToast = 'Desconectado do Last.fm.';
  static const lastfmImportDialogTitle = 'Importando contagens...';
  static const lastfmImportConnectFirst =
      'Conecte sua conta do Last.fm antes de importar contagens.';
  static const lastfmImportDonePrefix = 'Contagens atualizadas: ';
  static const lastfmImportCancelledPrefix = 'Importação cancelada. Atualizadas até aqui: ';
  static const lastfmImportError =
      'Não foi possível importar as contagens do Last.fm.';
  static const lastfmPendingQueuePrefix = 'Scrobbles na fila offline: ';
  static const lastfmScrobbleSection = 'Scrobble';
  static const lastfmStopScrobbles = 'Parar scrobbles';
  static const lastfmStopScrobblesDesc =
      'Chave geral: ligada, nada é enviado ao Last.fm (nem scrobble nem "tocando agora"). A contagem local continua.';
  static const lastfmSendOnPlay = 'Enviar scrobble ao contar a execução';
  static const lastfmPause16h = 'Pausar scrobbles ao passar de 16h de escuta em 24h';
  static const lastfmPause16hDesc = 'Protege a conta de parecer bot.';
  static const lastfmCountSourceSection = 'Contagem exibida';
  static const lastfmCountLocal = 'Do app (local)';
  static const lastfmCountImported = 'Do Last.fm (importada)';
  static const lastfmBatchSizeSection = 'Tamanho do "Carregar mais" do Perfil';
  static const lastfmPerBatch = 'por lote';
  static const lastfmImportSection = 'Importar contagens';
  static const lastfmImportButton = 'Importar do Last.fm...';
  static const lastfmCredentialsSection = 'Chave da API e segredo';
  static const lastfmApiKeyLabel = 'Chave da API';
  static const lastfmApiSecretLabel = 'Segredo compartilhado';
  static const lastfmCredentialsHelp = 'Crie em last.fm/api/account/create';
  static const playbackLastfmMovedNote =
      'A chave do Last.fm agora fica em Configurações > Last.fm.';

  // Configurações > Reprodução
  static const playbackCountAfterSection = 'Contar execução após';
  static const playbackCountSeconds = 'Segundos';
  static const playbackCountPercent = 'Porcentagem da faixa';
  static const playbackCountSecondsDesc =
      'A faixa conta como tocada depois desse tempo (5–600; padrão 60 s).';
  static const playbackCountPercentDesc =
      'A faixa conta como tocada ao atingir essa porcentagem (10–100%; padrão 50%).';
  static const playbackShuffleSection = 'Aleatório';
  static const playbackShuffleTrack = 'Por faixa';
  static const playbackShuffleAlbum = 'Por álbum';
  static const playbackShuffleArtist = 'Por artista';
  static const playbackShuffleDesc =
      'Por álbum/artista: toca o álbum (ou a discografia) inteiro em ordem e só depois sorteia o próximo.';
  static const playbackReplayGainSection = 'ReplayGain';
  static const playbackReplayGainOff = 'Desligado';
  static const playbackReplayGainTrack = 'Ganho por faixa';
  static const playbackReplayGainAlbum = 'Ganho por álbum';
  static const playbackReplayGainDesc =
      'Iguala o volume entre as músicas usando as tags ReplayGain do arquivo quando existem. Sem tag, o volume não é alterado. Os picos são limitados para não distorcer.';
  static const propertiesReplayGainLabel = 'ReplayGain';
  static const propertiesReplayGainNone = 'Sem tags no arquivo';
  static const playbackGaplessSection = 'Sem pausas';
  static const playbackGaplessTitle =
      'Reprodução gapless (sem silêncio entre faixas)';
  static const playbackGaplessDesc =
      'Pré-carrega a próxima faixa para álbuns ao vivo e mixados tocarem sem corte.';
  static const playbackCrossfadeSection = 'Crossfade';
  static const playbackCrossfadeDesc =
      'O fim de uma música vai sumindo enquanto a próxima entra.';
  static const playbackRestoreSection = 'Abrir na última música';
  static const playbackRestoreTitle =
      'Restaurar a última música e a fila ao abrir';
  static const playbackRestoreDesc =
      'Ao abrir, a faixa anterior volta carregada e pausada, com a mesma fila.';

  // Configurações > Reprodução (Ouvir online - 22-config-reproducao-3.png)
  static const playbackOnlineSection = 'Ouvir online';
  static const playbackOnlineTitle = 'Ouvir online (aba Explorar)';
  static const playbackOnlineDesc =
      'Busca e toca músicas que você não tem, do YouTube Music e do SoundCloud, sem baixar. Favoritar ou pôr numa playlist guarda a faixa na Biblioteca com uma nuvem. Desligado, a aba some e as faixas online ficam ocultas.';
  static const playbackOnlineWifiOnlyTitle = 'Ouvir online só no Wi-Fi';
  static const playbackDownloadWifiOnlyTitle = 'Baixar só no Wi-Fi';

  // Aba Explorar (19-explorar.png e 20-explorar-menu.png)
  static const exploreSearchHint = 'Buscar no YouTube Music e SoundCloud...';
  static const exploreFilterAll = 'Tudo';
  static const exploreFilterYoutube = 'YouTube';
  static const exploreFilterSoundCloud = 'SoundCloud';
  static const exploreBecauseYouListen = 'Porque você ouve ';
  static const exploreMoreFrom = 'Mais de ';
  static const exploreNoHistory =
      'Ouça algumas músicas para eu sugerir novidades. Ou busque acima.';
  static const exploreNoInternet =
      'Sem conexão com a internet no momento.';
  static const exploreNoInternetHint =
      'Conecte-se à internet para explorar músicas online.';
  static const exploreWifiOnlyBlocked =
      'Ouvir online está configurado para funcionar só no Wi-Fi.';
  static const exploreNoResults = 'Nenhum resultado encontrado.';
  static const exploreYoutubeUnavailable =
      'YouTube indisponível agora. Tente de novo mais tarde.';
  static const exploreSoundCloudUnavailable =
      'SoundCloud indisponível agora. Tente de novo mais tarde.';
  static const exploreTrackUnavailable =
      'Esta faixa não está disponível para reprodução online.';
  static const exploreSoundCloudPreviewOnly =
      'Faixa indisponível no SoundCloud (somente prévia).';
  static const exploreNoInternetTrack =
      'Sem internet para ouvir esta faixa.';
  static const exploreDownloadToDevice = 'Baixar para o aparelho';
  static const exploreDownloadSoon =
      'Baixar para o aparelho chega na Parte 2 da Etapa 6.';
  static const exploreAddedToFavorites = 'Salva nos Favoritos (online).';
  static const exploreRemovedFromFavorites = 'Removida dos Favoritos.';
  static const exploreLoadingStream = 'Carregando faixa online...';
  static const exploreTryAgain = 'Tentar novamente';
  static const sourceYoutube = 'YouTube';
  static const sourceSoundCloud = 'SoundCloud';

  // Configurações > Reprodução (Reprodução em segundo plano / Bateria)
  static const playbackBgSection = 'Reprodução em segundo plano';
  static const playbackBgDesc =
      'Para a música não parar com a tela apagada ou ao abrir outros aplicativos, o Prumo deve ficar sem restrição de bateria.';
  static const playbackBgAllowButton =
      'Permitir uso sem restrição de bateria';
  static const playbackBgAllowedBadge = 'Sem restrição';
  static const playbackBgRestrictedBadge = 'Restrito';
  static const playbackBgSamsungTip =
      'Samsung: Configurações > Bateria > Limites de uso em segundo plano > Apps que nunca dormem > adicione o Prumo.';

  // Permissão de notificação e dica única de bateria
  static const notifPermTitle = 'Mostrar controles de música';
  static const notifPermBody =
      'O Prumo usa a notificação de mídia para mostrar capa e controles na tela de bloqueio e manter a música tocando em segundo plano.';
  static const notifPermAllow = 'Permitir';
  static const notifPermNotNow = 'Agora não';
  static const notifPermDeniedHint =
      'Sem permissão de notificação, os controles na tela de bloqueio ficam ocultos. Você pode ativar depois em Configurações do aparelho > Aplicativos > Prumo > Notificações.';
  static const batteryTipTitle = 'Evite que o sistema pare a música';
  static const batteryTipBody =
      'Para ouvir com a tela bloqueada sem interrupções, libere o Prumo das restrições de bateria em Configurações > Reprodução.';
  static const batteryTipOpenSettings = 'Abrir ajuste';
  static const batteryTipDismiss = 'Entendi';

  // Configurações > Visual (Cartão da música)
  static const musicCardHeader = 'Cartão da música';
  static const musicCardYear = 'Ano';
  static const musicCardCodec = 'Codec';
  static const musicCardBitrate = 'Taxa de bits / amostragem';
  static const musicCardPlayCount = 'Vezes tocada';

  // Configurações > Avançado
  static const advancedEqSection = 'Equalizador';
  static const advancedEqEnable = 'Ativar o equalizador';
  static const advancedEqPreset = 'Preset';
  static const advancedEqCustomPreset = 'Personalizado';
  static const advancedEqPreAmpPrefix = 'Pré-amp: ';
  static const advancedEqPreAmpSuffix = ' dB (auto)';
  static const advancedEqDesc =
      '10 bandas (±12 dB) aplicadas no motor de áudio. O pré-amp compensa o maior reforço para não distorcer; duplo toque zera a banda.';
  static const advancedEqLimitedPrefix =
      'Este aparelho usa equalizador de ';
  static const advancedEqLimitedSuffix =
      ' bandas; as 10 bandas são aproximadas.';
  static const advancedEqUnavailable =
      'Equalizador indisponível neste aparelho.';
  static const advancedCacheSection = 'Cache de imagens';
  static const advancedCacheOccupied = 'Espaço ocupado: ';
  static const advancedCacheClear = 'Limpar cache';
  static const advancedCacheCleared = 'Cache de imagens limpo.';
  static const advancedCacheNote =
      'Limpa apenas arquivos temporários de cache. Banco, capas das músicas, biografias, letras e traduções não são apagados.';
  static const advancedLanguageSection = 'Idioma';
  static const advancedLangPtBr = 'Português (Brasil)';
  static const advancedLangEn = 'English';
  static const advancedLangCurrent = 'atual';

  // Configurações > Sobre
  static const aboutTagline = 'Versão Android do Prumo Player.';
  static const aboutVersionPrefix = 'Versão ';
  static const aboutLicenses = 'Licenças de código aberto';

  // Configurações > Reprodução (página mínima)
  static const playbackLyricsSection = 'Letras';
  static const playbackFetchLyricsTitle =
      'Buscar letra online quando não houver local';
  static const playbackFetchLyricsDesc =
      'Procura no LRCLIB por artista, título, álbum e duração; a letra encontrada fica guardada no app.';
  static const playbackBioSection = 'Biografia';
  static const playbackFetchBioTitle =
      'Buscar biografia online (Last.fm/Wikipedia)';
  static const playbackLastfmKeyLabel = 'Chave da API do Last.fm';
  static const playbackLastfmKeyHint = 'Opcional';
  static const playbackLastfmKeyHelp =
      'Sem chave, a biografia usa só a Wikipedia.';

  // Configurações > Biblioteca
  static const foldersHeader = 'Pastas de música';
  static const foldersEmpty = 'Nenhuma pasta adicionada ainda.';
  static const addFolder = 'Adicionar pasta...';
  static const rescanAll = 'Reescanear tudo';
  static const removeFolderTitle = 'Remover pasta da biblioteca?';
  static const removeFolderBody =
      'As faixas desta pasta serão removidas da biblioteca. Nenhum arquivo será apagado do aparelho.';
  static const folderRemoved = 'Pasta removida da biblioteca.';
  static const rescanDonePrefix = 'Reescaneamento concluído: ';

  static const searchSectionArtists = 'Artistas';
  static const searchSectionAlbums = 'Álbuns';
  static const searchSectionTracks = 'Faixas';
  static const favoritesEmpty = 'Nenhuma faixa favorita ainda.';
  static const favoritesEmptyHint =
      'Toque no coração na tela Tocando para favoritar uma faixa.';
  static const unknownArtist = 'Artista desconhecido';
  static const unknownAlbum = 'Álbum desconhecido';
  static const sourceLocal = 'Local';
  static const noSearchResults = 'Nenhuma faixa encontrada para a busca.';

  // Tela Tocando
  static const nowPlayingLabel = 'Tocando agora';
  static const queueTooltip = 'Fila';
  static const shuffleTooltip = 'Aleatório';
  static const previousTooltip = 'Anterior';
  static const playTooltip = 'Tocar';
  static const pauseTooltip = 'Pausar';
  static const nextTooltip = 'Próxima';
  static const repeatTooltip = 'Repetir';
  static const favoriteTooltip = 'Favoritar';

  // Fila
  static const queueTitle = 'Fila';
  static const upNextLabel = 'A seguir';
  static const dragToReorder = '· arraste para reordenar';
  static const save = 'Salvar';
  static const savePlaylistSoon = 'Salvar como playlist chega na próxima etapa.';

  // Configurações
  static const settings = 'Configurações';
  static const sectionVisual = 'Visual';
  static const sectionPlayback = 'Reprodução';
  static const sectionLibrary = 'Biblioteca';
  static const sectionDownloader = 'Downloader';
  static const sectionLastfm = 'Last.fm';

  // Configurações > Downloader (21-downloader-config.png)
  static const downloaderHeader = 'Downloader (YouTube / SoundCloud)';
  static const downloaderFolderLabel = 'Pasta dos downloads';
  static const downloaderFolderValue = 'Música/Prumo Downloads';
  static const downloaderFormatLabel = 'Formato do áudio';
  static const downloaderFormatOriginal = 'Original (melhor disponível)';
  static const downloaderUnavailableAndroid = 'Indisponível no Android';
  static const downloaderFormatNote =
      'O YouTube entrega áudio comprimido: converter para FLAC/WAV não deixa lossless de verdade. No Android, o Prumo salva no formato original de melhor qualidade.';
  static const downloaderLinkHint = 'Cole o link do YouTube ou SoundCloud';
  static const downloaderAddQueue = 'Adicionar à fila';
  static const downloaderQueueEmpty =
      'Fila de downloads vazia — cole um link acima ou use "Baixar para o aparelho" no Explorar.';
  static const downloaderClearDone = 'Limpar concluídos';
  static const downloaderAddedToast = 'Adicionado à fila de downloads.';
  static const downloaderInvalidLink =
      'Link não reconhecido. Cole um link válido do YouTube ou SoundCloud.';
  static const downloaderNotAvailableForTrack = 'Não disponível para baixar.';
  static const downloaderInsufficientSpace =
      'Espaço livre insuficiente no aparelho.';
  static const downloaderStatusQueued = 'Na fila';
  static const downloaderStatusDownloading = 'Baixando...';
  static const downloaderStatusCompleted = 'Concluído';
  static const downloaderStatusWaitingWifi = 'Aguardando Wi-Fi';
  static const downloaderStatusCancelled = 'Cancelado';
  static const downloaderStatusFailed = 'Falhou';
  static const downloaderTimeoutPaused =
      'Pausado pelo limite do sistema. Toque em "Tentar de novo".';
  static const downloaderRetry = 'Tentar de novo';
  static const downloaderStoragePermDenied =
      'Permissão de armazenamento necessária para salvar na pasta Música.';
  static const sectionAdvanced = 'Avançado';
  static const sectionAbout = 'Sobre';
  static const sectionSoon = 'Esta seção chega em breve.';

  // Configurações > Visual
  // "Padrão" é o rótulo usado no desktop para o grupo de tema.
  static const themeHeader = 'Padrão';
  static const themeLight = 'Claro';
  static const themeLightDesc = 'Sempre claro';
  static const themeDark = 'Escuro';
  static const themeDarkDesc = 'Sempre escuro';
  static const themeAuto = 'Auto';
  static const themeAutoDesc = 'Claro de dia (6h–18h), escuro à noite';
  static const styleHeader = 'Estilo';
  static const styleNormal = 'Normal';
  static const styleNormalDesc = 'Fundo sólido do tema';
  static const styleBlurred = 'Capa desfocada';
  static const styleBlurredDesc = 'A capa desfocada vira o fundo (padrão)';
  static const accentHeader = 'Cor de destaque';
  static const accentFromCover = 'Da capa';
  static const accentHint =
      '"Da capa": a cor de cada álbum tinge o fundo. As outras trocam o roxo do app.';
  static const accentPurple = 'Roxo';
  static const accentBlue = 'Azul';
  static const accentOrange = 'Laranja';
  static const accentGreen = 'Verde';
  static const accentPink = 'Rosa';
  static const animationsHeader = 'Animações';
  static const animationsFull = 'Completas';
  static const animationsReduced = 'Reduzidas';

  // Estados vazios
  static const nothingPlaying = 'Nada tocando por enquanto.';
  static const nothingPlayingHint =
      'Adicione uma pasta de música pelo Menu para começar.';
  static const libraryEmpty = 'Sua biblioteca está vazia.';
  static const libraryEmptyHint =
      'Toque em Menu > Adicionar pasta de música...';
  static const exploreEmpty = 'Explorar chega em breve.';
  static const lyricsEmpty = 'Sem letra para esta faixa.';
  static const profileEmpty = 'Perfil chega em breve.';
  static const queueEmpty = 'Nada depois desta faixa.';

  // Configurações > Sobre > Registro de problemas
  static const problemLogSection = 'REGISTRO DE PROBLEMAS';
  static const problemLogTitle = 'Registro de problemas';
  static const problemLogDesc =
      'Guarda localmente os últimos erros do app para ajudar a diagnosticar falhas. '
      'Nenhuma chave, senha, link ou arquivo pessoal é gravado e nada é enviado para a internet.';
  static const problemLogCopy = 'Copiar relatório';
  static const problemLogClear = 'Limpar registro';
  static const problemLogCopied = 'Relatório copiado para a área de transferência.';
  static const problemLogCleared = 'Registro de problemas limpo.';
  static String problemLogCount(int count) {
    if (count == 0) return 'Nenhuma entrada registrada';
    if (count == 1) return '1 entrada registrada';
    return '$count entradas registradas';
  }

  // Configurações > Avançado > Backup e restauração
  static const backupSection = 'BACKUP E RESTAURAÇÃO';
  static const backupLastPrefix = 'Último backup: ';
  static const backupNever = 'Nunca';
  static const backupExportButton = 'Exportar backup...';
  static const backupRestoreButton = 'Restaurar backup...';
  static const backupPrivacyNote =
      'Inclui sua biblioteca, playlists, favoritos, histórico e configurações. '
      'Não inclui arquivos de música, capas em cache, filas em andamento nem '
      'chaves/sessão do Last.fm (você reconecta o Last.fm depois de restaurar).';
  static const backupReminderTitle = 'Hora de fazer um backup';
  static const backupReminderBody =
      'Faz mais de 30 dias desde o último backup (ou ainda não há um). '
      'Exporte uma cópia para proteger suas playlists, favoritos e histórico.';
  static const backupReminderDismiss = 'Dispensar';
  static const backupExportingTitle = 'Exportando backup...';
  static const backupExportingBody =
      'Gerando uma cópia segura dos seus dados. Aguarde sem fechar o app.';
  static const backupValidatingTitle = 'Validando backup...';
  static const backupValidatingBody =
      'Conferindo integridade do arquivo antes de alterar qualquer dado.';
  static const backupRestoringTitle = 'Restaurando backup...';
  static const backupRestoringBody =
      'Guardando cópia de segurança dos dados atuais e aplicando o backup. Aguarde.';
  static const backupSavedTitle = 'Backup salvo';
  static const backupConfirmTitle = 'Restaurar este backup?';
  static const backupConfirmWarning =
      'Isto substitui os dados atuais do app. Uma cópia de segurança dos dados '
      'atuais será guardada antes da troca para voltar automaticamente se algo falhar.';
  static const backupConfirmAction = 'Substituir e restaurar';
  static const backupErrorTitle = 'Não foi possível concluir';
  static const backupRestoredTitle = 'Backup restaurado!';
  static const backupRestoredReminder =
      'Reconecte o Last.fm (digite a chave da API e o segredo novamente em '
      'Configurações > Last.fm) e confira a pasta de músicas em '
      'Configurações > Biblioteca.';

  // Etapa 8 — Player em tela cheia e contexto de reprodução
  static const playingFromAlbum = 'Tocando do álbum';
  static const playingFromPlaylist = 'Tocando da playlist';
  static const playingFromArtist = 'Tocando do artista';
  static const playingFromFavorites = 'Tocando dos favoritos';
  static const playingFromLibrary = 'Tocando da Biblioteca';
  static const playingFromSearch = 'Tocando dos resultados da busca';
  static const playingFromExplore = 'Tocando do Explorar';
  static const fullPlayerCollapseTooltip = 'Recolher player';
  static const fullPlayerShareTooltip = 'Compartilhar';
  static const fullPlayerLyricsPreviewTitle = 'Prévia da letra';
  static const fullPlayerShowLyrics = 'Mostrar letra';
  static const fullPlayerAboutArtist = 'Sobre o artista';
  static const fullPlayerLastfmListenersSuffix = ' ouvintes no Last.fm';
  static const fullPlayerSeeMore = 'Veja mais';
  static const fullPlayerViewBio = 'Ver biografia';
  static const fullPlayerDiscoverPrefix = 'Conheça ';
  static const fullPlayerSongsByPrefix = 'Músicas de ';
  static const fullPlayerSimilarToPrefix = 'Parecidos com ';
  static const fullPlayerMenuEqualizer = 'Equalizador';
  static const fullPlayerMenuArtist = 'Ir para o artista';
  static const fullPlayerMenuAlbum = 'Ir para o álbum';
  static const fullPlayerMoreTooltip = 'Mais opções';
  static const fullPlayerQueueTooltip = 'Fila';
  static const fullPlayerAddedToDownloads = 'Adicionada à fila de downloads.';

  // Correções 1 — YouTube experimental e tratamento honesto de falhas online
  static const playbackYoutubeExperimentalTitle =
      'Tentar o YouTube (experimental)';
  static const playbackYoutubeExperimentalDesc =
      'O YouTube está bloqueando apps de terceiros no momento. '
      'O SoundCloud continua funcionando. Ligue só se quiser testar de novo.';
  static const exploreYoutubeDisabledChip = 'YouTube (indisponível)';
  static const exploreYoutubeBlockedNotice =
      'O YouTube está bloqueando apps de terceiros no momento. '
      'O SoundCloud continua funcionando.';
  static const onlinePlayFailedRetry = 'Tentar de novo';
  static const onlinePlayYoutubeFailed =
      'Não foi possível tocar esta faixa do YouTube. Tente de novo.';
  static const onlinePlaySoundCloudFailed =
      'Não foi possível tocar esta faixa do SoundCloud. Tente de novo.';
  static const exploreEmptySectionYoutube =
      'Nada do YouTube para este artista.';
  static const exploreEmptySectionSoundCloud =
      'Nada do SoundCloud para este artista.';
  static const exploreEmptySectionAll =
      'Nada encontrado para este artista.';

  // Mix de Playlist (estilo Spotify)
  static const mixButton = 'Mix';
  static const mixModeAuto = 'Automático';
  static const mixModeCustom = 'Personalizado';
  static const mixEnabledSnack = 'Mix ativado nesta playlist.';
  static const mixDisabledSnack = 'Mix desligado (suas transições foram mantidas).';
  static const mixSortHarmonic = 'Ordenar para Mix';
  static const mixSortedSnack = 'Playlist ordenada por BPM e harmonia.';
  static const mixAnalyzeTracks = 'Analisar BPM e tom';
  static const mixAnalyzingProgress = 'Analisando faixas...';
  static const mixAnalyzedDone = 'Análise de BPM e tom concluída.';
  static const mixEditorTitle = 'Editar transição';
  static const mixTabVolume = 'Volume';
  static const mixTabEq = 'EQ';
  static const mixTabEffects = 'Efeitos';
  static const mixDurationLabel = 'Duração da transição';
  static const mixBarsSuffix = ' compassos';
  static const mixCueOutLabel = 'Ponto de saída (faixa A)';
  static const mixCueInLabel = 'Ponto de entrada (faixa B)';
  static const mixTempoMatchTitle = 'Sincronizar BPM (±6%)';
  static const mixTempoMatchDesc =
      'Alinha o ritmo suavemente na emenda preservando o tom.';
  static const mixPreviewButton = 'Pré-ouvir';
  static const mixResetAuto = 'Automático';
  static const mixSavedSnack = 'Transição salva.';
  static const mixWaveformLoading = 'Calculando forma de onda...';
  static const mixWaveformOnlineNote =
      'Faixa online: crossfade de volume ativo (forma de onda apenas para arquivos locais).';
  static const mixFieldBpm = 'BPM';
  static const mixFieldKey = 'Tom (Camelot)';

  // Crossfade global (Configurações > Reprodução)
  static const playbackCrossfadeOff = 'Desligado';
  static const playbackCrossfadeActiveDesc =
      'Mistura suavemente o fim de uma faixa com o início da próxima. '
      'Playlists com o modo Mix ligado usam as transições do próprio Mix.';

  // Retrospectiva (Perfil)
  static const retrospectiveTitle = 'Sua Retrospectiva';
  static const retrospectivePeriod30d = 'Últimos 30 dias';
  static const retrospectivePeriodYear = 'Este ano';
  static const retrospectivePeriodAll = 'Todo o período';
  static const retrospectiveTotalPlays = 'Reproduções';
  static const retrospectiveListeningTime = 'Tempo ouvindo';
  static const retrospectiveTopArtist = 'Artista mais ouvido';
  static const retrospectiveTopAlbum = 'Álbum mais ouvido';
  static const retrospectiveTopTracks = 'Top 5 faixas';
  static const retrospectiveUniqueTracks = 'Faixas diferentes';
  static const retrospectiveShare = 'Compartilhar resumo';
  static const retrospectiveEmpty =
      'Ouça algumas músicas neste período para ver sua Retrospectiva.';

  // Busca de capa online (Propriedades)
  static const coverSearchTitle = 'Escolher capa online';
  static const coverSearchLoading = 'Buscando capas...';
  static const coverSearchEmpty = 'Nenhuma capa encontrada para esta faixa.';
  static const coverSearchApplied = 'Capa aplicada. Toque em Salvar para confirmar.';
}
