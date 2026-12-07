$ErrorActionPreference = 'Stop'
$HbmsRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$DesktopDir = Join-Path $HbmsRoot 'desktop\HBMS.Desktop'
$SrcDb = Join-Path $HbmsRoot 'database\HBMS.mdb'
if (-not (Test-Path $SrcDb)) {
  & (Join-Path $HbmsRoot 'database\Create-HBMSDatabase.ps1')
}

$src = @"
Imports System
Imports System.Data
Imports System.IO
Imports HBMS.Desktop.Database
Imports HBMS.Desktop.Services

Module IntegrationVerify
