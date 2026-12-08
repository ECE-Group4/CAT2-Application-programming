# ==============================================================================
# HBMS UNIFIED CROSS-PLATFORM QA & VERIFICATION TEST SUITE (Windows PowerShell)
# Kirinyaga University | ECE 2423: Advanced Programming - Group 4
# Case Study: County Referral Hospital Biomedical Equipment Maintenance & SLA
# ==============================================================================
$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$HbmsRoot = Split-Path -Parent $ScriptDir
$RepoRoot = Split-Path -Parent $HbmsRoot

function Resolve-PythonExe {
    $candidates = @()
    $localPy = Get-ChildItem "$env:LOCALAPPDATA\Python\pythoncore-*\python.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($localPy) { $candidates += $localPy.FullName }
    foreach ($cmdName in @('py', 'python', 'python3')) {
        $cmd = Get-Command $cmdName -ErrorAction SilentlyContinue
        if ($cmd -and $cmd.Source -notmatch 'WindowsApps') { $candidates += $cmd.Source }
    }
    foreach ($cand in $candidates) {
        try {
            & $cand --version *> $null
            if ($LASTEXITCODE -eq 0) { return $cand }
        } catch {}
    }
    return $null
}

$PythonExe = Resolve-PythonExe
$HasNet8Sdk = $false
if (Get-Command dotnet -ErrorAction SilentlyContinue) {
    try {
        $sdks = & dotnet --list-sdks 2>$null
        if ($sdks -match '^8\.') { $HasNet8Sdk = $true }
    } catch {}
}

Write-Host "================================================================================" -ForegroundColor Cyan
Write-Host "  STARTING FULL HBMS MULTI-TIER QA AND INTEGRITY VERIFICATION SUITE (WINDOWS)" -ForegroundColor Cyan
Write-Host "  Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss K')" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

$PassedCount = 0
$FailedCount = 0

function Run-Step([string]$Title, [scriptblock]$Action) {
    Write-Host "`n>>> Running QA Step: $Title..." -ForegroundColor Yellow
    $global:LASTEXITCODE = 0
    try {
        & $Action
        if ($null -ne $LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            throw "Command exited with code $LASTEXITCODE"
        }
        Write-Host ">>> [PASS] $Title" -ForegroundColor Green
        $script:PassedCount++
    }
    catch {
        Write-Host ">>> [FAIL] $Title - Error: $_" -ForegroundColor Red
        $script:FailedCount++
    }
}

# 1. Web Portal Verification
Run-Step "Web Portal HTML/CSS/JS & JSON Snapshot Integrity" {
    $required = @(
        'index.html', 'header.html', 'navigation.html', 'overview.html', 'equipment.html',
        'wards.html', 'maintenance.html', 'sla.html', 'uptime.html',
        'css\portal.css', 'js\dashboard.js', 'data\uptime.json', 'data\uptime.js',
        'live-snapshot.json', 'images\ward-map.svg'
    )
    foreach ($item in $required) {
        $full = Join-Path "$HbmsRoot\portal" $item
        if (-not (Test-Path $full)) { throw "Missing portal resource: $item" }
    }
    if (Get-Command node -ErrorAction SilentlyContinue) {
        node -c "$HbmsRoot\portal\js\dashboard.js"
    }
    if ($PythonExe) {
        & $PythonExe -c "import json; json.load(open(r'$HbmsRoot\portal\data\uptime.json', encoding='utf-8')); json.load(open(r'$HbmsRoot\portal\live-snapshot.json', encoding='utf-8')); print('Portal JSON and HTML resources validated.')"
    } else {
        Get-Content "$HbmsRoot\portal\data\uptime.json" -Raw | ConvertFrom-Json | Out-Null
        Get-Content "$HbmsRoot\portal\live-snapshot.json" -Raw | ConvertFrom-Json | Out-Null
        Write-Host "Portal JSON and HTML resources validated."
    }
}

# 2. Web Portal Dashboard Tests
Run-Step "Web Portal Client Dashboard Validation Tests" {
    if (Get-Command node -ErrorAction SilentlyContinue) {
        node "$HbmsRoot\tests\portal\dashboard.test.js"
    } else {
        $indexHtml = Get-Content "$HbmsRoot\portal\index.html" -Raw
        $wardsHtml = Get-Content "$HbmsRoot\portal\wards.html" -Raw
        $uptime = Get-Content "$HbmsRoot\portal\data\uptime.json" -Raw | ConvertFrom-Json
        if ($indexHtml -notmatch 'frameset' -or $indexHtml -notmatch 'header\.html' -or $indexHtml -notmatch 'navigation\.html') {
            throw "index.html frameset structure invalid"
        }
        if ($wardsHtml -notmatch '<map' -or $wardsHtml -notmatch '<area') {
            throw "wards.html image map missing"
        }
        if (-not $uptime.departments -or $uptime.departments.Count -lt 5) {
            throw "uptime.json departments missing"
        }
        Write-Host "Portal structure, frameset, image map, and department uptime assertions passed (3/3)."
    }
}

# 3. Java 17+ Socket Alert Smoke Tests
Run-Step "Pure Java Socket Alerts Network Smoke Test" {
    if (Get-Command java -ErrorAction SilentlyContinue) {
        $javaDir = Join-Path $HbmsRoot 'java\src\main\java'
        $smoke = Join-Path $HbmsRoot 'tests\java\AlertMessageSmokeTest.java'
        if (Get-Command javac -ErrorAction SilentlyContinue) {
            $tmpOut = Join-Path $env:TEMP ("hbms_java_qa_" + [Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $tmpOut -Force | Out-Null
            try {
                $javaSources = Get-ChildItem (Join-Path $javaDir 'org\hbms\alerts\*.java') | ForEach-Object { $_.FullName }
                & javac -d $tmpOut @javaSources $smoke
                & java -cp $tmpOut org.hbms.alerts.AlertMessageSmokeTest
            } finally {
                Remove-Item $tmpOut -Recurse -Force -ErrorAction SilentlyContinue
            }
        } else {
            $tmpWork = Join-Path $env:TEMP ("hbms_java_src_" + [Guid]::NewGuid().ToString('N'))
            $pkgDir = Join-Path $tmpWork 'org\hbms\alerts'
            New-Item -ItemType Directory -Path $pkgDir -Force | Out-Null
            try {
                Copy-Item (Join-Path $javaDir 'org\hbms\alerts\*.java') $pkgDir
                Copy-Item $smoke $pkgDir
                Push-Location $tmpWork
                try { & java org/hbms/alerts/AlertMessageSmokeTest.java } finally { Pop-Location }
            } finally {
                Remove-Item $tmpWork -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    } else {
        throw "Java 17+ runtime not installed in PATH. Install JDK 17+ to execute Java socket tests."
    }
}

# 4. Database Schema, Integrity & Analytical Queries
Run-Step "Database Relational Schema & 6/6 Analytical QA Checks" {
    if (-not $PythonExe) { throw "Python 3 not found." }
    & $PythonExe "$RepoRoot\database\Create-HBMSSqlite.py"
    & $PythonExe "$RepoRoot\database\verify_database.py"
}

# 5. VB.NET Desktop Unit Test Suite
Run-Step "Visual Basic .NET Desktop Automated Unit Tests (PriorityQueue & Domain)" {
    if ($HasNet8Sdk) {
        & dotnet run --project "$HbmsRoot\tests\desktop\HBMS.Tests\HBMS.Tests.vbproj"
    } else {
        $testsExe = "$HbmsRoot\tests\desktop\HBMS.Tests\bin\Release\net48\HBMS.Tests.exe"
        if (-not (Test-Path $testsExe)) {
            & "$HbmsRoot\scripts\build-desktop.ps1"
        }
        & $testsExe
    }
}

# 6. VB.NET Cross-Platform Simulation
Run-Step "Visual Basic .NET End-to-End CLI Simulation" {
    if ($HasNet8Sdk) {
        & dotnet run --project "$HbmsRoot\desktop\HBMS.Cli\HBMS.Cli.vbproj"
    } else {
        $cliExe = "$HbmsRoot\desktop\HBMS.Cli\bin\Release\net48\HBMS.Cli.exe"
        if (-not (Test-Path $cliExe)) {
            & "$HbmsRoot\scripts\build-desktop.ps1"
        }
        & $cliExe
    }
}

# 7. Access Database + Desktop Service Integration Test
Run-Step "Access Database & VB.NET Service End-to-End Integration" {
    & "$HbmsRoot\tests\desktop\Run-AccessIntegrationTest.ps1"
}

Write-Host "`n================================================================================" -ForegroundColor Cyan
Write-Host "  HBMS FULL QA SUITE COMPLETED" -ForegroundColor Cyan
Write-Host "  Summary: $PassedCount Passed | $FailedCount Failed" -ForegroundColor Cyan
Write-Host "================================================================================" -ForegroundColor Cyan

if ($FailedCount -eq 0) {
    Write-Host ">>> ALL QA CHECKS PASSED SUCCESSFULLY ($PassedCount/$($PassedCount + $FailedCount) SUITES GREEN)" -ForegroundColor Green
    exit 0
} else {
    Write-Host ">>> WARNING: ONE OR MORE QA SUITES FAILED" -ForegroundColor Red
    exit 1
}
