# Kit de Ferramentas de Vídeo e Download para Windows

Uma suíte de scripts portáteis (`.bat`) criada para agilizar o fluxo de trabalho de editores de vídeo, criadores de conteúdo e usuários de Windows — **sem precisar instalar programas pesados** e com configuração automática no primeiro uso.

## Ferramentas incluídas

| Script | O que faz | Ideal para | Repositório individual |
| :--- | :--- | :--- | :--- |
| **`Baixar_Video.bat`** | Baixa vídeos de centenas de sites (YouTube, Instagram, TikTok, X, etc.) com opção de recortar apenas o trecho desejado por tempo. | Baixar referências, cortes de podcasts e vídeos já em MP4 compatível. | [Ver separado](https://github.com/johnretrata/baixar-videos-windows) |
| **`Baixar_GDrive.bat`** | Baixa arquivos ou pastas inteiras do Google Drive direto no PC, com filtro visual para escolher os arquivos. | Baixar gravações brutas sem esperar o navegador compactar em `.zip`. | [Ver separado](https://github.com/johnretrata/baixar-google-drive-windows) |
| **`Converter_Videos.bat`** | Converte `.mov`, `.mkv`, `.webm`, `.avi` e vídeos de celular/OBS (VFR) para MP4 H.264 com taxa de quadros constante (CFR) e áudio AAC 48kHz. | Reduzir travamentos na timeline e áudio dessincronizado no Premiere, DaVinci e outros editores. | [Ver separado](https://github.com/johnretrata/converter-videos-mp4-windows) |

---

## Como usar cada ferramenta

### 1. `Baixar_Video.bat` (Vídeos da Web + Recorte)
1. Dê dois cliques em **`Baixar_Video.bat`** (no 1º uso, ele baixa automaticamente o `yt-dlp.exe` e o `ffmpeg.exe`).
2. Cole o link do vídeo e aperte **Enter**.
3. Informe o tempo inicial e final (ex: `01:30` até `02:45`) para baixar só um trecho, ou apenas aperte **Enter** para baixar o vídeo inteiro.
4. O arquivo pronto abrirá automaticamente na pasta **`EXPORT`**.

### 2. `Baixar_GDrive.bat` (Google Drive sem `.zip`)
1. Copie o link do arquivo ou da pasta compartilhada do Google Drive (`Ctrl+C`).
2. Dê dois cliques em **`Baixar_GDrive.bat`** (no 1º uso, ele baixa o `rclone.exe` e abre o navegador uma única vez para você autorizar sua conta Google).
3. Aperte **Enter** para confirmar o link copiado no `Ctrl+C`.
4. Se for uma pasta, marque os arquivos desejados na janela que abrir e clique em **OK**. Os arquivos serão salvos na pasta **`EXPORT`**.

### 3. `Converter_Videos.bat` (Conversão H.264 / CFR)
1. Arraste um ou vários vídeos (ou uma pasta inteira) para cima de **`Converter_Videos.bat`**, ou coloque-o na pasta dos vídeos e dê dois cliques.
2. Escolha a extensão de saída (`1` para `.mp4` ou `2` para manter a extensão original).
3. Escolha o processador: **`1` CPU (`libx264`)**, **`2` GPU NVIDIA (`h264_nvenc`)** ou **`3` GPU AMD (`h264_amf`)** — com retorno automático para CPU caso a GPU não esteja disponível.
4. Os arquivos convertidos serão salvos na subpasta **`CONVERTIDOS`**.

---

## Requisitos

* Windows 10 ou Windows 11 com acesso à internet (necessário no primeiro uso para baixar os utilitários portáteis `yt-dlp`, `ffmpeg` e `rclone`).
* *Nota:* Na primeira execução de um arquivo `.bat` baixado da internet, o Windows SmartScreen pode exibir um alerta — clique em **Mais informações** > **Executar assim mesmo**.
