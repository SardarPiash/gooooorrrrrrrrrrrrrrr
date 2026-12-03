@echo off
REM ==========================================================
REM  stop.bat - stop Tomcat and MySQL
REM ==========================================================
if "%CATALINA_HOME%"=="" set CATALINA_HOME=C:\dev\tools\tomcat
if "%JAVA_HOME%"=="" set JAVA_HOME=C:\dev\tools\jdk-21

echo Stopping Tomcat ...
call "%CATALINA_HOME%\bin\shutdown.bat"

echo Stopping MySQL ...
"C:\dev\tools\mysql\bin\mysqladmin.exe" -u root -proot123 shutdown

echo Done.
