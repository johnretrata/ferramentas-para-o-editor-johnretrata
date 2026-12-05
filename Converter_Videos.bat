@echo off
chcp 65001 >nul
setlocal disabledelayedexpansion
title Conversor H.264 / CFR (Premiere, DaVinci e outros editores)

:: =========================================================================
:: 1. AUTO-DETECCAO E INSTALACAO PORTATIL DO FFMPEG
:: =========================================================================
set "FFMPEG_BIN="

if exist "%~dp0ffmpeg.exe" set "FFMPEG_BIN=%~dp0ffmpeg.exe"

if not defined FFMPEG_BIN (
    for /f "delims=" %%I in ('where ffmpeg 2^>nul') do (
        if not defined FFMPEG_BIN set "FFMPEG_BIN=%%I"
    )
)

if not defined FFMPEG_BIN (
    echo [!] ffmpeg.exe nao encontrado. Baixando versao portatil automaticamente ^(~80 MB^)...
    powershell -NoProfile -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $zip=Join-Path $env:TEMP 'ffmpeg_ess.zip'; $ext=Join-Path $env:TEMP 'ffmpeg_ext'; Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $ext -Force; $exe=Get-ChildItem -Path $ext -Filter 'ffmpeg.exe' -Recurse | Select-Object -First 1; Copy-Item $exe.FullName '%~dp0ffmpeg.exe' -Force; Unblock-File -Path '%~dp0ffmpeg.exe'; Remove-Item $zip,$ext -Recurse -Force"
    if exist "%~dp0ffmpeg.exe" set "FFMPEG_BIN=%~dp0ffmpeg.exe"
)

if not defined FFMPEG_BIN (
    echo [ERRO CRITICO] Nao foi possivel localizar nem baixar o FFmpeg automaticamente.
    pause
    exit /b
)

:: =========================================================================
:: 2. MENU DE CONFIGURACAO
:: =========================================================================
cls
echo ========================================================
echo   CONVERSOR H.264 / CFR (PREMIERE, DAVINCI E EDITORES)
echo ========================================================
echo Dica: Voce pode arrastar arquivos/pastas direto para este .bat
echo       ou dar dois cliques para converter os videos da pasta atual.
echo.
echo Escolha o formato de saida:
echo [1] Padrao MP4 (.mp4 - Recomendado para Premiere, DaVinci e outros editores)
echo [2] Manter a mesma extensao original (.mov, .mkv, etc.)
set "ext_opt=1"
set /p ext_opt="Digite 1 ou 2 (Padrao = 1): "

echo.
echo Escolha o processador de codificacao:
echo [1] CPU (libx264 - Compativel com qualquer PC, melhor compressao)
echo [2] GPU NVIDIA (h264_nvenc - Alta velocidade em placas GTX / RTX)
echo [3] GPU AMD (h264_amf - Alta velocidade em placas Radeon RX / Ryzen)
set "enc_opt=1"
set /p enc_opt="Digite 1, 2 ou 3 (Padrao = 1): "

set "COUNT=0"

:: =========================================================================
:: 3. ROTEAMENTO (ARQUIVOS ARRASTADOS OU PASTA ATUAL)
:: =========================================================================
if "%~1"=="" goto :modo_pasta

:loop_args
if "%~1"=="" goto :fim
if exist "%~1\" (
    for %%F in ("%~1\*.mov" "%~1\*.mkv" "%~1\*.mp4" "%~1\*.webm" "%~1\*.avi" "%~1\*.mts" "%~1\*.m4v") do (
        call :processar "%%~fF"
    )
) else (
    call :processar "%~1"
)
shift
goto :loop_args

:modo_pasta
cd /d "%~dp0"
for %%F in (*.mov *.mkv *.mp4 *.webm *.avi *.mts *.m4v) do (
    call :processar "%%~fF"
)

:fim
echo.
echo ========================================================
if "%COUNT%"=="0" (
    echo Nenhum arquivo de video encontrado para converter!
    echo Coloque os videos na mesma pasta do script ou arraste-os para cima dele.
) else (
    echo Processo finalizado! %COUNT% arquivo(s) convertido(s).
)
echo ========================================================
pause
exit /b

:processar
set "input_file=%~1"
set "file_dir=%~dp1"
set "filename=%~n1"
set "orig_ext=%~x1"

:: Evita reprocessar arquivos que ja estejam dentro da pasta de saida
echo "%file_dir%" | findstr /i "\CONVERTIDOS\" >nul
if %errorlevel% equ 0 goto :eof

set "out_dir=%file_dir%CONVERTIDOS"
if not exist "%out_dir%" mkdir "%out_dir%"

if "%ext_opt%"=="2" (
    set "out_ext=%orig_ext%"
) else (
    set "out_ext=.mp4"
)

set "output_file=%out_dir%\%filename%%out_ext%"
set /a COUNT+=1

echo.
echo [%COUNT%] Convertendo: "%filename%%orig_ext%"
echo     Destino:     "%output_file%"

if "%enc_opt%"=="2" (
    "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v h264_nvenc -preset p6 -rc vbr -cq 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
    if %errorlevel% neq 0 (
        echo [!] GPU NVIDIA indisponivel ou falhou. Alternando automaticamente para CPU...
        "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
    )
    goto :verifica_status
)

if "%enc_opt%"=="3" (
    "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v h264_amf -quality quality -rc cqp -qp_i 18 -qp_p 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
    if %errorlevel% neq 0 (
        echo [!] GPU AMD indisponivel ou falhou. Alternando automaticamente para CPU...
        "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
    )
    goto :verifica_status
)

"%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"

:verifica_status
if %errorlevel% neq 0 (
    echo [ERRO] Falha ao converter "%filename%%orig_ext%".
) else (
    echo [OK] Conversao concluida!
)
goto :eof