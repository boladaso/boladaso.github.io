<div align="center">

# 🎵 VinyUi Music

**Um cliente Spotify pessoal + player de música local — com editor de tags que grava de verdade no arquivo.**

*A personal Spotify client and local-music player for Android — with a tag editor that writes real metadata into your files.*

🇧🇷 **Português** · 🇺🇸 [English summary](#english-summary)

| | |
|---|---|
| **Versão** | 1.0 (versionCode 1) |
| **Pacote** | `com.azeitao.vinyuimusic` |
| **Repositório** | `vinyuimusic` |
| **Android** | 8.0+ (minSdk 26) |
| **Stack** | Kotlin · Jetpack Compose · Hilt · Media3/ExoPlayer · Coroutines |
| **Site** | [boladaso.github.io/vinyuimusic](https://boladaso.github.io/vinyuimusic/) |

</div>

## 📸 Telas

<table>
  <tr>
    <td><img src="assets/screenshot-home.jpg" width="250" alt="Home"/></td>
    <td><img src="assets/screenshot-library.jpg" width="250" alt="Biblioteca"/></td>
    <td><img src="assets/screenshot-player.jpg" width="250" alt="Player"/></td>
  </tr>
  <tr align="center">
    <td><b>Home</b> — feed do Spotify, músicas do dispositivo e Wrapped</td>
    <td><b>Biblioteca</b> — histórico, locais, curtidas, downloads</td>
    <td><b>Player</b> — faixa local OPUS com capa embutida</td>
  </tr>
</table>

---

## ✨ Funcionalidades

### Conta e conteúdo do Spotify
- **Login pela conta real** (cookie `sp_dc`) — playlists, álbuns, artistas, músicas curtidas, biblioteca e histórico, tudo sincronizado com a conta
- **Home personalizada** — o feed real do Spotify (GQL `home`): "Jump back in", "Made for you", novas faixas, atalhos e artistas favoritos
- **Cache offline da Home** — o último feed fica salvo no aparelho: abrir sem internet mostra tudo com o aviso *"Sem conexão — feed salvo"*
- **Músicas deste dispositivo no topo da Home** — suas faixas locais lado a lado com as playlists do Spotify
- **Busca** unificada — faixas, álbuns, artistas e playlists
- **Letras** sincronizadas (com tradução), pré-visualização no player e tela cheia
- **Canvas** — o vídeo em loop da faixa como fundo do player
- **Wrapped** — retrospectiva do ano com suas estatísticas de audição

### Player
- Fila completa com tela própria, embaralhar, repetir, crossfade configurável
- **Mini player** fixo com capa, título/artista, `‹ play/pause ›` e tempos
- **Fila que sobrevive**: ao fechar e voltar, a fila inteira é restaurada na posição em que parou

### Música local — o diferencial
- **Importar** músicas e pastas pelo seletor de arquivos (SAF), com permissão persistente
- **Editor de tags completo** — escolha um resultado da busca do Spotify e grave:
  - título, artista, álbum, **ano, nº da faixa, nº do disco, gênero, artista do álbum e ISRC**, além da capa
  - **grava de verdade no arquivo**: ID3v2.3 (MP3) · Vorbis comment + PICTURE (FLAC) · `moov/udta/meta/ilst` (M4A) · OpusTags com `METADATA_BLOCK_PICTURE` (Ogg Opus/Vorbis) — com correção dos offsets de amostra em M4A e re-lacing com CRC em Ogg
  - **3 caminhos na hora de salvar**: só no app · cópia com tags em `Música/Spotui` · no arquivo original (com backup `.tagbak`, verificação relendo as tags e restauração se falhar)
- **Capa de fallback** via iTunes quando o arquivo não tem arte embutida
- **Compartilhar** envia o arquivo real, renomeado `Artista - Título.ext`

<img src="assets/screenshot-tag-editor.jpg" width="320" alt="Editor de tags"/>
<p align="center"><em>Editor de tags: busca no Spotify, escolhe o resultado e grava no arquivo</em></p>

### Streaming — várias fontes
- **Spotify Web** (conta premium) como engine principal
- **YouTube** como fallback quando a faixa não toca pelo Spotify
- **Soulseek** — FLAC **lossless**, com escolha de qualidade
- **Deezer** — faixas em 128 kbps quando as outras fontes falham

### Pré-carregamento
- **Modo trecho** (qualidades não-lossless): guarda X% das próximas N faixas no cache
- **Modo lossless**: baixa a **faixa inteira** das próximas N faixas — a URL do FLAC expira, então toca do arquivo local e a troca fica instantânea
- Tudo configurável em *Configurações › Preload*

### Downloads e diagnóstico
- Download com progresso, cancelamento e tela de gerenciamento
- **Exportar** para `Música/Spotui` já com o nome `Artista - Título.ext` e compartilhar via `FileProvider`
- **Registro de preload** copiável em tempo real (*Configurações › Diagnóstico*) — cada decisão do pré-carregamento fica registrada
- Crash reports automáticos em `getExternalFilesDir/crash-reports/`

### Atualizações
- **Atualizador interno**: ao abrir, o app consulta o [`version.json`](https://boladaso.github.io/vinyuimusic/version.json) do site; se houver versão nova, oferece baixar e instalar
- O APK é conferido pelo **SHA256** antes de abrir o instalador do Android
- Publicar um release: `scripts/publish-release.sh` no repositório do site (copia o APK, atualiza o JSON e faz o push)

---

## 🏗 Arquitetura

Módulo único de app + bibliotecas (`:spotify` JVM, `:innertube` Android):

```
app/src/main/java/com/azeitao/vinyuimusic/
├── data/
│   ├── api/          # Spotify (GQL/REST), letras, token, cache de perfil
│   ├── deezer/       # cliente Deezer
│   ├── entity/       # modelos (SongsModel, HomeFeedModel, …)
│   ├── local/        # TagIO (gravador de tags), ItunesArt, LocalImport
│   └── preferences/  # SharedPreferences: biblioteca local, downloads,
│                     # fila/posição, cache da Home, configurações
├── di/               # SongPlayer (engine), Downloads, CurrentSongState,
│                     # PreloadDiag (diagnóstico)
├── ui/
│   ├── screens/      # telas Compose (Home, Player, LocalFiles, …)
│   ├── components/   # mini player, fileiras, fallback de capa
│   ├── navigation/   # NavHost + rotas
│   └── viewmodel/    # ViewModels (Hilt)
└── spotify/          # modelos + cliente Spotify (kotlinx.serialization)
```

Antes de mexer, três pontos que ajudam:
- `SongPlayer` centraliza a resolução de URL por fonte e o cache de mídia (ExoPlayer `CacheDataSource`)
- `CurrentSongState` é a fila/estado da faixa atual — e onde a fila é persistida para o restore
- `TagIO` é o gravador de tags; nunca lança exceção para a UI (sempre devolve `Result`)

## 🔧 Como compilar

```bash
# Requisitos: JDK 17 + Android SDK (compileSdk 35)
./gradlew assembleDebug          # APK em app/build/outputs/apk/debug/
./gradlew assembleRelease        # R8 ligado; assinado com a debug key se não houver keystore.properties
```

## 🚀 Primeiro uso

1. Instale o APK e abra o app
2. Faça login no Spotify (o app pede o cookie `sp_dc` da sua conta)
3. Escolha a **fonte de música** e a **qualidade** em *Configurações*
4. Para músicas do aparelho: *Biblioteca › Música local › Adicionar músicas*
5. Ajuste o pré-carregamento em *Configurações › Preload*

---

## 🙏 Créditos

VinyUi Music é construído sobre o trabalho de projetos open-source:

- [Meld](https://github.com/) — camada de metadados do Spotify + streaming do YouTube
- [Neptune](https://github.com/navneet851/spotify-clone-jetpack-compose) — o clone de Spotify em Jetpack Compose do qual este app partiu
- [SimpMusic](https://github.com/maxrave-dev/SimpMusic) — crossfade / processamento de áudio estilo DJ
- Media3/ExoPlayer, Hilt, Glide e kotlinx.serialization

## ⚖️ Aviso legal

Projeto para fins educacionais. Spotify é marca registrada da Spotify AB.
*For educational purposes only. Spotify is a trademark of Spotify AB.*

---

## English summary

**VinyUi Music** is a Jetpack Compose Spotify client that also plays your device's local files.

- **Spotify account**: personalized home feed (GQL) with offline disk cache, search, playlists, albums, artists, liked songs, history, synced lyrics, Canvas videos, Wrapped
- **Local music**: SAF import and a full **tag editor** (title/artist/album/year/track/disc/genre/album-artist/ISRC + cover) that writes real metadata into MP3 (ID3v2.3), FLAC (Vorbis + PICTURE), M4A (ilst) and Ogg Opus/Vorbis files — with backup, read-back verification and restore-on-failure
- Cover fallback via iTunes; share sends the real audio file renamed `Artist - Title.ext`
- **Preload**: configurable cache slices for upcoming tracks, and — in lossless mode — full-file downloads so switching is instant
- Streaming from Spotify Web, YouTube fallback, Soulseek (lossless FLAC) or Deezer
- Downloads with export to `Music/Spotui`, FileProvider sharing, copyable preload diagnostics and automatic crash reports
- **In-app updater**: checks the site's `version.json`, downloads the new APK, verifies its SHA256 and opens the Android installer

**Build**: JDK 17 + Android SDK → `./gradlew assembleDebug` (minSdk 26, Compose BOM 2024.10.00, Hilt, Media3/ExoPlayer)