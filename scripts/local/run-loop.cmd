@echo off
rem 本地常驻：崩溃后 5 秒自动重启。由 start-hidden.vbs 以隐藏窗口调用。
setlocal
cd /d "%~dp0..\.."

:loop
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\local\serve.ps1" -Port 8000 >> "logs\local-loop.log" 2>&1
echo [%date% %time%] serve.ps1 exited with %ERRORLEVEL%, restarting in 5s >> "logs\local-loop.log"
timeout /t 5 /nobreak >nul
goto loop
