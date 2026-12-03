# =====================================================================
#  setup-env.ps1  -  one-time (re-runnable) environment setup
#  Installs JDK 21, MySQL 8.4 LTS (zip), Tomcat 10.1 (zip) and the
#  library jars into C:\dev\tools, without needing admin rights.
#  Run:  powershell -ExecutionPolicy Bypass -File scripts\setup-env.ps1
# =====================================================================
# 'Continue' because mysqld/mysql print normal messages on stderr; real problems use "throw"
$ErrorActionPreference = 'Continue'
$ProgressPreference    = 'SilentlyContinue'   # makes Invoke-WebRequest much faster

$Tools      = 'C:\dev\tools'
$Downloads  = "$Tools\downloads"
$Project    = Split-Path -Parent $PSScriptRoot
$MySqlVer   = '8.4.11'
$TomcatVer  = '10.1.62'
$ConnVer    = '9.7.0'
$MySqlPort  = 3306

New-Item -ItemType Directory -Force $Tools, $Downloads, "$Project\lib", "$Project\web\WEB-INF\lib" | Out-Null

function Get-File($url, $out) {
    # skip files that were already downloaded completely
    if ((Test-Path $out) -and ((Get-Item $out).Length -gt 0)) { return }
    Write-Host "Downloading $url"
    # curl.exe ships with Windows 10/11 and is much faster than Invoke-WebRequest
    curl.exe -L --fail --silent --show-error -o $out $url
    if ($LASTEXITCODE -ne 0) { Remove-Item $out -ErrorAction SilentlyContinue; throw "Download failed: $url" }
}

# Extracts a zip whose single top-level folder becomes $target
function Expand-ZipTo($zip, $target) {
    $tmp = "$Downloads\extract_tmp"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    # .NET's ZipFile is fast and handles every zip (Windows tar.exe fails on some)
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp)
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    Move-Item $inner.FullName $target
    Remove-Item -Recurse -Force $tmp
}

# ---------- 1. JDK 21 (Temurin ZIP) ----------
$jdk = "$Tools\jdk-21"
if (-not (Test-Path "$jdk\bin\javac.exe")) {
    $zip = "$Downloads\temurin21.zip"
    Get-File 'https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse' $zip
    Expand-ZipTo $zip $jdk
}

# ---------- 2. VC++ runtime (needed by mysqld) ----------
if (-not (Test-Path "$env:WINDIR\System32\vcruntime140_1.dll")) {
    Write-Host 'Installing VC++ Redistributable via winget...'
    winget install --id Microsoft.VCRedist.2015+.x64 -e --accept-source-agreements --accept-package-agreements
}

# ---------- 3. MySQL 8.4 LTS (ZIP) ----------
$mysql = "$Tools\mysql"
if (-not (Test-Path "$mysql\bin\mysqld.exe")) {
    $zip = "$Downloads\mysql-$MySqlVer-winx64.zip"
    Get-File "https://cdn.mysql.com/Downloads/MySQL-8.4/mysql-$MySqlVer-winx64.zip" $zip
    Expand-ZipTo $zip $mysql
}
@"
[mysqld]
basedir=C:/dev/tools/mysql
datadir=C:/dev/tools/mysql/data
port=$MySqlPort
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
[client]
port=$MySqlPort
default-character-set=utf8mb4
"@ | Set-Content -Encoding ASCII "$mysql\my.ini"

$freshInit = $false
if (-not (Test-Path "$mysql\data")) {
    Write-Host 'Initializing MySQL data directory...'
    & "$mysql\bin\mysqld.exe" --defaults-file="$mysql\my.ini" --initialize-insecure --console
    $freshInit = $true
}

# Start mysqld in the background (not as a service, no admin needed)
if (-not (Get-NetTCPConnection -State Listen -LocalPort $MySqlPort -ErrorAction SilentlyContinue)) {
    Start-Process -FilePath "$mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=$mysql\my.ini" -WindowStyle Hidden
    for ($i = 0; $i -lt 60; $i++) {
        if (Get-NetTCPConnection -State Listen -LocalPort $MySqlPort -ErrorAction SilentlyContinue) { break }
        Start-Sleep -Seconds 1
    }
}

$sql = @"
ALTER USER 'root'@'localhost' IDENTIFIED BY 'root123';
CREATE DATABASE IF NOT EXISTS library_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'libuser'@'localhost' IDENTIFIED BY 'lib123';
GRANT ALL PRIVILEGES ON library_db.* TO 'libuser'@'localhost';
FLUSH PRIVILEGES;
"@
if ($freshInit) { $sql | & "$mysql\bin\mysql.exe" -u root }           # root has empty password right after init
else            { $sql | & "$mysql\bin\mysql.exe" -u root -proot123 }

# ---------- 4. Tomcat 10.1 ----------
$tomcat = "$Tools\tomcat"
if (-not (Test-Path "$tomcat\bin\startup.bat")) {
    $zip = "$Downloads\apache-tomcat-$TomcatVer-windows-x64.zip"
    Get-File "https://dlcdn.apache.org/tomcat/tomcat-10/v$TomcatVer/bin/apache-tomcat-$TomcatVer-windows-x64.zip" $zip
    Expand-ZipTo $zip $tomcat
}

# ---------- 5. Library jars from Maven Central ----------
$jars = @(
    "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/$ConnVer/mysql-connector-j-$ConnVer.jar",
    'https://repo1.maven.org/maven2/jakarta/servlet/jsp/jstl/jakarta.servlet.jsp.jstl-api/3.0.0/jakarta.servlet.jsp.jstl-api-3.0.0.jar',
    'https://repo1.maven.org/maven2/org/glassfish/web/jakarta.servlet.jsp.jstl/3.0.1/jakarta.servlet.jsp.jstl-3.0.1.jar'
)
foreach ($u in $jars) {
    $name = Split-Path $u -Leaf
    Get-File $u "$Project\lib\$name"
    Copy-Item "$Project\lib\$name" "$Project\web\WEB-INF\lib\$name" -Force
}

# ---------- 6. User environment variables ----------
[Environment]::SetEnvironmentVariable('JAVA_HOME', $jdk, 'User')
[Environment]::SetEnvironmentVariable('CATALINA_HOME', $tomcat, 'User')
$userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if ($userPath -notlike "*$jdk\bin*") {
    [Environment]::SetEnvironmentVariable('Path', "$jdk\bin;$userPath".TrimEnd(';'), 'User')
}
$env:JAVA_HOME = $jdk; $env:CATALINA_HOME = $tomcat; $env:Path = "$jdk\bin;$env:Path"

Write-Host "`n===== Versions ====="
& "$jdk\bin\java.exe" -version
& "$jdk\bin\javac.exe" -version
& "$mysql\bin\mysqld.exe" --version
& "$tomcat\bin\version.bat" | Select-String 'Server version'
Write-Host "`nSetup complete. Open a NEW terminal so JAVA_HOME / CATALINA_HOME are picked up."
