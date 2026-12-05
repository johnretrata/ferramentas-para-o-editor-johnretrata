@echo off
chcp 65001 >nul
setlocal disabledelayedexpansion

:: =========================================================================
:: AUTO-DETECÇÃO E AUTO-RESOLUÇÃO DO FFMPEG (100% AUTOMÁTICO)
:: =========================================================================
set "FFMPEG_BIN="
set "CACHE_FILE=%~dp0.ffmpeg_path.cache"

:: 1. Verifica se já salvou o caminho numa execução anterior
if exist "%CACHE_FILE%" (
    set /p FFMPEG_BIN=<"%CACHE_FILE%"
)
if defined FFMPEG_BIN (
    if not exist "%FFMPEG_BIN%" set "FFMPEG_BIN="
)

:: 2. Verifica na mesma pasta do script ou no PATH global do Windows
if not defined FFMPEG_BIN if exist "%~dp0ffmpeg.exe" set "FFMPEG_BIN=%~dp0ffmpeg.exe"
if not defined FFMPEG_BIN (
    for /f "delims=" %%I in ('where ffmpeg 2^>nul') do (
        if not defined FFMPEG_BIN set "FFMPEG_BIN=%%I"
    )
)

:: 3. Pergunta ao Python onde está o ffmpeg (caso esteja em pacotes do Whisper/imageio)
if not defined FFMPEG_BIN (
    for /f "delims=" %%I in ('python -c "import shutil; p=shutil.which('ffmpeg'); print(p if p else '')" 2^>nul') do (
        if not defined FFMPEG_BIN if exist "%%I" set "FFMPEG_BIN=%%I"
    )
)
if not defined FFMPEG_BIN (
    for /f "delims=" %%I in ('python -c "import imageio_ffmpeg; print(imageio_ffmpeg.get_ffmpeg_exe())" 2^>nul') do (
        if not defined FFMPEG_BIN if exist "%%I" set "FFMPEG_BIN=%%I"
    )
)

:: 4. Varre a sua pasta de Usuário (Desktop, Downloads, AppData, LosslessCut, etc.) e o Disco D:
if not defined FFMPEG_BIN (
    echo Localizando o ffmpeg.exe no seu computador ^(isso leva apenas alguns segundos na 1a vez^)...
    for /f "delims=" %%A in ('dir /s /b "%UserProfile%\ffmpeg.exe" "%LocalAppData%\ffmpeg.exe" "C:\ffmpeg*.*" "D:\*ffmpeg.exe" 2^>nul') do (
        if not defined FFMPEG_BIN set "FFMPEG_BIN=%%A"
    )
)

:: 5. Se realmente não existir em lugar nenhum, instala sozinho via WinGet
if not defined FFMPEG_BIN (
    echo FFmpeg nao encontrado nas pastas. Baixando automaticamente via Windows Package Manager...
    winget install --id Gyan.FFmpeg -e --source winget --accept-source-agreements --accept-package-agreements
    for /f "delims=" %%A in ('dir /s /b "%LocalAppData%\Microsoft\WinGet\Packages\*ffmpeg.exe" 2^>nul') do (
        if not defined FFMPEG_BIN set "FFMPEG_BIN=%%A"
    )
)

:: Salva o caminho encontrado para nunca mais precisar procurar
if defined FFMPEG_BIN (
    >"%CACHE_FILE%" echo %FFMPEG_BIN%
) else (
    echo [ERRO CRITICO] Nao foi possivel localizar nem baixar o FFmpeg automaticamente.
    pause
    exit /b
)

echo ========================================================
echo   CONVERSOR PARA H.264 (COMPATÍVEL COM PREMIERE PRO)
echo ========================================================
echo FFmpeg ativo: "%FFMPEG_BIN%"
echo.
echo Escolha o formato de saída:
echo [1] Manter a mesma extensão original (.mov)
echo [2] Mudar extensão para .mp4
set "ext_opt=1"
set /p ext_opt="Digite 1 ou 2 (Padrão = 1): "

echo.
echo Escolha o processador de codificação:
echo [1] CPU (libx264 - Maior qualidade/precisão, mais lento)
echo [2] GPU NVIDIA (h264_nvenc - Muito mais rápido)
set "enc_opt=1"
set /p enc_opt="Digite 1 ou 2 (Padrão = 1): "

if "%~1" neq "" (
    :loop_args
    if "%~1"=="" goto :fim
    call :processar "%~1"
    shift
    goto :loop_args
) else (
    cd /d "%~dp0"
    for %%F in (*.mov) do (
        call :processar "%%~fF"
    )
)

:fim
echo.
echo ========================================================
echo Processo finalizado!
echo ========================================================
pause
exit /b

:processar
set "input_file=%~1"
set "file_dir=%~dp1"
set "filename=%~n1"
set "orig_ext=%~x1"

set "out_dir=%file_dir%Convertidos_Premiere"
if not exist "%out_dir%" mkdir "%out_dir%"

if "%ext_opt%"=="2" (
    set "out_ext=.mp4"
) else (
    set "out_ext=%orig_ext%"
)

set "output_file=%out_dir%\%filename%%out_ext%"

echo.
echo Convertendo: "%filename%%orig_ext%"
echo Destino:     "%output_file%"

if "%enc_opt%"=="2" (
    "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v h264_nvenc -preset p6 -rc vbr -cq 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
) else (
    "%FFMPEG_BIN%" -hide_banner -loglevel warning -stats -i "%input_file%" -map 0:v:0 -map 0:a? -c:v libx264 -preset fast -crf 18 -pix_fmt yuv420p -fps_mode cfr -c:a aac -b:a 320k -ar 48000 -movflags +faststart -y "%output_file%"
)

if %errorlevel% neq 0 (
    echo [!] Ocorreu um erro ao converter "%filename%%orig_ext%".
) else (
    echo [OK] Conversão concluída com sucesso!
)
goto :eof