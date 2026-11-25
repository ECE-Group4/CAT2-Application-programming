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
