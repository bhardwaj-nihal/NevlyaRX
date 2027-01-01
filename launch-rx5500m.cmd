@echo off
setlocal
set "REPO=%~dp0"
if "%REPO:~-1%"=="\" set "REPO=%REPO:~0,-1%"
set "BIN=%REPO%\target\release"
set "GAME=C:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe"

if not exist "%BIN%\larp.exe" (
    echo [ERROR] Missing "%BIN%\larp.exe"
    exit /b 1
)
if not exist "%BIN%\D3D12\D3D12Core.dll" (
    echo [ERROR] Missing "%BIN%\D3D12\D3D12Core.dll"
    exit /b 1
)
if not exist "%REPO%\target\shader-replace" (
    echo [ERROR] Missing "%REPO%\target\shader-replace"
    exit /b 1
)
if not exist "%GAME%" (
    echo [ERROR] Missing "%GAME%"
    exit /b 1
)

rem Clear launcher / unused upscaler / FG env overrides
set "LARP_DLSS_PATH="
set "LARP_NGX_CORE="
set "LARP_XESS_FG="
set "LARP_PIPELINE_HOLD="
set "LARP_DISCORD="

rem Verified NevlyaRX RX 5500M 4 GB direct-launch profile (XeSS Quality 720p -> 1080p, FSR 3.1.6 2x FG)
set "LARP_DISPLAY_MODE=borderless"
set "LARP_NO_TEARING=1"
set "LARP_TEARING=0"
set "LARP_XESS_PATH=%BIN%\xess"
set "LARP_FSR_PATH=%BIN%\fsr"
if not defined LARP_FG set "LARP_FG=fsr"
set "LARP_SHADER_REPLACE=%REPO%\target\shader-replace"
set "LARP_KEPT_MIPS_MB=512"
set "LARP_POOL_TELL_LOADS=0"
set "LARP_MESH_RECORDS_MB=128"
set "LARP_MESH_RECORDS_BATCH=32"
set "LARP_DRAWN_CAP=0"
set "LARP_GEOMETRY_CHUNK_MB=0.25"
set "LARP_TEXHEAP_LEAN=1"
set "LARP_SHARE_WRITTEN=auto"
set "LARP_SHARE_UPLOADED=auto"
set "LARP_LOCAL_SHADOW_CAP=1"

rem Test clearing all clearable alias-pool formats (default on RDNA 1 is "color")
set "LARP_ALIAS_CLEAR_UAV=all"

cd /d "%BIN%"
"%BIN%\larp.exe" run "%GAME%" --console series-s --stream-budget 2000 --execute
exit /b %ERRORLEVEL%
