@echo off
chcp 65001 >nul
setlocal
REM update.bat - обновление ТОЛЬКО этого репозитория (-drm-ROBLOX-games): fetch + pull --ff-only текущей ветки.
REM Только ПОЛУЧЕНИЕ. Push - никогда автоматически. Другие папки рядом не трогаем.
cd /d "%~dp0.."

echo [1/2] git fetch ВСЕХ веток refs/heads/* → refs/remotes/origin/* ...
git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=30 fetch --prune origin '+refs/heads/*:refs/remotes/origin/*'
if errorlevel 1 goto :err

echo [2/2] pull --ff-only (текущая ветка)...
for /f "delims=" %%b in ('git branch --show-current') do set "BR=%%b"
if not "%BR%"=="" (
  git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=10 pull --ff-only origin %BR%
  if errorlevel 1 goto :err
) else (
  echo   detached HEAD - pull пропущен
)

echo Готово. Панель: tools\start.bat
endlocal
exit /b 0

:err
echo ОШИБКА git (сеть/доступ/конфликт). Разбери вручную: git status / git pull --ff-only
endlocal
exit /b 1
