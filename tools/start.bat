@echo off
chcp 65001 >nul
setlocal
REM start.bat — запуск панели управления играми: генерирует studio.html и открывает в браузере.
REM Нужна ветка с tools\studio.sh (vibe/studio-panel-2fbc9b); если sh нет — сначала tools\update.bat.
cd /d "%~dp0.."

if not exist "tools\studio.sh" (
  echo tools\studio.sh не найден. Сначала: git checkout vibe/studio-panel-2fbc9b ^&^& tools\update.bat
  exit /b 1
)
if "%DRM_ROOT%"=="" set "DRM_ROOT=G:\Mega\git"

echo Генерация панели (sh tools/studio.sh studio.html)...
sh tools/studio.sh studio.html
if errorlevel 1 (
  echo sh (Git Bash) не найден в PATH — запусти из Git Bash: sh tools/studio.sh studio.html
  exit /b 1
)
if exist studio.html (
  echo Открываю studio.html в браузере...
  start "" studio.html
) else (
  echo studio.html не создался — смотри вывод выше
  exit /b 1
)
endlocal
exit /b 0
