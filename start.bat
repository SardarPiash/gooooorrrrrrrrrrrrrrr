@echo off
REM ==========================================================
REM  start.bat - ONE command to install everything that is
REM  missing, load the database (first time) and run the app.
REM  Just double-click it, or type:  start.bat
REM ==========================================================
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\auto-setup.ps1"
echo.
pause
