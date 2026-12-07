$ErrorActionPreference = 'Stop'
$HbmsRoot = Split-Path -Parent $PSScriptRoot
$DesktopDir = Join-Path $HbmsRoot 'desktop\HBMS.Desktop'
$CliDir = Join-Path $HbmsRoot 'desktop\HBMS.Cli'
$TestsDir = Join-Path $HbmsRoot 'tests\desktop\HBMS.Tests'

$hasNet8Sdk = $false
if (Get-Command dotnet -ErrorAction SilentlyContinue) {
  try {
    $sdks = & dotnet --list-sdks 2>$null
    if ($sdks -match '^8\.') { $hasNet8Sdk = $true }
  } catch {}
}

if ($hasNet8Sdk) {
