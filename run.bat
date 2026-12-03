@echo off
REM ==========================================================
REM  run.bat - start MySQL (if needed) and Tomcat, then open the browser
REM ==========================================================
set MYSQL_HOME=C:\dev\tools\mysql
if "%CATALINA_HOME%"=="" set CATALINA_HOME=C:\dev\tools\tomcat
if "%JAVA_HOME%"=="" set JAVA_HOME=C:\dev\tools\jdk-21

REM ---- 1. MySQL ----
netstat -ano | findstr /r /c:":3306 .*LISTENING" >nul
if errorlevel 1 (
    echo Starting MySQL ...
    powershell -NoProfile -Command "Start-Process -FilePath '%MYSQL_HOME%\bin\mysqld.exe' -ArgumentList '--defaults-file=%MYSQL_HOME%\my.ini' -WindowStyle Hidden"
) else (
    echo MySQL is already running.
)

set /a tries=0
:waitmysql
netstat -ano | findstr /r /c:":3306 .*LISTENING" >nul
if not errorlevel 1 goto mysqlready
set /a tries+=1
if %tries% geq 30 (
    echo ERROR: MySQL did not start. Look at %MYSQL_HOME%\data\*.err
    exit /b 1
)
ping -n 2 127.0.0.1 >nul
goto waitmysql
:mysqlready
echo MySQL is ready on port 3306.

REM ---- 2. Tomcat ----
netstat -ano | findstr /r /c:":8080 .*LISTENING" >nul
if errorlevel 1 (
    echo Starting Tomcat ...
    call "%CATALINA_HOME%\bin\startup.bat"
) else (
    echo Tomcat is already running.
)

set /a tries=0
:waittomcat
netstat -ano | findstr /r /c:":8080 .*LISTENING" >nul
if not errorlevel 1 goto tomcatready
set /a tries+=1
if %tries% geq 30 (
    echo ERROR: Tomcat did not start. Look at %CATALINA_HOME%\logs
    exit /b 1
)
ping -n 2 127.0.0.1 >nul
goto waittomcat
:tomcatready
REM give Tomcat a few seconds to deploy the app
ping -n 6 127.0.0.1 >nul

echo Opening http://localhost:8080/library
start "" http://localhost:8080/library
