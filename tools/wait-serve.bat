@echo off
chcp 65001 >nul
REM wait-serve.bat <python> <port> - waits until serve.py answers /ping (10 tries x 1s). exit 0 = up.
set "PY=%~1"
set "PORT=%~2"
set "UP="
for /l %%i in (1,1,10) do (
  if not defined UP "%PY%" "%~dp0ping_port.py" %PORT% 2>nul && set "UP=1"
  if not defined UP timeout /t 1 >nul
)
if defined UP exit /b 0
exit /b 1
