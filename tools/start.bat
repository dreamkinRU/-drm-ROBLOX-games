@echo off
chcp 65001 >nul
setlocal
REM start.bat - запуск панели управления играми: генерирует studio.html и открывает в браузере.
REM Ветка с tools\studio.sh: vibe/studio-panel-2fbc9b. Если файла нет - сначала tools\update.bat.
cd /d "%~dp0.."

if not exist "tools\studio.sh" (
  echo tools\studio.sh не найден. Сначала: git checkout vibe/studio-panel-2fbc9b ^&^& tools\update.bat
  exit /b 1
)
if "%DRM_ROOT%"=="" set "DRM_ROOT=%CD%"
REM порт сервера панели: из env DRM_PORT или 8377 (на верхнем уровне, чтобы %PORT% раскрывался в блоках ниже)
set "PORT=%DRM_PORT%"
if not defined PORT set "PORT=8377"
set "DRM_PORT=%PORT%"

REM --- ищем sh.exe: сначала PATH, потом стандартные пути Git for Windows ---
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
if not defined SH if exist "%LOCALAPPDATA%\Programs\Git\bin\sh.exe" set "SH=%LOCALAPPDATA%\Programs\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles%\Git\usr\bin\sh.exe" set "SH=%ProgramFiles%\Git\usr\bin\sh.exe"
if not defined SH for /f "delims=" %%g in ('where git 2^>nul') do if not defined SH if exist "%%~dpg..\bin\sh.exe" set "SH=%%~dpg..\bin\sh.exe"

REM --- gh.exe (GitHub CLI): стандартные пути установки, добавляем в PATH ---
if not defined GHBIN if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles%\GitHub CLI"
if not defined GHBIN if exist "%LOCALAPPDATA%\Programs\GitHub CLI\gh.exe" set "GHBIN=%LOCALAPPDATA%\Programs\GitHub CLI"
if not defined GHBIN if exist "%ProgramFiles(x86)%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles(x86)%\GitHub CLI"
if defined GHBIN set "PATH=%PATH%;%GHBIN%"

if not defined SH (
  echo Не найден sh.exe из Git for Windows.
  echo Установи Git for Windows с git-scm.com или добавь в PATH папку Git\bin.
  echo Вручную из Git Bash: sh tools/studio.sh studio.html
  exit /b 1
)

where gh >nul 2>&1 || where curl >nul 2>&1 || echo ПРЕДУПРЕЖДЕНИЕ: нет ни gh, ни curl — данные PR/CI в панели будут пустыми

set "VER=local"
for /f "delims=" %%v in ('git rev-parse --short HEAD 2^>nul') do set "VER=%%v"
gh auth status >nul 2>&1 || echo INFO: gh не авторизован — панель использует curl к публичному репо; для полного доступа пройди авторизацию gh
where python3 >nul 2>&1 || where python >nul 2>&1 || echo ВНИМАНИЕ: нет python в PATH — установи Python 3 с python.org (галка Add to PATH); без него lua QA и часть данных панели не работают

if /i "%~1"=="watch" (
  set "W=%~2"
  if not defined W set "W=60"
  echo Панель в watch-режиме: перегенерация каждые %W% сек, открыть: studio.html
  "%SH%" tools/studio.sh --watch %W% studio.html
) else (
  echo Генерация панели: %SH% tools/studio.sh studio.html ...
  "%SH%" tools/studio.sh studio.html
)
if errorlevel 1 (
  echo Ошибка генерации панели - смотри вывод выше.
  exit /b 1
)

for /f "skip=3 delims=" %%f in ('dir /b /o:-d studio-v*.html 2^>nul') do del "%%f" 2>nul
if exist studio.html (
  copy /y studio.html "studio-v%VER%.html" >nul
  set "PY="
  call :findpy python3
  call :findpy python
  if not defined PY for /d %%d in ("%LOCALAPPDATA%\Programs\Python\Python3*") do call :findpy "%%d\python.exe"
  if not defined PY for /d %%d in ("%ProgramFiles%\Python3*") do call :findpy "%%d\python.exe"
  if not defined PY for /d %%d in ("%ProgramFiles(x86)%\Python3*") do call :findpy "%%d\python.exe"
  if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe"
  if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"
  if defined PY (
    if not exist logs mkdir logs
    echo Запускаю локальный сервер панели 127.0.0.1:%PORT% ... лог: logs\serve.log
    set "DRM_SKIP_GEN=1"
    start /min "drm-serve" cmd /c ""%PY%" -u tools\serve.py >> logs\serve.log 2>&1"
    call tools\wait-serve.bat "%PY%" %PORT%
    if not errorlevel 1 (
      echo Открываю http://127.0.0.1:%PORT%/ в браузере... build %VER%
      start "" "http://127.0.0.1:%PORT%/"
    ) else (
      echo Сервер не поднялся — открываю файл напрямую; ниже лог сервера
      type logs\serve.log 2>nul
      start "" "studio-v%VER%.html"
    )
  ) else (
    echo Python не найден — открываю файл напрямую; кнопка Обновить в шапке неактивна
    start "" "studio-v%VER%.html"
  )
) else (
  echo studio.html не создался - смотри вывод выше.
  exit /b 1
)
endlocal
exit /b 0

:findpy
REM ищет настоящий python: кандидат должен выполнить -c "import sys; print('OKPY')" и выдать OKPY
REM заглушка Microsoft Store (WindowsApps) при этом просто открывает Store и отсекается
if defined PY exit /b 0
where "%~1" >nul 2>&1 || if not exist "%~1" exit /b 0
"%~1" -c "import sys; print('OKPY')" 2>nul | findstr /c:"OKPY" >nul || exit /b 0
set "PY=%~1"
exit /b 0
