@echo off
setlocal
cd /d "%~dp0"
title ONLINE STORE - local launcher
echo ============================================================
echo   ONLINE STORE - starting local API + website
echo ============================================================
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0START-LOCAL-SERVER.ps1" %*
if errorlevel 1 (
  echo.
  echo Startup failed. Read the red error message above.
  echo For the step-by-step guide open SETUP-GUIDE.md
  echo.
  pause
  exit /b 1
)
echo.
echo You can close this launcher window. Keep the API and WEB windows open.
timeout /t 8 >nul
endlocal
