@echo off
chcp 65001 >nul
setlocal
REM backup-all.bat — Open Cloud backup всех игр (LB + meta) в %DRM_BACKUP_DIR% или G:\Mega\backups\<YYYYMMDD>
REM Нужны в env: ROBLOX_CLOUD_KEY и ROBLOX_UNIVERSE_MAP (не в репо!)
cd /d "%~dp0.."
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
if not defined SH (
  echo Не найден sh.exe из Git for Windows.
  exit /b 1
)
set "DIR=%DRM_BACKUP_DIR%"
if not defined DIR set "DIR=G:\Mega\backups\%date:~-4%%date:~3,2%%date:~0,2%"
mkdir "%DIR%" 2>nul
for %%s in (g01-star-forge g02-lava-obby g03-egg-hatch g04-factory g05-tower-defense g06-pizza-sim g07-prison-escape g08-arena-pvp g09-race g10-lucky-chests) do (
  echo --- %%s
  "%SH%" tools/opencloud.sh backup %%s "%DIR%"
)
echo Готово: бэкапы в %DIR%
endlocal
exit /b 0
