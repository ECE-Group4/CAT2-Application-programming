@echo off
setlocal
title HBMS - Simulate Ward Terminal Alert

echo ================================================================================
echo   HBMS - SIMULATE WARD NETWORK ALERT
echo ================================================================================
echo.

cd /d "%~dp0"

echo Generating urgent clinical alert for ICU Ventilator (ASSET-VENT-001)...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$tcpOk = $false;" ^
  "try { $tc = New-Object System.Net.Sockets.TcpClient; $iar = $tc.BeginConnect('127.0.0.1', 5055, $null, $null); if ($iar.AsyncWaitHandle.WaitOne(500, $false) -and $tc.Connected) { $tcpOk = $true }; $tc.Close() } catch {};" ^
  "$javaCmd = Get-Command java -ErrorAction SilentlyContinue;" ^
  "if ($tcpOk -and $javaCmd) {" ^
  "  Write-Host '[*] Java TCP Server detected on port 5055. Sending alert via TCP socket...' -ForegroundColor Cyan;" ^
  "  Push-Location (Join-Path '%~dp0' 'HBMS\java\src\main\java');" ^
  "  & java org/hbms/alerts/AlertApplication.java --send --host 127.0.0.1 --port 5055 --asset ASSET-VENT-001 --ward ICU --severity CRITICAL --description 'Ventilator high airway pressure and oxygen blender failure';" ^
  "  Pop-Location;" ^
  "} else {" ^
  "  $inbox = Join-Path '%~dp0' 'HBMS\integration\inbox\alerts.jsonl';" ^
  "  $dir = Split-Path $inbox;" ^
  "  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null };" ^
  "  $guid = [System.Guid]::NewGuid().ToString();" ^
  "  $now = [DateTime]::UtcNow.ToString('o');" ^
  "  $msg = @{ messageId = $guid; assetCode = 'ASSET-VENT-001'; ward = 'ICU'; severity = 'CRITICAL'; reportedAt = $now; description = 'Ventilator high airway pressure and oxygen blender failure' };" ^
  "  $json = $msg | ConvertTo-Json -Compress;" ^
  "  [System.IO.File]::AppendAllLines($inbox, @($json));" ^
  "  Write-Host '[OK] Ward alert appended to durable inbox: ' $guid -ForegroundColor Green;" ^
  "}"

echo.
echo ================================================================================
echo   Next Step in Desktop Application:
echo   1. In the HBMS Desktop Operations Console, click 'Import ward alerts'.
echo   2. Watch the alert automatically convert into a Critical Care breakdown!
echo ================================================================================
echo.
pause
