chcp 65001 >nul
setlocal
REM status.bat — один клик: PR-таблица + GO/NO-GO по всем играм (только чтение, без pull/push).
REM Обновление веток — tools\update.bat, панель — tools\start.bat.
cd /d "%~dp0.."
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
if defined SH ("%SH%" tools\status.sh) else echo sh не найден — установи Git for Windows (Git Bash)
endlocal
exit /b 0
