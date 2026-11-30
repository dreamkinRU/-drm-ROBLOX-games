@echo off
chcp 65001 >nul
setlocal
REM setenv-universe.bat <slug> <universeId> [placeId] — пишет в user env (setx): ROBLOX_UNIVERSE_MAP / ROBLOX_PLACE_MAP
REM После первого ручного Publish в Studio: universeId и placeId видны в Creator Dashboard → Game Settings (или в URL place).
REM Новая консоль увидит переменные после перезапуска терминала.
set "SLUG=%~1"
set "UID=%~2"
set "PID=%~3"
if not defined SLUG (echo Использование: setenv-universe.bat g01 123456789 [placeId] & exit /b 2)
if not defined UID (echo нужен universeId & exit /b 2)
set "MAP=%ROBLOX_UNIVERSE_MAP%"
if defined MAP set "MAP=%MAP%;"
set "MAP=%MAP%%SLUG%=%UID%"
setx ROBLOX_UNIVERSE_MAP "%MAP%" >nul
if defined PID (
  set "PMAP=%ROBLOX_PLACE_MAP%"
  if defined PMAP set "PMAP=%PMAP%;"
  set "PMAP=%PMAP%%SLUG%=%PID%"
  setx ROBLOX_PLACE_MAP "%PMAP%" >nul
)
echo OK: ROBLOX_UNIVERSE_MAP=%MAP%
if defined PID echo OK: ROBLOX_PLACE_MAP=%PMAP%
echo Перезапусти терминал/Git Bash, чтобы увидел.
endlocal
exit /b 0
