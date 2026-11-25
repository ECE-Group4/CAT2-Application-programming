param(
  [string]$DatabasePath = "$PSScriptRoot\HBMS.accdb",
  [switch]$Force
)
$ErrorActionPreference = 'Stop'

function Test-OleDbProvider([string]$providerName) {
  try {
    $enum = [System.Data.OleDb.OleDbEnumerator]::GetRootEnumerator()
    while ($enum.Read()) {
      if ($enum.GetValue(0) -eq $providerName) { return $true }
    }
  } catch {}
  return $false
}

$hasAce = Test-OleDbProvider 'Microsoft.ACE.OLEDB.12.0'
if (-not $hasAce) {
  # If 64-bit ACE is absent, delegate to 32-bit PowerShell using Microsoft.Jet.OLEDB.4.0 (.mdb)
  if ([Environment]::Is64BitProcess) {
    $wowPs = Join-Path $env:WINDIR 'SysWOW64\WindowsPowerShell\v1.0\powershell.exe'
    if (Test-Path $wowPs) {
      $mdbTarget = [System.IO.Path]::ChangeExtension($DatabasePath, '.mdb')
      $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $MyInvocation.MyCommand.Path, '-DatabasePath', $mdbTarget)
      if ($Force) { $argList += '-Force' }
      Write-Host "[*] Microsoft.ACE.OLEDB.12.0 not registered; creating 32-bit Jet Access database (.mdb): $mdbTarget" -ForegroundColor Yellow
      & $wowPs @argList
      exit $LASTEXITCODE
    }
  }
  if (-not (Test-OleDbProvider 'Microsoft.Jet.OLEDB.4.0')) {
