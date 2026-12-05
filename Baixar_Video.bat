@echo off
chcp 65001 >nul
title Baixador de Videos (yt-dlp)

:: 1. Verifica yt-dlp.exe
if exist "%~dp0yt-dlp.exe" goto CHECK_FFMPEG
echo [1/2] Baixando yt-dlp.exe...
powershell -NoProfile -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe' -OutFile '%~dp0yt-dlp.exe'; Unblock-File -Path '%~dp0yt-dlp.exe'"
if not exist "%~dp0yt-dlp.exe" (
    echo ERRO: Falha ao baixar yt-dlp.exe. Verifique sua internet ou antivirus.
    pause
    exit /b
)

:CHECK_FFMPEG
:: 2. Verifica ffmpeg.exe na pasta ou no PATH do sistema
if exist "%~dp0ffmpeg.exe" goto PREPARA_PASTA
where ffmpeg >nul 2>nul
if %errorlevel% equ 0 goto PREPARA_PASTA

echo [2/2] Baixando ffmpeg.exe (~80 MB, aguarde)...
powershell -NoProfile -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $zip=Join-Path $env:TEMP 'ffmpeg_ess.zip'; $ext=Join-Path $env:TEMP 'ffmpeg_ext'; Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip; Expand-Archive -Path $zip -DestinationPath $ext -Force; $exe=Get-ChildItem -Path $ext -Filter 'ffmpeg.exe' -Recurse | Select-Object -First 1; Copy-Item $exe.FullName '%~dp0ffmpeg.exe' -Force; Unblock-File -Path '%~dp0ffmpeg.exe'; Remove-Item $zip,$ext -Recurse -Force"
if not exist "%~dp0ffmpeg.exe" (
    echo AVISO: Nao foi possivel baixar o ffmpeg.exe automaticamente. Cortes e conversao MP4 podem falhar.
    pause
)

:PREPARA_PASTA
if not exist "%~dp0EXPORT" mkdir "%~dp0EXPORT"

:LOOP
cls
echo ======================================================
echo           DOWNLOADER DE VIDEO AUTOMATICO
echo ======================================================
echo.

set "LINK="
set /p LINK="Cole o link do video (ou feche a janela para sair) e aperte Enter: "

if "%LINK%"=="" goto LOOP
if "%LINK:~0,7%"=="ttps://" set "LINK=h%LINK%"

echo.
echo --- RECORTE DE TEMPO (OPCIONAL) ---
echo Exemplos de formato: 01:30 ou 01:15:00 ou em segundos como 90
echo Deixe em branco e aperte ENTER para baixar o video INTEIRO.
echo.

set "TEMPO_INI="
set "TEMPO_FIM="
set "SECTION_CMD="
set "SUFIXO="

set /p TEMPO_INI="Inicio do corte (Ex: 00:30 ou Enter para o inicio): "
set /p TEMPO_FIM="Fim do corte    (Ex: 02:45 ou Enter para o final): "

if defined TEMPO_INI (
    set "SUFIXO= [cut]"
    if defined TEMPO_FIM (
        set SECTION_CMD=--download-sections "*%TEMPO_INI%-%TEMPO_FIM%" --force-keyframes-at-cuts
    ) else (
        set SECTION_CMD=--download-sections "*%TEMPO_INI%-inf" --force-keyframes-at-cuts
    )
) else (
    if defined TEMPO_FIM (
        set "SUFIXO= [cut]"
        set SECTION_CMD=--download-sections "*00:00-%TEMPO_FIM%" --force-keyframes-at-cuts
    )
)

echo.
echo Baixando e convertendo para H.264 (compativel com Premiere)... aguarde.
echo.

"%~dp0yt-dlp.exe" -P "%~dp0EXPORT" %SECTION_CMD% -S "vcodec:h264,res,acodec:m4a" --recode-video mp4 --postprocessor-args "ffmpeg:-loglevel error" -o "%%(title).100s [%%(id)s]%SUFIXO%.%%(ext)s" --windows-filenames "%LINK%"

echo.
echo ======================================================
echo Processo finalizado com sucesso na pasta EXPORT!
echo ======================================================
echo.
explorer "%~dp0EXPORT"
echo Pressione qualquer tecla para baixar outro video...
pause > nul
goto LOOP