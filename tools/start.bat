@echo off
chcp 65001 >nul
setlocal
REM start.bat — ОДИН файл: обновление + перезапуск сервера панели + открытие браузера.
REM   [1/3] git fetch всех веток + pull --ff-only (только получение, push никогда)
REM   [2/3] генерация панели: sh tools/studio.sh studio.html
REM   [3/3] стоп старого serve.py по .drm-serve.pid, запуск нового СКРЫТО (start /b, без окна),
REM         health-check /ping, открытие http://127.0.0.1:%PORT%/ ; лог logs\serve.log, pid .drm-serve.pid
REM   watch-режим: start.bat watch 60 — только перегенерация панели каждые 60с, без сервера.
REM ВАЖНО: git pull перезаписывает этот файл на диске, поэтому выполняется копия из TEMP.
if /i not "%~f0"=="%TEMP%\drm_start_run.bat" (
  copy /y "%~f0" "%TEMP%\drm_start_run.bat" >nul
  call "%TEMP%\drm_start_run.bat" %*
  exit /b
)
cd /d "%~dp0.."

if not exist "tools\studio.sh" (
  echo tools\studio.sh не найден. Сначала: git checkout vibe/studio-panel-2fbc9b ^&^& tools\update.bat
  exit /b 1
)
if "%DRM_ROOT%"=="" set "DRM_ROOT=%CD%"
set "PORT=%DRM_PORT%"
if not defined PORT set "PORT=8377"
set "DRM_PORT=%PORT%"

REM --- sh.exe из Git for Windows ---
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
if not defined SH if exist "%LOCALAPPDATA%\Programs\Git\bin\sh.exe" set "SH=%LOCALAPPDATA%\Programs\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles%\Git\usr\bin\sh.exe" set "SH=%ProgramFiles%\Git\usr\bin\sh.exe"
if not defined SH for /f "delims=" %%g in ('where git 2^>nul') do if not defined SH if exist "%%~dpg..\bin\sh.exe" set "SH=%%~dpg..\bin\sh.exe"

REM --- gh.exe в PATH ---
if not defined GHBIN if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles%\GitHub CLI"
if not defined GHBIN if exist "%LOCALAPPDATA%\Programs\GitHub CLI\gh.exe" set "GHBIN=%LOCALAPPDATA%\Programs\GitHub CLI"
if not defined GHBIN if exist "%ProgramFiles(x86)%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles(x86)%\GitHub CLI"
if defined GHBIN set "PATH=%PATH%;%GHBIN%"

if not defined SH (
  echo Не найден sh.exe из Git for Windows — установи Git for Windows с git-scm.com
  exit /b 1
)

if /i "%~1"=="watch" (
  set "W=%~2"
  if not defined W set "W=60"
  echo Панель в watch-режиме: перегенерация каждые %W% сек
  "%SH%" tools/studio.sh --watch %W% studio.html
  exit /b 0
)

REM --- [1/3] обновление из GitHub ---
echo [1/3] git fetch ВСЕХ веток + pull --ff-only ...
git fetch --prune origin "+refs/heads/*:refs/remotes/origin/*" || echo fetch не удался — продолжаю с локальным состоянием
git pull --ff-only || echo pull не удался — продолжаю с локальным состоянием

set "VER=local"
for /f "delims=" %%v in ('git rev-parse --short HEAD 2^>nul') do set "VER=%%v"
gh auth status >nul 2>&1 || echo INFO: gh не авторизован — панель использует curl к публичному репо
where python3 >nul 2>&1 || where python >nul 2>&1 || echo ВНИМАНИЕ: нет python в PATH — сервер не поднимется

REM --- [2/3] генерация панели ---
echo [2/3] Генерация панели: %SH% tools/studio.sh studio.html ... build %VER%
"%SH%" tools/studio.sh studio.html
if errorlevel 1 (
  echo Ошибка генерации панели — смотри вывод выше.
  exit /b 1
)
for /f "skip=3 delims=" %%f in ('dir /b /o:-d studio-v*.html 2^>nul') do del "%%f" 2>nul
copy /y studio.html "studio-v%VER%.html" >nul

REM --- [3/3] перезапуск сервера СКРЫТО ---
set "PY="
call :findpy python3
call :findpy python
if not defined PY for /d %%d in ("%LOCALAPPDATA%\Programs\Python\Python3*") do call :findpy "%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles%\Python3*") do call :findpy "%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles(x86)%\Python3*") do call :findpy "%%d\python.exe"
if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe"
if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"

if not defined PY (
  echo Python не найден — открываю файл напрямую; кнопки Обновить, QA, публикация неактивны
  start "" "studio-v%VER%.html"
  exit /b 0
)
echo Python: %PY%

REM стоп старого сервера: сначала pid-файл, затем по командной строке serve.py
if exist .drm-serve.pid (
  for /f "usebackq delims=" %%p in (.drm-serve.pid) do taskkill /PID %%p /F >nul 2>&1
  del .drm-serve.pid >nul 2>&1
  timeout /t 1 /nobreak >nul
)
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"CommandLine LIKE '%%serve.py%%'\" | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force } catch {} }" >nul 2>&1
timeout /t 1 /nobreak >nul

if not exist logs mkdir logs
set "DRM_SKIP_GEN=1"
echo [3/3] Сервер панели скрыто: 127.0.0.1:%PORT% ... лог logs\serve.log, pid .drm-serve.pid
start /b "" "%PY%" -u tools\serve.py >nul 2>&1
call tools\wait-serve.bat "%PY%" %PORT%
if not errorlevel 1 (
  echo OK: панель http://127.0.0.1:%PORT%/  build %VER%  лог logs\serve.log  pid .drm-serve.pid
  start "" "http://127.0.0.1:%PORT%/"
) else (
  echo Сервер не поднялся — открываю файл напрямую; ниже лог сервера
  if exist logs\serve.log type logs\serve.log
  start "" "studio-v%VER%.html"
)
endlocal
exit /b 0

:findpy
REM настоящий python: -c "import sys; print('OKPY')" должен выдать OKPY; заглушка Store отсекается
if defined PY exit /b 0
where "%~1" >nul 2>&1 || if not exist "%~1" exit /b 0
"%~1" -c "import sys; print('OKPY')" 2>nul | findstr /c:"OKPY" >nul || exit /b 0
set "PY=%~1"
exit /b 0
