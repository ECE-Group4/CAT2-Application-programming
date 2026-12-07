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
  Write-Host '[*] .NET 8 SDK detected; building all VB.NET projects with dotnet...' -ForegroundColor Cyan
  & dotnet restore (Join-Path $DesktopDir 'HBMS.Desktop.vbproj')
  & dotnet build (Join-Path $DesktopDir 'HBMS.Desktop.vbproj') -c Release
  & dotnet build (Join-Path $CliDir 'HBMS.Cli.vbproj') -c Release
  & dotnet build (Join-Path $TestsDir 'HBMS.Tests.vbproj') -c Release
  exit 0
}

$vbc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\vbc.exe'
if (-not (Test-Path $vbc)) {
  throw 'Neither .NET 8 SDK nor .NET Framework 4.x vbc.exe compiler was found.'
}

Write-Host '[*] Building VB.NET Desktop, CLI, and Test binaries via .NET Framework 4.8 (x86)...' -ForegroundColor Cyan

# 1. Build HBMS.Desktop.exe (WinForms, x86 for Access Jet/ACE OLEDB compatibility)
$desktopOutDir = Join-Path $DesktopDir 'bin\Release\net48-windows'
New-Item -ItemType Directory -Path $desktopOutDir -Force | Out-Null
$desktopOut = Join-Path $desktopOutDir 'HBMS.Desktop.exe'
$desktopSources = @(
  (Join-Path $DesktopDir 'Program.vb'),
  (Join-Path $DesktopDir 'Data\Db.vb'),
  (Join-Path $DesktopDir 'Domain\Models.vb'),
  (Join-Path $DesktopDir 'Services\PasswordHasher.vb'),
  (Join-Path $DesktopDir 'Services\PriorityQueueService.vb'),
  (Join-Path $DesktopDir 'Services\HbmsService.vb'),
  (Join-Path $DesktopDir 'Services\AlertInboxImporter.vb'),
  (Join-Path $DesktopDir 'Forms\ConfirmDialog.vb'),
  (Join-Path $DesktopDir 'Forms\LoginForm.vb'),
  (Join-Path $DesktopDir 'Forms\BreakdownForm.vb'),
