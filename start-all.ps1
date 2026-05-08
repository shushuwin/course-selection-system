param(
    [switch]$Build,
    [switch]$NoBuild,
    [int]$FrontendPort = 80
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$ToolsDir = Join-Path $Root ".tools"
$StateDir = Join-Path $ToolsDir "local-start"
$LogDir = Join-Path $StateDir "logs"
$PidFile = Join-Path $StateDir "pids.json"

New-Item -ItemType Directory -Force -Path $StateDir, $LogDir | Out-Null

function Write-Step {
    param([string]$Message)
    [Console]::WriteLine("[start-all] $Message")
}

function Resolve-FirstPath {
    param([string[]]$Candidates)

    foreach ($candidate in $Candidates) {
        if ([string]::IsNullOrWhiteSpace($candidate)) {
            continue
        }

        if ($candidate.Contains("*")) {
            $match = Get-ChildItem -Path $candidate -ErrorAction SilentlyContinue |
                Sort-Object FullName |
                Select-Object -First 1
            if ($match) {
                return $match.FullName
            }
        } elseif (Test-Path -LiteralPath $candidate) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }

    return $null
}

function Resolve-CommandPath {
    param([string]$Name)

    $command = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) {
        return $command.Source
    }

    return $null
}

function Test-PortInUse {
    param([int]$Port)

    $client = $null
    try {
        $client = [System.Net.Sockets.TcpClient]::new()
        $asyncResult = $client.BeginConnect("127.0.0.1", $Port, $null, $null)
        $connected = $asyncResult.AsyncWaitHandle.WaitOne(300)
        if ($connected) {
            $client.EndConnect($asyncResult)
            return $true
        }
        return $false
    } catch {
        return $false
    } finally {
        if ($client) {
            $client.Close()
        }
    }
}

function Test-PortAvailable {
    param([int]$Port)

    $listener = $null
    try {
        $endpoint = [System.Net.IPEndPoint]::new([System.Net.IPAddress]::Any, $Port)
        $listener = [System.Net.Sockets.TcpListener]::new($endpoint)
        $listener.Start()
        return $true
    } catch {
        return $false
    } finally {
        if ($listener) {
            $listener.Stop()
        }
    }
}

function Wait-Port {
    param(
        [int]$Port,
        [int]$TimeoutSeconds,
        [string]$Name
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-PortInUse -Port $Port) {
            Write-Step "$Name is listening on port $Port."
            return $true
        }
        Start-Sleep -Seconds 1
    }

    Write-Warning "$Name did not open port $Port within ${TimeoutSeconds}s. Check logs in $LogDir."
    return $false
}

function Find-FreePort {
    param(
        [int]$Preferred,
        [int]$MaxProbe = 20
    )

    for ($port = $Preferred; $port -lt ($Preferred + $MaxProbe); $port++) {
        if (Test-PortAvailable -Port $port) {
            return $port
        }
    }

    throw "No free frontend port found from $Preferred to $($Preferred + $MaxProbe - 1)."
}

function Start-ManagedProcess {
    param(
        [string]$Name,
        [string]$FilePath,
        [string[]]$ArgumentList,
        [string]$WorkingDirectory,
        [string]$OutFile,
        [string]$ErrFile
    )

    Write-Step "Starting $Name ..."
    $process = Start-Process `
        -FilePath $FilePath `
        -ArgumentList $ArgumentList `
        -WorkingDirectory $WorkingDirectory `
        -WindowStyle Hidden `
        -RedirectStandardOutput $OutFile `
        -RedirectStandardError $ErrFile `
        -PassThru

    return [pscustomobject]@{
        name = $Name
        pid = $process.Id
        file = $FilePath
        startedAt = (Get-Date).ToString("s")
    }
}

function Stop-ManagedProcessTree {
    param(
        [int]$ProcessId,
        [string]$Name
    )

    $target = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
    if (-not $target) {
        return
    }

    Write-Step "Stopping stale $Name process tree PID $ProcessId ..."
    $taskkill = Resolve-CommandPath "taskkill.exe"
    if ($taskkill) {
        & $taskkill /PID $ProcessId /T /F | Out-Null
    } else {
        Stop-Process -Id $ProcessId -Force
    }

    try {
        Wait-Process -Id $ProcessId -Timeout 10 -ErrorAction SilentlyContinue
    } catch {
        Write-Warning "$Name process PID $ProcessId did not exit within 10s."
    }
}

function Assert-PortNotBlockedByUnmanagedBackend {
    param(
        [int]$Port,
        [string]$Reason
    )

    if (Test-PortInUse -Port $Port) {
        throw "$Reason Backend port $Port is already in use by a process not managed by this script. Run .\stop-all.bat or close the existing backend process, then start again."
    }
}

function Get-LogTail {
    param(
        [string]$Path,
        [int]$Lines = 20
    )

    if (Test-Path -LiteralPath $Path) {
        try {
            return (Get-Content -LiteralPath $Path -Tail $Lines -ErrorAction Stop) -join [Environment]::NewLine
        } catch {
            return ""
        }
    }
    return ""
}

function Require-Path {
    param(
        [string]$Path,
        [string]$Message
    )

    if ([string]::IsNullOrWhiteSpace($Path) -or -not (Test-Path -LiteralPath $Path)) {
        throw $Message
    }
}

function Get-LatestBackendInput {
    param([string]$ProjectRoot)

    $moduleNames = @(
        "ruoyi-admin",
        "ruoyi-common",
        "ruoyi-framework",
        "ruoyi-generator",
        "ruoyi-quartz",
        "ruoyi-system"
    )

    $files = @()
    $rootPom = Join-Path $ProjectRoot "pom.xml"
    if (Test-Path -LiteralPath $rootPom) {
        $files += Get-Item -LiteralPath $rootPom
    }

    foreach ($moduleName in $moduleNames) {
        $moduleDir = Join-Path $ProjectRoot $moduleName
        $modulePom = Join-Path $moduleDir "pom.xml"
        $srcDir = Join-Path $moduleDir "src"

        if (Test-Path -LiteralPath $modulePom) {
            $files += Get-Item -LiteralPath $modulePom
        }
        if (Test-Path -LiteralPath $srcDir) {
            $files += Get-ChildItem -LiteralPath $srcDir -Recurse -File -ErrorAction SilentlyContinue
        }
    }

    $files |
        Sort-Object LastWriteTimeUtc -Descending |
        Select-Object -First 1
}

function Test-BackendBuildNeeded {
    param(
        [string]$JarPath,
        [string]$ProjectRoot
    )

    if (-not (Test-Path -LiteralPath $JarPath)) {
        return $true
    }

    $latestInput = Get-LatestBackendInput -ProjectRoot $ProjectRoot
    if ($null -eq $latestInput) {
        return $false
    }

    $jar = Get-Item -LiteralPath $JarPath
    return ($latestInput.LastWriteTimeUtc -gt $jar.LastWriteTimeUtc)
}

$javaHome = Resolve-FirstPath @(
    (Join-Path $ToolsDir "jdk-17*\"),
    $env:JAVA_HOME
)
$java = if ($javaHome) { Join-Path $javaHome "bin\java.exe" } else { Resolve-CommandPath "java.exe" }
$mvn = Resolve-FirstPath @(
    (Join-Path $ToolsDir "apache-maven-*\bin\mvn.cmd"),
    (Resolve-CommandPath "mvn.cmd")
)
$mysql = Resolve-FirstPath @(
    $env:MYSQLD_PATH,
    (Join-Path $ToolsDir "mysql*\bin\mysqld.exe"),
    "D:\phpstudy_pro\Extensions\MySQL*\bin\mysqld.exe",
    (Resolve-CommandPath "mysqld.exe")
)
$redis = Resolve-FirstPath @(
    (Join-Path $ToolsDir "redis\redis-server.exe"),
    (Resolve-CommandPath "redis-server.exe")
)
$npm = Resolve-CommandPath "npm.cmd"
if (-not $npm) {
    $npm = Resolve-CommandPath "npm"
}

Require-Path $java "Java was not found. Expected bundled JDK under .tools or java.exe on PATH."
Require-Path $mvn "Maven was not found. Expected bundled Maven under .tools or mvn.cmd on PATH."
Require-Path $mysql "MySQL server was not found. Set MYSQLD_PATH or install phpStudy MySQL."
Require-Path $redis "Redis server was not found. Expected .tools\redis\redis-server.exe or redis-server.exe on PATH."
Require-Path $npm "npm was not found. Install Node.js or add npm to PATH."

if ($javaHome) {
    $env:JAVA_HOME = $javaHome
}
$env:MAVEN_HOME = Split-Path -Parent (Split-Path -Parent $mvn)
$env:Path = "$(Split-Path -Parent $java);$(Split-Path -Parent $mvn);$env:Path"

$existing = @{}
if (Test-Path -LiteralPath $PidFile) {
    try {
        $items = Get-Content -Path $PidFile -Raw | ConvertFrom-Json
        foreach ($item in @($items)) {
            if ($null -ne $item -and $item.PSObject.Properties["pid"] -and $item.PSObject.Properties["name"] -and (Get-Process -Id ([int]$item.pid) -ErrorAction SilentlyContinue)) {
                $existing[[string]$item.name] = $item
            }
        }
    } catch {
        Write-Warning "Ignoring unreadable PID file: $PidFile"
    }
}

$managed = @($existing.Values)
$mysqlData = Join-Path $ToolsDir "mysql-data"
$backendJar = Join-Path $Root "ruoyi-admin\target\ruoyi-admin.jar"
$uiDir = Join-Path $Root "ruoyi-ui"

Require-Path $mysqlData "MySQL data directory is missing: $mysqlData"
Require-Path $uiDir "Frontend directory is missing: $uiDir"

if ($Build -and $NoBuild) {
    throw "Use either -Build or -NoBuild, not both."
}

$backendBuildRequired = (-not $NoBuild) -and ($Build -or (Test-BackendBuildNeeded -JarPath $backendJar -ProjectRoot $Root))
if ($backendBuildRequired) {
    if ($Build) {
        Write-Step "Backend build requested."
    } elseif (-not (Test-Path -LiteralPath $backendJar)) {
        Write-Step "Backend jar is missing; building it."
    } else {
        $latestBackendInput = Get-LatestBackendInput -ProjectRoot $Root
        Write-Step "Backend sources changed after the jar ($($latestBackendInput.Name)); rebuilding."
    }

    if ($existing.ContainsKey("backend")) {
        Stop-ManagedProcessTree -ProcessId ([int]$existing["backend"].pid) -Name "backend"
        $existing.Remove("backend")
        $managed = @($managed | Where-Object { $_.name -ne "backend" })
    } elseif (Test-PortInUse -Port 8080) {
        Assert-PortNotBlockedByUnmanagedBackend -Port 8080 -Reason "Backend must be rebuilt before startup."
    }

    Write-Step "Building backend jar ..."
    Push-Location $Root
    try {
        & $mvn clean package "-DskipTests"
        if ($LASTEXITCODE -ne 0) {
            throw "Maven build failed with exit code $LASTEXITCODE."
        }
    } finally {
        Pop-Location
    }
}

Require-Path $backendJar "Backend jar is missing: $backendJar. Run .\start-all.ps1 -Build once."

if ($existing.ContainsKey("mysql")) {
    Write-Step "MySQL is already managed with PID $($existing["mysql"].pid)."
} elseif (Test-PortInUse -Port 3307) {
    Write-Step "MySQL port 3307 is already in use; keeping the existing service."
} else {
    $managed += Start-ManagedProcess `
        -Name "mysql" `
        -FilePath $mysql `
        -ArgumentList @(
            "--no-defaults",
            "--console",
            "--datadir=$mysqlData",
            "--port=3307",
            "--character-set-server=utf8mb4",
            "--collation-server=utf8mb4_general_ci"
        ) `
        -WorkingDirectory $Root `
        -OutFile (Join-Path $LogDir "mysql.out.log") `
        -ErrFile (Join-Path $LogDir "mysql.err.log")
    Wait-Port -Port 3307 -TimeoutSeconds 30 -Name "MySQL" | Out-Null
}

if ($existing.ContainsKey("redis")) {
    Write-Step "Redis is already managed with PID $($existing["redis"].pid)."
} elseif (Test-PortInUse -Port 6379) {
    Write-Step "Redis port 6379 is already in use; keeping the existing service."
} else {
    $redisConf = Join-Path $ToolsDir "redis\redis.windows.conf"
    $redisArgs = if (Test-Path -LiteralPath $redisConf) { @($redisConf, "--port", "6379") } else { @("--port", "6379") }
    $managed += Start-ManagedProcess `
        -Name "redis" `
        -FilePath $redis `
        -ArgumentList $redisArgs `
        -WorkingDirectory (Split-Path -Parent $redis) `
        -OutFile (Join-Path $LogDir "redis.out.log") `
        -ErrFile (Join-Path $LogDir "redis.err.log")
    Wait-Port -Port 6379 -TimeoutSeconds 15 -Name "Redis" | Out-Null
}

if ($existing.ContainsKey("backend")) {
    Write-Step "Backend is already managed with PID $($existing["backend"].pid)."
} elseif (Test-PortInUse -Port 8080) {
    if ($backendBuildRequired) {
        Assert-PortNotBlockedByUnmanagedBackend -Port 8080 -Reason "Backend jar was rebuilt, but the port is still blocked."
    }
    Write-Step "Backend port 8080 is already in use; keeping the existing service."
} else {
    $backendOutLog = Join-Path $LogDir "backend.out.log"
    $backendErrLog = Join-Path $LogDir "backend.err.log"
    $managed += Start-ManagedProcess `
        -Name "backend" `
        -FilePath $java `
        -ArgumentList @(
            "-Xms256m",
            "-Xmx1024m",
            "-XX:MetaspaceSize=128m",
            "-XX:MaxMetaspaceSize=512m",
            "-jar",
            $backendJar
        ) `
        -WorkingDirectory $Root `
        -OutFile $backendOutLog `
        -ErrFile $backendErrLog
    if (-not (Wait-Port -Port 8080 -TimeoutSeconds 90 -Name "Backend")) {
        $tail = Get-LogTail -Path $backendErrLog
        if ([string]::IsNullOrWhiteSpace($tail)) {
            $tail = Get-LogTail -Path $backendOutLog
        }
        if (-not [string]::IsNullOrWhiteSpace($tail)) {
            Write-Warning "Backend log tail:$([Environment]::NewLine)$tail"
        }
    }
}

if (-not (Test-Path -LiteralPath (Join-Path $uiDir "node_modules"))) {
    Write-Step "Installing frontend dependencies ..."
    Push-Location $uiDir
    try {
        & $npm install
        if ($LASTEXITCODE -ne 0) {
            throw "npm install failed with exit code $LASTEXITCODE."
        }
    } finally {
        Pop-Location
    }
}

$actualFrontendPort = $FrontendPort
if ($existing.ContainsKey("frontend")) {
    Write-Step "Frontend is already managed with PID $($existing["frontend"].pid)."
} elseif (Test-PortInUse -Port $FrontendPort) {
    Write-Warning "Frontend port $FrontendPort is already in use; not starting another frontend. Use -FrontendPort <port> if you want a different port."
} else {
    $actualFrontendPort = Find-FreePort -Preferred $FrontendPort
    $env:port = "$actualFrontendPort"
    $env:NODE_OPTIONS = "--openssl-legacy-provider"

    $managed += Start-ManagedProcess `
        -Name "frontend" `
        -FilePath $npm `
        -ArgumentList @("run", "dev", "--", "--port", "$actualFrontendPort") `
        -WorkingDirectory $uiDir `
        -OutFile (Join-Path $LogDir "frontend.out.log") `
        -ErrFile (Join-Path $LogDir "frontend.err.log")
    Wait-Port -Port $actualFrontendPort -TimeoutSeconds 90 -Name "Frontend" | Out-Null
}

$managed | ConvertTo-Json -Depth 4 | Set-Content -Path $PidFile -Encoding UTF8

[Console]::WriteLine("")
[Console]::WriteLine("Local environment started.")
[Console]::WriteLine("Frontend: http://localhost:$actualFrontendPort")
[Console]::WriteLine("Backend:  http://localhost:8080")
[Console]::WriteLine("MySQL:    localhost:3307 / database ry-vue / user root / empty password")
[Console]::WriteLine("Redis:    localhost:6379")
[Console]::WriteLine("Logs:     $LogDir")
[Console]::WriteLine("Stop:     .\stop-all.bat")
