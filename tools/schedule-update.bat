@echo off
chcp 65001 >nul
setlocal
REM schedule-update.bat — регистрирует задание планировщика Windows: каждый день в 09:00 запускает update.bat (pull-only).
REM Использование: schedule-update.bat          — создать/обновить задание (ежедневно 09:00)
REM                 schedule-update.bat remove   — удалить задание
REM                 schedule-update.bat HH:MM    — создать/обновить с другим временем, напр. 08:30
set "TASK=drmAIcu-update"
set "BAT=%~dp0update.bat"
if /i "%~1"=="remove" (
  schtasks /Delete /TN "%TASK%" /F >nul 2>&1 && echo Задание %TASK% удалено. || echo Задания %TASK% не было.
  exit /b 0
)
set "TIME=%~1"
if not defined TIME set "TIME=09:00"
schtasks /Query /TN "%TASK%" >nul 2>&1
if errorlevel 1 (
  schtasks /Create /TN "%TASK%" /TR "\"%BAT%\"" /SC DAILY /ST %TIME% /F >nul
) else (
  schtasks /Change /TN "%TASK%" /TR "\"%BAT%\"" /ST %TIME% /F >nul
)
if errorlevel 1 (
  echo ОШИБКА schtasks — запусти от имени администратора или выполни вручную:
  echo   schtasks /Create /TN %TASK% /TR "\"%BAT%\"" /SC DAILY /ST %TIME% /F
  exit /b 1
)
echo Готово: задание %TASK% — ежедневно в %TIME% запускает update.bat (только fetch + pull --ff-only, без push).
schtasks /Query /TN "%TASK%" /FO LIST /V | findstr /I "TaskName NextRun Status"
endlocal
exit /b 0
