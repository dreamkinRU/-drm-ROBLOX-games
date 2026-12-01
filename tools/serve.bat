@echo off
chcp 65001 >nul
REM serve.bat — поднять локальный сервер панели на 127.0.0.1 и открыть в браузере (двойной клик).
REM Ищет НАСТОЯЩИЙ Python (заглушку Microsoft Store отфильтровывает проверкой). Лог: logs\serve.log
cd /d "%~dp0.."
if "%DRM_ROOT%"=="" set "DRM_ROOT=%CD%"
set "PORT=%DRM_PORT%"
if not defined PORT set "PORT=8377"
set "DRM_PORT=%PORT%"

set "PY="
call :findpy python3
call :findpy python
if not defined PY for /d %%d in ("%LOCALAPPDATA%\Programs\Python\Python3*") do call :findpy "%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles%\Python3*") do call :findpy "%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles(x86)%\Python3*") do call :findpy "%%d\python.exe"
if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe"
if not defined PY call :findpy "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"

if not defined PY (
  echo Python не найден или это заглушка Microsoft Store.
  echo Установи Python 3 с python.org и включи галку Add python.exe to PATH.
  pause
  exit /b 1
)
echo Найден python: %PY%

if not exist logs mkdir logs
REM окно сервера остаётся открытым и показывает лог; тот же лог пишется в logs\serve.log
start "drm-serve" "%PY%" -u tools\serve.py
echo Панель: http://127.0.0.1:%PORT%/   лог: logs\serve.log   окно drm-serve не закрывай
call tools\wait-serve.bat "%PY%" %PORT%
if not errorlevel 1 (
  echo OK — сервер поднят, открываю браузер
  start "" "http://127.0.0.1:%PORT%/"
) else (
  echo Сервер не поднялся — смотри окно drm-serve и logs\serve.log
  if exist logs\serve.log type logs\serve.log
  pause
)
exit /b 0

:findpy
if defined PY exit /b 0
where "%~1" >nul 2>&1 || if not exist "%~1" exit /b 0
"%~1" -c "import sys; print('OKPY')" 2>nul | findstr /c:"OKPY" >nul || exit /b 0
set "PY=%~1"
exit /b 0
