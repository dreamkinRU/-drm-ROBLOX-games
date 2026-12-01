@echo off
chcp 65001 >nul
REM serve.bat — поднять локальный сервер панели на 127.0.0.1 и открыть в браузере (двойной клик).
REM Нужен Python (python.org, галка Add to PATH). Без Python панель работает как файл, кнопка Обновить неактивна.
cd /d "%~dp0.."
if "%DRM_ROOT%"=="" set "DRM_ROOT=%CD%"
set "PORT=%DRM_PORT%"
if not defined PORT set "PORT=8377"
set "DRM_PORT=%PORT%"

set "PY="
where python3 >nul 2>&1 && set "PY=python3"
if not defined PY where python >nul 2>&1 && set "PY=python"
if not defined PY for /d %%d in ("%LOCALAPPDATA%\Programs\Python\Python3*") do if not defined PY if exist "%%d\python.exe" set "PY=%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles%\Python3*") do if not defined PY if exist "%%d\python.exe" set "PY=%%d\python.exe"
if not defined PY for /d %%d in ("%ProgramFiles(x86)%\Python3*") do if not defined PY if exist "%%d\python.exe" set "PY=%%d\python.exe"
if not defined PY if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe" set "PY=%LOCALAPPDATA%\Microsoft\WindowsApps\python3.exe"
if not defined PY if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe" set "PY=%LOCALAPPDATA%\Microsoft\WindowsApps\python.exe"

if not defined PY (
  echo Python не найден в PATH и в типовых папках.
  echo Установи Python 3 с python.org и включи галку Add python.exe to PATH.
  pause
  exit /b 1
)

echo Панель: http://127.0.0.1:%PORT%/   сервер в отдельном окне, не закрывай его
start "" "%PY%" tools\serve.py
"%PY%" tools\wait-serve.bat "%PY%" %PORT%
if not errorlevel 1 (
  start "" "http://127.0.0.1:%PORT%/"
) else (
  echo Сервер не поднялся — смотри окно serve.py
  pause
)
exit /b 0
