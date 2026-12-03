@echo off
REM ==========================================================
REM  build.bat - compile all Java files and deploy to Tomcat
REM  App URL after deploy: http://localhost:8080/library
REM ==========================================================
cd /d "%~dp0"

if "%JAVA_HOME%"=="" (
    echo ERROR: JAVA_HOME is not set. Run scripts\setup-env.ps1 and open a new terminal.
    exit /b 1
)
if "%CATALINA_HOME%"=="" (
    echo ERROR: CATALINA_HOME is not set. Run scripts\setup-env.ps1 and open a new terminal.
    exit /b 1
)

echo [1/4] Cleaning web\WEB-INF\classes ...
if exist web\WEB-INF\classes rmdir /s /q web\WEB-INF\classes
mkdir web\WEB-INF\classes

echo [2/4] Compiling Java sources ...
dir /s /b src\*.java > sources.txt
"%JAVA_HOME%\bin\javac" -encoding UTF-8 -d web\WEB-INF\classes -cp "%CATALINA_HOME%\lib\servlet-api.jar;web\WEB-INF\lib\*" @sources.txt
if errorlevel 1 (
    del sources.txt
    echo BUILD FAILED - fix the errors above.
    exit /b 1
)
del sources.txt

echo [3/4] Copying db.properties ...
copy /Y src\db.properties web\WEB-INF\classes\db.properties >nul
REM save the project folder (with / slashes) so the help page can show logs\auto-setup.log
set PROJ=%~dp0
set PROJ=%PROJ:\=/%
echo project.dir=%PROJ%> web\WEB-INF\classes\app.properties

echo [4/4] Deploying to %CATALINA_HOME%\webapps\library ...
REM (if Tomcat is running, Windows keeps the jars locked, so some files may not delete - that is OK)
if exist "%CATALINA_HOME%\webapps\library" rmdir /s /q "%CATALINA_HOME%\webapps\library" 2>nul
xcopy /E /I /Y /Q web "%CATALINA_HOME%\webapps\library" >nul
REM touch web.xml so a running Tomcat notices the change and reloads the app
copy /b "%CATALINA_HOME%\webapps\library\WEB-INF\web.xml" +,, "%CATALINA_HOME%\webapps\library\WEB-INF\web.xml" >nul

echo.
echo BUILD SUCCESSFUL. Open http://localhost:8080/library
exit /b 0
