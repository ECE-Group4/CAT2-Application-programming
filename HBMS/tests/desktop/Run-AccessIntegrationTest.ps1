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
            If queue.Rows.Count < 3 Then Throw New Exception("Expected at least 3 open breakdowns")
            Dim uid = CInt(user("UserID"))
            Dim ref = HbmsService.CreateBreakdown(1, uid, "CRITICAL", "Automated integration breakdown")
            Dim bRow = Db.Query("SELECT BreakdownID FROM Breakdowns WHERE BreakdownRef=?", Db.P("r", ref))
            Dim bid = CInt(bRow.Rows(0)("BreakdownID"))
            HbmsService.RecordResponse(bid, uid)
            HbmsService.AssignEngineer(bid, uid)
            Dim jobs = HbmsService.GetMaintenanceJobs()
            Dim latestJobId = CInt(jobs.Rows(0)("JobID"))
            HbmsService.AddPartUsage(latestJobId, 1, 2)
            HbmsService.AddRepairCost(latestJobId, "Internal Labor", "Integration calibration", 3000D, uid)
            HbmsService.AdvanceMaintenance(bid, "InProgress", "Inspecting unit", uid)
            HbmsService.AdvanceMaintenance(bid, "Repaired", "Replaced seal", uid)
            HbmsService.AdvanceMaintenance(bid, "Verified", "Passed safety check", uid)
            HbmsService.AdvanceMaintenance(bid, "Closed", "Closed after verification", uid)
            Dim msgId = Guid.NewGuid().ToString()
            File.WriteAllText(tmpInbox, "{""messageId"":""" & msgId & """,""assetCode"":""ASSET-VENT-001"",""ward"":""ICU"",""severity"":""CRITICAL"",""reportedAt"":""2026-12-11T16:00:00+03:00"",""description"":""TCP ward test alert""}" & Environment.NewLine)
            If AlertInboxImporter.ImportPending(tmpInbox, uid) <> 1 Then Throw New Exception("Expected 1 imported alert")
            If AlertInboxImporter.ImportPending(tmpInbox, uid) <> 0 Then Throw New Exception("Expected duplicate alert skipped")
            Console.WriteLine("Access DB + HBMS Service end-to-end integration checks passed (Auth, Escalation, PriorityQueue, Parts, Cost, Lifecycle, AlertImport).")
        Finally
            If File.Exists(tmpDb) Then File.Delete(tmpDb)
            If File.Exists(tmpInbox) Then File.Delete(tmpInbox)
        End Try
    End Sub
End Module
"@

$vbPath = Join-Path $env:TEMP ("hbms_int_" + [Guid]::NewGuid().ToString('N') + ".vb")
$exePath = Join-Path $env:TEMP ("hbms_int_" + [Guid]::NewGuid().ToString('N') + ".exe")
Set-Content -Path $vbPath -Value $src -Encoding UTF8
try {
  $vbc = Join-Path $env:WINDIR 'Microsoft.NET\Framework\v4.0.30319\vbc.exe'
  & $vbc /nologo /target:exe /platform:x86 /optionstrict+ /optionexplicit+ /optioninfer+ /define:NETFRAMEWORK=True /out:$exePath `
    /r:System.dll,System.Core.dll,System.Data.dll,System.Web.Extensions.dll `
    (Join-Path $DesktopDir 'Data\Db.vb') `
    (Join-Path $DesktopDir 'Domain\Models.vb') `
    (Join-Path $DesktopDir 'Services\PasswordHasher.vb') `
    (Join-Path $DesktopDir 'Services\PriorityQueueService.vb') `
    (Join-Path $DesktopDir 'Services\HbmsService.vb') `
    (Join-Path $DesktopDir 'Services\AlertInboxImporter.vb') `
    $vbPath
  if ($LASTEXITCODE -ne 0) { throw "Failed compiling integration test" }
  & $exePath $SrcDb
  if ($LASTEXITCODE -ne 0) { throw "Access integration test failed" }
} finally {
  Remove-Item $vbPath, $exePath -Force -ErrorAction SilentlyContinue
}
