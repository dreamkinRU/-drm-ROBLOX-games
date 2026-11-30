chcp 65001 >nul
setlocal
REM status-log.bat — снимок статуса в лог: logs\status.log (вызывается планировщиком: schedule-update.bat status [HH:MM]).
cd /d "%~dp0.."
if not exist logs mkdir logs
set "SH="
where sh >nul 2>&1 && set "SH=sh"
if not defined SH if exist "%ProgramFiles%\Git\bin\sh.exe" set "SH=%ProgramFiles%\Git\bin\sh.exe"
if not defined SH if exist "%ProgramFiles(x86)%\Git\bin\sh.exe" set "SH=%ProgramFiles(x86)%\Git\bin\sh.exe"
echo === %DATE% %TIME% === >> logs\status.log
if defined SH ("%SH%" tools\status.sh >> logs\status.log 2>&1) else echo sh not found >> logs\status.log
endlocal
exit /b 0
