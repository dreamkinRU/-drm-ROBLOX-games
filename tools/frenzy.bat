@echo off
chcp 65001 >nul
setlocal
REM frenzy.bat <slug> [dur_sec] — ServerFrenzy через Open Cloud MessagingService.
REM Нужны в env: ROBLOX_CLOUD_KEY и ROBLOX_UNIVERSE_MAP="g01=...;..." (не в репо!)
cd /d "%~dp0.."
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
if not defined SH (
  echo Не найден sh.exe из Git for Windows.
  exit /b 1
)
set "SLUG=%~1"
set "DUR=%~2"
if not defined DUR set "DUR=60"
if not defined SLUG (
  echo Использование: frenzy.bat g01 [60]
  exit /b 2
)
"%SH%" tools/opencloud.sh frenzy %SLUG% %DUR%
endlocal
exit /b 0
