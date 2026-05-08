$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$PidFile = Join-Path $Root ".tools\local-start\pids.json"

function Stop-ManagedProcessTree {
    param(
        [int]$ProcessId,
        [string]$Name
    )

    $process = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
    if (-not $process) {
        Write-Host "[stop-all] $Name (PID $ProcessId) is not running."
        return
    }

    Write-Host "[stop-all] Stopping $Name process tree PID $ProcessId ..."
    $taskkill = Get-Command "taskkill.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($taskkill) {
        & $taskkill.Source /PID $ProcessId /T /F | Out-Null
    } else {
        Stop-Process -Id $ProcessId -Force
    }

    try {
        Wait-Process -Id $ProcessId -Timeout 10 -ErrorAction SilentlyContinue
    } catch {
        Write-Warning "[stop-all] $Name process PID $ProcessId did not exit within 10s."
    }
}

if (-not (Test-Path -LiteralPath $PidFile)) {
    Write-Host "[stop-all] No managed PID file found: $PidFile"
    exit 0
}

$items = Get-Content -Path $PidFile -Raw | ConvertFrom-Json
if ($null -eq $items) {
    Write-Host "[stop-all] PID file is empty."
    Remove-Item -LiteralPath $PidFile -Force
    exit 0
}

foreach ($item in @($items)) {
    if ($null -eq $item -or -not $item.PSObject.Properties["pid"] -or -not $item.PSObject.Properties["name"]) {
        continue
    }

    $processId = [int]$item.pid
    Stop-ManagedProcessTree -ProcessId $processId -Name ([string]$item.name)
}

Remove-Item -LiteralPath $PidFile -Force
Write-Host "[stop-all] Done."
