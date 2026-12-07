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
    Sub Main(args As String())
        Dim srcDb = args(0)
        Dim tmpDb = Path.Combine(Path.GetTempPath(), "hbms_verify_" & Guid.NewGuid().ToString("N") & ".mdb")
        Dim tmpInbox = Path.Combine(Path.GetTempPath(), "hbms_inbox_" & Guid.NewGuid().ToString("N") & ".jsonl")
        File.Copy(srcDb, tmpDb, True)
        Try
            Db.Initialize(tmpDb)
            Dim user = HbmsService.Authenticate("admin", "ChangeMe123!")
            If user Is Nothing Then Throw New Exception("Admin auth failed")
            If HbmsService.Authenticate("admin", "WrongPass!") IsNot Nothing Then Throw New Exception("Invalid password accepted")
            Dim assets = HbmsService.GetAssets()
            If assets.Rows.Count < 20 Then Throw New Exception("Expected at least 20 assets, got " & assets.Rows.Count)
            Dim esc = HbmsService.RunEscalations()
            If esc < 1 Then Throw New Exception("Expected at least 1 overdue critical-care escalation")
            If HbmsService.RunEscalations() <> 0 Then Throw New Exception("Duplicate escalation created")
            Dim queue = HbmsService.GetBreakdowns(True)
