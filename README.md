<p align="center">
  <img src="assets/icone/icone-app.png" alt="Prumo Mobile Logo" width="112" />
</p>

<h1 align="center">Prumo Mobile</h1>

<p align="center">
  Player de música completo para Android feito em Flutter — reprodução offline e online, Mix de Playlist estilo DJ com DSP nativo, equalizador de 10 bandas, letras sincronizadas com tradução offline, biografias musicais, Last.fm e widget na tela inicial.
</p>

<p align="center">
  <a href="https://github.com/dunkeltrolll/prumo_mobile/releases/latest">
    <img src="https://img.shields.io/github/v/release/dunkeltrolll/prumo_mobile?label=release&color=F5C242&style=for-the-badge" alt="Última Release" />
  </a>
  <img src="https://img.shields.io/badge/Android-7.0%20a%2016%20(API%2024%E2%80%9336)-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android 7.0 a 16" />
  <img src="https://img.shields.io/badge/Flutter-3.x%20%2B%20Kotlin-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter + Kotlin" />
  <a href="LICENSE">
    <img src="https://img.shields.io/github/license/dunkeltrolll/prumo_mobile?color=7C5CFF&style=for-the-badge" alt="Licença MIT" />
  </a>
</p>

---

## Recursos

### Player & Áudio
- **Reprodução em segundo plano e tela bloqueada** com `AudioHandler` próprio e cartão de mídia Android (botões *Aleatório*, *Anterior*, *Play/Pausa*, *Próximo*, *Favoritar* e barra de progresso arrastável).
- **Cores dinâmicas por capa**: a tela cheia e a aba *Tocando* se adaptam automaticamente às cores reais do álbum (incluindo degradê preto/grafite fiel para capas preto e branco).
- **Equalizador de 10 bandas + Boost de som**: presets prontos, curvas personalizadas, *Bass Boost*, *Virtualizer* e reforço de volume nativo via Android `DynamicsProcessing` / `LoudnessEnhancer`.
- **Gapless e Crossfade global** configuráveis, além de **velocidade de reprodução (`0.5x` a `2.0x`)**, **Sleep Timer** com fade-out ou *"Fim da música"* e **Ouvir junto** (sessão sincronizada).

### Mix de Playlist (estilo DJ)
- **Análise automática de BPM e tom (roda Camelot)** com ordenação harmônica da playlist.
- **Editor interativo de transição**: ajuste visual das ondas, duração em compassos (`2`, `4`, `8`, `12 bars`), presets (*Fade*, *Rise*, *Blend*, *Overlap*, *Wave*, *Slam*), curvas de volume, **Bass Swap / EQ**, efeitos (*LPF*, *HPF*) e **Beatmatch (±6%)** com motor dual-deck nativo.
- **Mix automático fora de playlists**: opção nas configurações para aplicar transições inteligentes automaticamente em álbuns e na fila geral.

### Biblioteca & Playlists
- **Escaneamento rápido + scan incremental automático**: indexa pastas locais (`MP3`, `FLAC`, `AAC`, `M4A`, `OGG`, `OPUS`, `WAV`) com leitura de tags, capas e detecção silenciosa de arquivos novos ao abrir o app.
- **Playlists completas**: capa personalizada, descrição, ordenação/classificação, reordenação por arraste, aviso de faixa duplicada (*"Já adicionado"*), playlist automática **Tocados recentemente** e **importação/exportação `.m3u`**.
- **Editor de metadados e busca de capas online** direto pelo app.

### Letras & Biografia
- **Letras sincronizadas (LRC) e simples** com rolagem automática, **ajuste fino de sincronia (`-0,5s` / `+0,5s`)** e **tradução offline linha a linha para português** via Google ML Kit.
- **Biografia de artistas e álbuns**: busca inteligente em **Last.fm**, **TheAudioDB**, **Wikipédia** (com desambiguação musical case-insensitive) e **MusicBrainz**, além de atalhos diretos para **Metal Archives (Metallum)** e **Last.fm**.

### Explorar, Downloads & Perfil
- **Streaming e downloads online** (SoundCloud, incluindo suporte a HLS `.m3u8`, com fila persistente, opção *Baixar só no Wi-Fi* e integração automática na Biblioteca sem duplicatas).
- **Integração completa com Last.fm**: login web seguro (sem pedir senha), *Now Playing*, fila offline de scrobbles, sincronização automática periódica e importação de histórico.
- **Perfil & Retrospectiva**: tempo total ouvido, top artistas/álbuns/faixas, dia da semana que você mais ouve e gêneros em destaque.
- **Widget na tela inicial (`4×1`)**: capa do álbum, título, artista e controles *Anterior / Play-Pausa / Próximo* direto na home do Android.
- **Backup e restauração portáteis (`.prumobackup`)**: exportação consistente via SQLite `VACUUM INTO` com validação de integridade e rollback automático em caso de erro (sem expor chaves nem credenciais).

---

## Arquitetura

```text
[Flutter UI + Riverpod]
  ├─► Biblioteca & Playlists ──► SQLite (Drift, schema v12) + Scanner Incremental
  ├─► Letras & Biografias ─────► LRCLIB / ML Kit Offline / Last.fm / TheAudioDB / Wiki / MusicBrainz
  ├─► Explorar & Downloads ────► Streaming Online + Serviço Foreground (MediaStore)
  └─► PlayerService ───────────► PrumoAudioHandler (audio_service / MediaSession)
                                   ├─► Motor Dual-Deck (just_audio + Mix DSP + Beatmatch)
                                   ├─► Canal Kotlin Nativo (EQ 10 bandas + Sound Boost)
                                   └─► PrumoWidgetProvider (Widget Android 4×1)
```

---

## Requisitos

- **Android 7.0 (API 24)** até **Android 16 (API 36)**
- Permissões solicitadas sob demanda apenas para o que você usar (leitura de áudio local, notificações de mídia/download e acesso à internet para letras, biografias, Last.fm e streaming).

---

## Instalação

### Método recomendado — APK pronto

1. Acesse a aba **[Releases](https://github.com/dunkeltrolll/prumo_mobile/releases)** e baixe **`Prumo-Mobile-v1.1.0.apk`**.
2. Toque no arquivo baixado no celular e autorize a instalação de apps desconhecidos se o Android pedir.
3. Na primeira abertura, conceda a permissão de áudio e escolha a pasta onde ficam suas músicas.

> **Atualizando de uma versão anterior:** basta instalar o novo APK por cima — suas playlists, favoritos, histórico e configurações são preservados automaticamente. Recomenda-se exportar um backup em **Configurações → Backup e restauração** antes de grandes atualizações.

### Via `adb` (pelo PC)

```powershell
adb install -r Prumo-Mobile-v1.1.0.apk
```

---

## Compilar do código-fonte

```bash
git clone https://github.com/dunkeltrolll/prumo_mobile.git
cd prumo_mobile
flutter pub get
flutter build apk --release
```

O APK compilado será gerado em `build/app/outputs/flutter-apk/app-release.apk`.

---

## Licença

Distribuído sob a licença **MIT**. Veja [LICENSE](LICENSE) para mais detalhes.
