chcp 65001 >nul
setlocal
REM all.bat — один клик: update (pull-only) + QA всех веток + PR-конвейер + publish-check + publish-status + панель watch.
cd /d "%~dp0.."
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"

REM --- gh.exe (GitHub CLI): стандартные пути установки, добавляем в PATH ---
if not defined GHBIN if exist "%ProgramFiles%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles%\GitHub CLI"
if not defined GHBIN if exist "%LOCALAPPDATA%\Programs\GitHub CLI\gh.exe" set "GHBIN=%LOCALAPPDATA%\Programs\GitHub CLI"
if not defined GHBIN if exist "%ProgramFiles(x86)%\GitHub CLI\gh.exe" set "GHBIN=%ProgramFiles(x86)%\GitHub CLI"
if defined GHBIN set "PATH=%PATH%;%GHBIN%"

echo [1/6] update.bat — pull-only обновление этого репо...
call tools\update.bat
if errorlevel 1 goto :err

echo [2/6] qa-all — QA всех игровых веток...
if defined SH ("%SH%" tools\qa-all.sh) else echo   sh не найден — пропуск qa-all

echo [3/6] prs — таблица PR и CI...
if defined SH ("%SH%" tools\prs.sh) else echo   sh не найден — пропуск prs

echo [4/6] publish-check — GO/NO-GO текущей ветки...
if defined SH ("%SH%" tools\publish-check.sh) else echo   sh не найден — пропуск publish-check

echo [5/6] publish-status --fast — GO/NO-GO по всем играм...
if defined SH ("%SH%" tools\publish-status.sh --fast) else echo   sh не найден — пропуск publish-status

echo [6/6] панель в watch-режиме...
call tools\start.bat watch 60
endlocal
exit /b 0

:err
echo ОШИБКА на шаге обновления — дальше не идём.
endlocal
exit /b 1
