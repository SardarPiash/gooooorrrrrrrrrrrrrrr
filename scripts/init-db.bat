@echo off
REM ==========================================================
REM  init-db.bat - (re)creates all tables and loads sample data
REM  Safe to run many times: schema.sql drops the old tables first.
REM  MySQL must be running (use run.bat or setup-env.ps1 first).
REM ==========================================================
set MYSQL=C:\dev\tools\mysql\bin\mysql.exe
set DBDIR=%~dp0..\database

echo Creating tables...
"%MYSQL%" -u libuser -plib123 --default-character-set=utf8mb4 < "%DBDIR%\schema.sql"
if errorlevel 1 goto failed

echo Loading sample data...
"%MYSQL%" -u libuser -plib123 --default-character-set=utf8mb4 < "%DBDIR%\seed.sql"
if errorlevel 1 goto failed

echo Database library_db is ready.
exit /b 0

:failed
echo ERROR: database setup failed. Is MySQL running on port 3306?
exit /b 1
