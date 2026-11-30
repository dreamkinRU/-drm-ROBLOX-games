@echo off
chcp 65001 >nul
setlocal
REM schedule-update.bat — регистрирует задание планировщика Windows: каждый день в 09:00 запускает update.bat (pull-only).
REM Использование: schedule-update.bat          — создать/обновить задание (ежедневно 09:00)
REM                 schedule-update.bat remove   — удалить задание
REM                 schedule-update.bat HH:MM    — создать/обновить с другим временем, напр. 08:30
REM                 schedule-update.bat status [HH:MM]
REM                 schedule-update.bat publish g01 [HH:MM] — ежедневная per-game публикация апдейта игры g01 через Open Cloud — ежедневный снимок статуса (PR + GO/NO-GO) в logs\status.log
if /i "%~1"=="panel" (
  set "TASK=drmAIcu-panel"
  set "N=%~2"
  if not defined N set "N=60"
  set "BAT=%~dp0start.bat"
  schtasks /Query /TN "%TASK%" >nul 2>&1
  if errorlevel 1 (schtasks /Create /TN "%TASK%" /TR "\"%BAT%\" watch %N%" /SC ONLOGON /F >nul) else (schtasks /Change /TN "%TASK%" /TR "\"%BAT%\" watch %N%" /F >nul)
  if errorlevel 1 (echo ОШИБКА schtasks — от администратора. Вручную: schtasks /Create /TN drmAIcu-panel /TR "\"%BAT%\" watch %N%" /SC ONLOGON /F & exit /b 1)
  echo Готово: drmAIcu-panel — при логине панель в watch-режиме каждые %N% сек.
  schtasks /Query /TN "%TASK%" /FO LIST /V | findstr /I "TaskName NextRun Status"
  exit /b 0
)
if /i "%~1"=="frenzy" (
  set "SLUG=%~2"
  set "HHMM=%~3"
  set "DUR=%~4"
  if not defined DUR set "DUR=60"
  if not defined HHMM set "HHMM=20:00"
  if not defined SLUG (echo Использование: schedule-update.bat frenzy g01 [HH:MM] [dur] & exit /b 2)
  set "TASK=drmAIcu-frenzy-%SLUG%"
  set "BAT=%~dp0frenzy.bat"
  schtasks /Query /TN "%TASK%" >nul 2>&1
  if errorlevel 1 (schtasks /Create /TN "%TASK%" /TR "\"%BAT%\" %SLUG% %DUR%" /SC DAILY /ST %HHMM% /F >nul) else (schtasks /Change /TN "%TASK%" /TR "\"%BAT%\" %SLUG% %DUR%" /ST %HHMM% /F >nul)
  if errorlevel 1 (echo ОШИБКА schtasks — от администратора & exit /b 1)
  echo Готово: %TASK% — ежедневно в %HHMM% запускает frenzy %SLUG% на %DUR% сек.
  echo Нужны в env: ROBLOX_CLOUD_KEY и ROBLOX_UNIVERSE_MAP.
  exit /b 0
)
if /i "%~1"=="backup" (
  set "HHMM=%~2"
  if not defined HHMM set "HHMM=04:00"
  set "TASK=drmAIcu-backup"
  set "BAT=%~dp0backup-all.bat"
  schtasks /Query /TN "%TASK%" >nul 2>&1
  if errorlevel 1 (schtasks /Create /TN "%TASK%" /TR "\"%BAT%\"" /SC DAILY /ST %HHMM% /F >nul) else (schtasks /Change /TN "%TASK%" /TR "\"%BAT%\"" /ST %HHMM% /F >nul)
  if errorlevel 1 (echo ОШИБКА schtasks — от администратора & exit /b 1)
  echo Готово: %TASK% — ежедневно в %HHMM% → backup-all.bat (Open Cloud, ключ в env).
  exit /b 0
)
if /i "%~1"=="status" (
  set "HHMM=%~2"
  if not defined HHMM set "HHMM=09:30"
  set "TASK=drmAIcu-status"
  set "BAT=%~dp0status-log.bat"
  schtasks /Query /TN "%TASK%" >nul 2>&1
  if errorlevel 1 (schtasks /Create /TN "%TASK%" /TR "\"%BAT%\"" /SC DAILY /ST %HHMM% /F >nul) else (schtasks /Change /TN "%TASK%" /TR "\"%BAT%\"" /ST %HHMM% /F >nul)
  if errorlevel 1 (echo ОШИБКА schtasks — от администратора & exit /b 1)
  echo Готово: %TASK% — ежедневно в %HHMM% → status-log.bat → logs\status.log.
  exit /b 0
)
if /i "%~1"=="publish" (
  set "SLUG=%~2"
  set "HHMM=%~3"
  if not defined HHMM set "HHMM=04:30"
  if not defined SLUG (echo Использование: schedule-update.bat publish g01 [HH:MM] & exit /b 2)
  set "TASK=drmAIcu-publish-%SLUG%"
  set "BAT=%~dp0publish.bat"
  schtasks /Query /TN "%TASK%" >nul 2>&1
  if errorlevel 1 (schtasks /Create /TN "%TASK%" /TR "\"%BAT%\" %SLUG%" /SC DAILY /ST %HHMM% /F >nul) else (schtasks /Change /TN "%TASK%" /TR "\"%BAT%\" %SLUG%" /ST %HHMM% /F >nul)
  if errorlevel 1 (echo ОШИБКА schtasks — от администратора & exit /b 1)
  echo Готово: %TASK% — ежедневно в %HHMM% → publish.bat %SLUG%.
  echo Нужны в env: ROBLOX_CLOUD_KEY, ROBLOX_UNIVERSE_MAP, ROBLOX_PLACE_MAP и файл place-%SLUG%.rbxl в корне ветки игры.
  exit /b 0
)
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
