@echo off
chcp 65001 >nul
setlocal
REM update.bat — обновление всего: текущий репозиторий + все проекты в DRM_ROOT.
REM Только ПОЛУЧЕНИЕ (fetch + pull --ff-only). Push — никогда автоматически.
if "%DRM_ROOT%"=="" set "DRM_ROOT=G:\Mega\git"
cd /d "%~dp0.."

echo [1/3] Обновление текущего репозитория (только получение)...
git fetch origin
if errorlevel 1 goto :err
for /f "delims=" %%b in ('git branch --show-current') do set "BR=%%b"
if not "%BR%"=="" git pull --ff-only origin %BR%

echo [2/3] Синк всех проектов в %DRM_ROOT% (fetch + pull --ff-only, без push)...
if not exist "%DRM_ROOT%" (
  echo   папка %DRM_ROOT% не найдена — пропуск локального синка
) else (
  for /d %%d in ("%DRM_ROOT%\*") do call :syncdir "%%~nxd" "%%d"
)

echo [3/3] Готово. Панель: tools\start.bat
endlocal
exit /b 0

:syncdir
if not exist "%~2\.git" exit /b 0
echo   --- %~1
git -C "%~2" fetch origin 2>nul
for /f "delims=" %%b in ('git -C "%~2" branch --show-current 2^>nul') do (
  git -C "%~2" pull --ff-only origin %%b 2>nul
)
exit /b 0

:err
echo ОШИБКА git (сеть/доступ/конфликт). Разбери вручную: git status / git pull --ff-only
endlocal
exit /b 1
