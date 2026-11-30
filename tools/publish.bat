chcp 65001 >nul
setlocal
REM publish.bat ^<slug^>            — per-game публикация апдейта (нужен place-^<slug^>.rbxl в корне ветки игры + ROBLOX_CLOUD_KEY/ROBLOX_UNIVERSE_MAP/ROBLOX_PLACE_MAP в env)
REM publish.bat ^<slug^> unpublish  — снять игру с публикации (Open Cloud: Published-версия → Saved)
REM Первая публикация игры — вручную в Studio (Rojo Sync → Publish to Roblox), см. docs/PUBLISH.md на ветке игры.
cd /d "%~dp0.."
set "SLUG=%~1"
set "MODE=%~2"
if not defined SLUG (echo Использование: publish.bat ^<slug^> [unpublish] & exit /b 2)
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"

REM --- gh.exe (GitHub CLI): стандартные пути установки, добавляем в PATH ---
if not defined GHBIN if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles%\GitHub CLI"
if not defined GHBIN if exist "%LOCALAPPDATA%\Programs\GitHub CLI\gh.exe" set "GHBIN=%LOCALAPPDATA%\Programs\GitHub CLI"
if not defined GHBIN if exist "%ProgramFiles(x86)%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles(x86)%\GitHub CLI"
if defined GHBIN set "PATH=%PATH%;%GHBIN%"
if not defined SH (echo sh не найден — установи Git for Windows & exit /b 2)
if /i "%MODE%"=="unpublish" ("%SH%" tools\opencloud.sh unpublish "%SLUG%") else ("%SH%" tools\opencloud.sh publish "%SLUG%")
endlocal
exit /b 0
