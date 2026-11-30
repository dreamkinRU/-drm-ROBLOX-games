@echo off
chcp 65001 >nul
setlocal
REM install.bat — первичная установка на новой Windows-машине:
REM клон репо в %DRM_ROOT%\-drm-ROBLOX-games (если нет) → main → задания планировщика → панель.
REM Нужны: git и gh в PATH (Git for Windows + GitHub CLI), gh auth login.
set "ROOT=%DRM_ROOT%"
if not defined ROOT set "ROOT=G:\Mega\git"
set "REPO=-drm-ROBLOX-games"
if not exist "%ROOT%\%REPO%\.git" (
  if not exist "%ROOT%" mkdir "%ROOT%"
  echo Клонирую https://github.com/dreamkinRU/-drm-ROBLOX-games в %ROOT%\%REPO% ...
  git clone https://github.com/dreamkinRU/-drm-ROBLOX-games.git "%ROOT%\%REPO%"
  if errorlevel 1 (echo clone FAIL — проверь git, сеть и gh auth login & exit /b 1)
)
cd /d "%ROOT%\%REPO%"
REM --- GitHub CLI (gh): ставим через winget, если нет ---
where gh >nul 2>&1 || (
  echo GitHub CLI не найден — пробую winget install GitHub.cli ...
  winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements
  if errorlevel 1 echo winget не сработал — скачай и установи msi вручную с cli.github.com
)
where gh >nul 2>&1 || if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "PATH=%PATH%;%ProgramFiles%\GitHub CLI"
gh auth status >nul 2>&1 || echo ВНИМАНИЕ: в НОВОМ окне терминала выполни авторизацию gh вручную и проверь gh auth status

git checkout main
git pull --ff-only origin main
call tools\schedule-update.bat
call tools\schedule-update.bat backup 04:00
echo Открываю панель...
call tools\start.bat
endlocal
exit /b 0
