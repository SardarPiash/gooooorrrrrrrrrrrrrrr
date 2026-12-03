# =====================================================================
#  auto-setup.ps1  -  ONE command: install what is missing, then run.
#
#  What it does (each step is skipped if it is already done):
#    1. JDK 17+      -> winget (asks for permission) -> fallback: ZIP download
#    2. VC++ runtime -> winget (asks for permission) -> fallback: direct installer
#    3. MySQL 8.4    -> ZIP download (3 mirrors)
#    4. Tomcat 10.1  -> ZIP download (3 mirrors)
#    5. Library jars -> Maven Central (2 mirrors)
#    6. Start MySQL, create database + user
#    7. Load tables + sample data (ONLY the first time)
#    8. Build the project and start Tomcat, open the browser
#
#  Any error is written to logs\auto-setup.log and the script keeps going.
#  Run it with:   start.bat     (or double-click start.bat)
# =====================================================================

$ErrorActionPreference = 'Continue'
$ProgressPreference    = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ---------------- settings ----------------
$Project    = Split-Path -Parent $PSScriptRoot
$Tools      = 'C:\dev\tools'
$Downloads  = "$Tools\downloads"
$MySqlVer   = '8.4.11'
$TomcatVer  = '10.1.62'        # used if the "latest" lookup fails
$ConnVer    = '9.7.0'
$UacWaitSec = 300              # time the user gets to click "Yes" on the permission popup
$LogDir     = "$Project\logs"
$LogFile    = "$LogDir\auto-setup.log"

New-Item -ItemType Directory -Force $Tools, $Downloads, $LogDir | Out-Null

# ---------------- logging ----------------
function Write-Log($msg, $level = 'INFO') {
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $level, $msg
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    $color = 'Gray'
    if ($level -eq 'OK')    { $color = 'Green' }
    if ($level -eq 'WARN')  { $color = 'Yellow' }
    if ($level -eq 'ERROR') { $color = 'Red' }
    if ($level -eq 'STEP')  { $color = 'Cyan' }
    Write-Host $line -ForegroundColor $color
}

# Runs one step. If it throws, the error is logged and we continue.
$Summary = @()
function Invoke-Step($name, [scriptblock]$action) {
    Write-Log "===== $name =====" 'STEP'
    try {
        & $action
        $script:Summary += "[ OK ]   $name"
    } catch {
        Write-Log "$name FAILED: $($_.Exception.Message)" 'ERROR'
        $script:Summary += "[FAIL]   $name  (see log)"
    }
}

# Runs a program and returns @{ExitCode; Out; Err}. Optional text is sent to stdin.
function Invoke-Native($exe, [string[]]$arguments, $stdinText = $null, $timeoutSec = 600) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $quoted = @()
    foreach ($a in $arguments) {
        if ($a -match '\s') { $quoted += '"' + $a + '"' } else { $quoted += $a }
    }
    $psi.Arguments = $quoted -join ' '
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.RedirectStandardInput = $true
    $psi.CreateNoWindow = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    if ($stdinText) { $p.StandardInput.Write($stdinText) }
    $p.StandardInput.Close()
    $outTask = $p.StandardOutput.ReadToEndAsync()
    $errTask = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit($timeoutSec * 1000)) {
        try { $p.Kill() } catch {}
        return @{ ExitCode = -999; Out = ''; Err = "timeout after $timeoutSec s" }
    }
    return @{ ExitCode = $p.ExitCode; Out = $outTask.Result; Err = $errTask.Result }
}

function Test-PortListening($port) {
    return [bool](Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue)
}

# Path of the program that is listening on a port (or $null)
function Get-PortOwnerPath($port) {
    $c = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $c) { return $null }
    $proc = Get-CimInstance Win32_Process -Filter "ProcessId = $($c.OwningProcess)" -ErrorAction SilentlyContinue
    if ($proc) { return "$($proc.ExecutablePath) $($proc.CommandLine)" }
    return 'unknown'
}

# ---------------- downloading with fallbacks ----------------
# true if the file looks complete (big enough, and a valid zip when it is a .zip)
function Test-Download($file, $minBytes) {
    if (-not (Test-Path $file)) { return $false }
    if ((Get-Item $file).Length -lt $minBytes) { return $false }
    if ($file -like '*.zip') {
        try {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $z = [System.IO.Compression.ZipFile]::OpenRead($file)
            $count = $z.Entries.Count
            $z.Dispose()
            return ($count -gt 0)
        } catch { return $false }
    }
    return $true
}

# Tries every URL, with 3 download methods, 2 times each. Throws if all fail.
function Get-FileWithFallback($name, [string[]]$urls, $outFile, $minBytes) {
    if (Test-Download $outFile $minBytes) {
        Write-Log "$name already downloaded."
        return
    }
    foreach ($url in $urls) {
        for ($attempt = 1; $attempt -le 2; $attempt++) {
            foreach ($method in @('curl', 'bits', 'webclient')) {
                Remove-Item $outFile -Force -ErrorAction SilentlyContinue
                Write-Log "Downloading $name (try $attempt, $method): $url"
                try {
                    if ($method -eq 'curl') {
                        if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { continue }
                        $r = Invoke-Native 'curl.exe' @('-L', '--fail', '--silent', '--show-error',
                                '--retry', '3', '--retry-delay', '3', '--connect-timeout', '30', '-o', $outFile, $url) $null 1800
                        if ($r.ExitCode -ne 0) { throw "curl exit $($r.ExitCode): $($r.Err.Trim())" }
                    } elseif ($method -eq 'bits') {
                        Start-BitsTransfer -Source $url -Destination $outFile -ErrorAction Stop
                    } else {
                        (New-Object System.Net.WebClient).DownloadFile($url, $outFile)
                    }
                    if (Test-Download $outFile $minBytes) {
                        Write-Log "$name downloaded OK ($([math]::Round((Get-Item $outFile).Length / 1MB, 1)) MB)." 'OK'
                        return
                    }
                    throw 'file is incomplete or broken'
                } catch {
                    Write-Log "Download failed: $($_.Exception.Message)" 'WARN'
                }
            }
            Start-Sleep -Seconds 3
        }
    }
    Remove-Item $outFile -Force -ErrorAction SilentlyContinue
    throw "could not download $name from any mirror"
}

# Extracts a zip whose single top folder becomes $target
function Expand-ZipTo($zip, $target) {
    $tmp = "$Downloads\extract_tmp"
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    Remove-Item -Recurse -Force $target -ErrorAction SilentlyContinue
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp)
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    Move-Item $inner.FullName $target
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}

# Runs winget and waits (up to $UacWaitSec) so the user can click "Yes" on the popup.
function Install-WithWinget($id) {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        Write-Log 'winget is not available on this PC.' 'WARN'
        return $false
    }
    Write-Log "Installing $id with winget..."
    Write-Log ">>> A Windows permission popup may appear. Please click YES. Waiting up to $UacWaitSec seconds. <<<" 'WARN'
    $p = Start-Process -FilePath 'winget' -PassThru -WindowStyle Hidden -ArgumentList @(
        'install', '--id', $id, '-e', '--silent',
        '--accept-source-agreements', '--accept-package-agreements')
    if (-not $p.WaitForExit($UacWaitSec * 1000)) {
        Write-Log "winget did not finish in $UacWaitSec seconds (popup not answered?)." 'WARN'
        try { $p.Kill() } catch {}
        return $false
    }
    # 0 = installed, -1978335189 / -1978335135 = already installed / no newer version
    $code = $p.ExitCode
    if ($code -eq 0 -or $code -eq -1978335189 -or $code -eq -1978335135) {
        Write-Log "winget finished for $id." 'OK'
        return $true
    }
    Write-Log "winget failed for $id (exit code $code)." 'WARN'
    return $false
}

# ---------------- 1. Java ----------------
# Returns the major version of a JDK folder (0 if it is not a usable JDK)
function Get-JdkMajor($jdkDir) {
    if (-not $jdkDir) { return 0 }
    $javac = Join-Path $jdkDir 'bin\javac.exe'
    if (-not (Test-Path $javac)) { return 0 }
    $r = Invoke-Native $javac @('-version') $null 60
    $text = "$($r.Out) $($r.Err)"
    if ($text -match 'javac (\d+)') { return [int]$Matches[1] }
    return 0
}

function Find-Jdk {
    $candidates = @($env:JAVA_HOME, [Environment]::GetEnvironmentVariable('JAVA_HOME', 'User'),
                    [Environment]::GetEnvironmentVariable('JAVA_HOME', 'Machine'), "$Tools\jdk-21")
    foreach ($root in @("$env:ProgramFiles\Eclipse Adoptium", "$env:ProgramFiles\Java", "$env:ProgramFiles\Microsoft")) {
        if (Test-Path $root) {
            $candidates += (Get-ChildItem $root -Directory -Filter 'jdk*' | Sort-Object Name -Descending | ForEach-Object { $_.FullName })
        }
    }
    $onPath = Get-Command javac.exe -ErrorAction SilentlyContinue
    if ($onPath) { $candidates += (Split-Path (Split-Path $onPath.Source)) }
    foreach ($c in $candidates) {
        if ((Get-JdkMajor $c) -ge 17) { return $c }
    }
    return $null
}

$JdkHome = $null
Invoke-Step 'Java JDK (17 or newer)' {
    $script:JdkHome = Find-Jdk
    if ($script:JdkHome) { Write-Log "Found JDK: $script:JdkHome (nothing to install)" 'OK'; return }

    # try 1: winget (shows the permission popup)
    if (Install-WithWinget 'EclipseAdoptium.Temurin.21.JDK') { $script:JdkHome = Find-Jdk }

    # try 2: ZIP download, no admin needed
    if (-not $script:JdkHome) {
        Write-Log 'Falling back to JDK ZIP download...' 'WARN'
        $zip = "$Downloads\jdk21.zip"
        Get-FileWithFallback 'JDK 21' @(
            'https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse',
            'https://aka.ms/download-jdk/microsoft-jdk-21-windows-x64.zip'
        ) $zip 150MB
        Expand-ZipTo $zip "$Tools\jdk-21"
        $script:JdkHome = Find-Jdk
    }
    if (-not $script:JdkHome) { throw 'no JDK could be installed' }
    Write-Log "JDK ready: $script:JdkHome" 'OK'
}
if ($JdkHome) {
    $env:JAVA_HOME = $JdkHome
    $env:Path = "$JdkHome\bin;$env:Path"
    [Environment]::SetEnvironmentVariable('JAVA_HOME', $JdkHome, 'User')
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($userPath -notlike "*$JdkHome\bin*") {
        [Environment]::SetEnvironmentVariable('Path', ("$JdkHome\bin;$userPath").TrimEnd(';'), 'User')
    }
}

# ---------------- 2. VC++ runtime (needed by MySQL) ----------------
Invoke-Step 'Microsoft VC++ runtime' {
    $dlls = @('vcruntime140.dll', 'vcruntime140_1.dll', 'msvcp140.dll')
    $missing = $false
    foreach ($d in $dlls) { if (-not (Test-Path "$env:WINDIR\System32\$d")) { $missing = $true } }
    if (-not $missing) { Write-Log 'VC++ runtime already installed.' 'OK'; return }

    if (Install-WithWinget 'Microsoft.VCRedist.2015+.x64') { return }

    Write-Log 'Falling back to direct VC++ installer...' 'WARN'
    $exe = "$Downloads\vc_redist.x64.exe"
    Get-FileWithFallback 'VC++ runtime' @('https://aka.ms/vs/17/release/vc_redist.x64.exe') $exe 10MB
    for ($try = 1; $try -le 2; $try++) {
        Write-Log ">>> Please click YES on the Windows permission popup (try $try of 2). <<<" 'WARN'
        try {
            $p = Start-Process -FilePath $exe -ArgumentList '/install', '/quiet', '/norestart' -Verb RunAs -PassThru
            if ($p.WaitForExit($UacWaitSec * 1000) -and ($p.ExitCode -eq 0 -or $p.ExitCode -eq 1638 -or $p.ExitCode -eq 3010)) {
                Write-Log 'VC++ runtime installed.' 'OK'
                return
            }
            Write-Log "VC++ installer exit code: $($p.ExitCode)" 'WARN'
        } catch {
            Write-Log "Permission popup was cancelled or failed: $($_.Exception.Message)" 'WARN'
        }
    }
    throw 'VC++ runtime not installed (MySQL may not start)'
}

# ---------------- 3. MySQL ----------------
$MySql = "$Tools\mysql"
$MySqlPort = 3306
Invoke-Step "MySQL $MySqlVer" {
    if (Test-Path "$MySql\bin\mysqld.exe") { Write-Log 'MySQL already installed.' 'OK'; return }
    $zip = "$Downloads\mysql-$MySqlVer-winx64.zip"
    Get-FileWithFallback "MySQL $MySqlVer" @(
        "https://cdn.mysql.com/Downloads/MySQL-8.4/mysql-$MySqlVer-winx64.zip",
        "https://dev.mysql.com/get/Downloads/MySQL-8.4/mysql-$MySqlVer-winx64.zip",
        "https://downloads.mysql.com/archives/get/p/23/file/mysql-$MySqlVer-winx64.zip"
    ) $zip 200MB
    Expand-ZipTo $zip $MySql
    Write-Log 'MySQL installed.' 'OK'
}

# ---------------- 4. Tomcat ----------------
$Tomcat = "$Tools\tomcat"
Invoke-Step 'Apache Tomcat 10.1' {
    if (Test-Path "$Tomcat\bin\startup.bat") { Write-Log 'Tomcat already installed.' 'OK'; return }
    $ver = $TomcatVer
    try {   # find the newest 10.1.x
        $page = (Invoke-WebRequest -UseBasicParsing 'https://dlcdn.apache.org/tomcat/tomcat-10/' -TimeoutSec 30).Content
        $all = [regex]::Matches($page, 'v(10\.1\.\d+)/') | ForEach-Object { $_.Groups[1].Value }
        $newest = $all | Sort-Object { [int]($_.Split('.')[2]) } | Select-Object -Last 1
        if ($newest) { $ver = $newest }
    } catch { Write-Log 'Could not look up the newest Tomcat, using the default version.' 'WARN' }
    $zip = "$Downloads\apache-tomcat-$ver-windows-x64.zip"
    Get-FileWithFallback "Tomcat $ver" @(
        "https://dlcdn.apache.org/tomcat/tomcat-10/v$ver/bin/apache-tomcat-$ver-windows-x64.zip",
        "https://archive.apache.org/dist/tomcat/tomcat-10/v$ver/bin/apache-tomcat-$ver-windows-x64.zip",
        "https://archive.apache.org/dist/tomcat/tomcat-10/v$TomcatVer/bin/apache-tomcat-$TomcatVer-windows-x64.zip"
    ) $zip 10MB
    Expand-ZipTo $zip $Tomcat
    Write-Log "Tomcat $ver installed." 'OK'
}
$env:CATALINA_HOME = $Tomcat
[Environment]::SetEnvironmentVariable('CATALINA_HOME', $Tomcat, 'User')

# ---------------- 5. Jars ----------------
Invoke-Step 'Library jars (MySQL driver + JSTL)' {
    $jars = @(
        "com/mysql/mysql-connector-j/$ConnVer/mysql-connector-j-$ConnVer.jar",
        'jakarta/servlet/jsp/jstl/jakarta.servlet.jsp.jstl-api/3.0.0/jakarta.servlet.jsp.jstl-api-3.0.0.jar',
        'org/glassfish/web/jakarta.servlet.jsp.jstl/3.0.1/jakarta.servlet.jsp.jstl-3.0.1.jar'
    )
    New-Item -ItemType Directory -Force "$Project\lib", "$Project\web\WEB-INF\lib" | Out-Null
    foreach ($j in $jars) {
        $name = Split-Path $j -Leaf
        $target = "$Project\web\WEB-INF\lib\$name"
        if (Test-Path $target) { continue }
        if (-not (Test-Path "$Project\lib\$name")) {
            Get-FileWithFallback $name @(
                "https://repo1.maven.org/maven2/$j",
                "https://maven-central.storage-download.googleapis.com/maven2/$j"
            ) "$Project\lib\$name" 10KB
        }
        Copy-Item "$Project\lib\$name" $target -Force
    }
    Write-Log 'All jars are in web\WEB-INF\lib.' 'OK'
}

# ---------------- 6. MySQL config, start, database + user ----------------
function Invoke-MySql($user, $password, $sql, $database = '') {
    $a = @('-u', $user, '--protocol=TCP', '-P', "$MySqlPort", '-N')
    if ($password) { $a += "-p$password" }
    if ($database) { $a += $database }
    return Invoke-Native "$MySql\bin\mysql.exe" $a $sql 120
}

Invoke-Step 'Start MySQL + create database' {
    if (-not (Test-Path "$MySql\bin\mysqld.exe")) { throw 'MySQL is not installed' }

    # use 3306, or 3307 if another (not our) MySQL already uses 3306
    $owner = Get-PortOwnerPath 3306
    if ($owner -and ($owner -notlike "*$MySql*")) {
        $script:MySqlPort = 3307
        Write-Log "Port 3306 is used by another program, using 3307 instead." 'WARN'
    }

    $ini = @"
[mysqld]
basedir=C:/dev/tools/mysql
datadir=C:/dev/tools/mysql/data
port=$MySqlPort
bind-address=127.0.0.1
character-set-server=utf8mb4
collation-server=utf8mb4_unicode_ci
[client]
port=$MySqlPort
default-character-set=utf8mb4
"@
    Set-Content -Path "$MySql\my.ini" -Value $ini -Encoding ASCII

    # keep db.properties on the same port
    $props = "$Project\src\db.properties"
    if (Test-Path $props) {
        $text = Get-Content $props -Raw
        $text = $text -replace 'localhost:\d+/', "localhost:$MySqlPort/"
        Set-Content -Path $props -Value $text.TrimEnd() -Encoding ASCII
    }

    $fresh = $false
    if (-not (Test-Path "$MySql\data")) {
        Write-Log 'Creating MySQL data folder (first time)...'
        $r = Invoke-Native "$MySql\bin\mysqld.exe" @("--defaults-file=$MySql\my.ini", '--initialize-insecure', '--console') $null 300
        if ($r.ExitCode -ne 0) { throw "mysqld --initialize failed: $($r.Err)" }
        $fresh = $true
    }

    if (-not (Test-PortListening $MySqlPort)) {
        Write-Log "Starting MySQL on port $MySqlPort..."
        Start-Process -FilePath "$MySql\bin\mysqld.exe" -ArgumentList "--defaults-file=$MySql\my.ini" -WindowStyle Hidden
        for ($i = 0; $i -lt 60; $i++) {
            if (Test-PortListening $MySqlPort) { break }
            Start-Sleep -Seconds 1
        }
    }
    if (-not (Test-PortListening $MySqlPort)) { throw "MySQL did not start. Check $MySql\data\*.err" }
    Write-Log "MySQL is running on port $MySqlPort." 'OK'

    # find the working root password: root123 (normal) or empty (fresh install)
    $rootPw = 'root123'
    if ((Invoke-MySql 'root' 'root123' 'SELECT 1').ExitCode -ne 0) {
        if ((Invoke-MySql 'root' '' 'SELECT 1').ExitCode -eq 0) { $rootPw = '' }
        else { throw 'cannot log in to MySQL as root (password is not root123 or empty)' }
    }
    $sql = @"
ALTER USER 'root'@'localhost' IDENTIFIED BY 'root123';
CREATE DATABASE IF NOT EXISTS library_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'libuser'@'localhost' IDENTIFIED BY 'lib123';
GRANT ALL PRIVILEGES ON library_db.* TO 'libuser'@'localhost';
FLUSH PRIVILEGES;
"@
    $r = Invoke-MySql 'root' $rootPw $sql
    if ($r.ExitCode -ne 0) { throw "database setup failed: $($r.Err)" }
    Write-Log 'Database library_db and user libuser are ready.' 'OK'
}

# ---------------- 7. Tables + sample data (first time only) ----------------
Invoke-Step 'Tables + sample data (first run only)' {
    $check = "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='library_db' AND table_name='users';"
    $r = Invoke-MySql 'libuser' 'lib123' $check
    if ($r.ExitCode -ne 0) { throw "cannot check tables: $($r.Err)" }
    if ($r.Out.Trim() -ne '0') {
        Write-Log 'Tables already exist - keeping your data (run scripts\init-db.bat to reset).' 'OK'
        return
    }
    foreach ($f in @('schema.sql', 'seed.sql')) {
        $sqlText = Get-Content "$Project\database\$f" -Raw -Encoding UTF8
        $r = Invoke-MySql 'libuser' 'lib123' $sqlText
        if ($r.ExitCode -ne 0) { throw "$f failed: $($r.Err)" }
    }
    Write-Log 'Tables created and sample data loaded.' 'OK'
}

# ---------------- 8. Build + run ----------------
$TomcatPort = 8080
Invoke-Step 'Build project' {
    if (-not $env:JAVA_HOME) { throw 'no JDK, cannot build' }
    $r = Invoke-Native 'cmd.exe' @('/c', "$Project\build.bat") $null 600
    Add-Content -Path $LogFile -Value $r.Out -Encoding UTF8
    if ($r.ExitCode -ne 0) { throw "build.bat failed: $($r.Out) $($r.Err)" }
    Write-Log 'Build successful and deployed to Tomcat.' 'OK'
}

Invoke-Step 'Start Tomcat' {
    if (-not (Test-Path "$Tomcat\bin\startup.bat")) { throw 'Tomcat is not installed' }

    # if 8080 is used by some other program, move our Tomcat to 8081
    $owner = Get-PortOwnerPath 8080
    if ($owner -and ($owner -notlike "*$Tomcat*")) {
        $script:TomcatPort = 8081
        $xml = "$Tomcat\conf\server.xml"
        (Get-Content $xml -Raw) -replace 'port="8080"', 'port="8081"' | Set-Content $xml -Encoding UTF8
        Write-Log 'Port 8080 is used by another program, Tomcat will use 8081.' 'WARN'
    }

    if (Test-PortListening $script:TomcatPort) {
        Write-Log 'Tomcat is already running (the new build reloads automatically).' 'OK'
    } else {
        Write-Log 'Starting Tomcat... (if Windows Firewall asks, you can click Allow)'
        Start-Process -FilePath "$Tomcat\bin\startup.bat" -WorkingDirectory "$Tomcat\bin" -WindowStyle Minimized
    }

    $url = "http://localhost:$($script:TomcatPort)/library/"
    for ($i = 0; $i -lt 90; $i++) {
        try {
            $resp = Invoke-WebRequest -UseBasicParsing $url -TimeoutSec 5
            if ($resp.StatusCode -eq 200) { break }
        } catch {}
        Start-Sleep -Seconds 2
    }
    $resp = $null
    try { $resp = Invoke-WebRequest -UseBasicParsing $url -TimeoutSec 5 } catch {}
    if (-not $resp -or $resp.StatusCode -ne 200) { throw "app did not answer at $url. Check $Tomcat\logs" }
    Write-Log "App is running at $url" 'OK'
    Start-Process $url
}

# ---------------- summary ----------------
Write-Host ''
Write-Host '================ SUMMARY ================' -ForegroundColor Cyan
foreach ($s in $Summary) {
    if ($s -like '*FAIL*') { Write-Host $s -ForegroundColor Red } else { Write-Host $s -ForegroundColor Green }
}
Write-Host ''
Write-Host "App:    http://localhost:$TomcatPort/library"
Write-Host "Guide:  http://localhost:$TomcatPort/library/lms-help-x7q9k2m4.html"
Write-Host 'Admin:  admin@library.com / admin123     Member: rahim@student.com / member123'
Write-Host "Log:    $LogFile"
Write-Host 'Stop:   stop.bat'
Add-Content -Path $LogFile -Value ($Summary -join "`r`n") -Encoding UTF8
