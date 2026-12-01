chcp 65001 >nul
setlocal
REM merge-ready.bat [--do] — список PR, готовых к merge (CI green + mergeable), либо merge --squash всех с --do.
REM Нужен gh (авторизованный) или PAT: tools\setenv-token.bat (DRM_GH_TOKEN) / ~/.ghrules.txt.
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
if defined SH ("%SH%" tools\merge-ready.sh %*) else echo sh не найден — установи Git for Windows (Git Bash)
endlocal
exit /b 0
