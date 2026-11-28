Imports System
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OleDb
Imports System.IO
Imports System.Linq
Imports System.Text
#If NETFRAMEWORK Then
Imports System.Web.Script.Serialization
#End If
Imports HBMS.Desktop.Database
Imports HBMS.Desktop.Domain

Namespace HBMS.Desktop.Services
    Public NotInheritable Class HbmsService
        Private Sub New()
        End Sub
        Public Shared Function Authenticate(username As String, password As String) As DataRow
            Dim t = Db.Query("SELECT TOP 1 UserID,FullName,Username,PasswordHash,RoleName FROM Users WHERE Username=? AND IsActive=True", Db.P("u", username))
            If t.Rows.Count = 0 Then Return Nothing
            Dim r = t.Rows(0)
            If PasswordHasher.Verify(password, CStr(r("PasswordHash"))) Then Return r
            Return Nothing
        End Function

        Private Shared Function ParseSeverity(raw As String) As Severity
            Select Case If(raw, "").Trim().ToUpperInvariant()
                Case "CRITICAL" : Return Severity.Critical
                Case "HIGH" : Return Severity.High
                Case "MEDIUM" : Return Severity.Medium
                Case Else : Return Severity.Low
            End Select
        End Function

        Public Shared Function GetBreakdowns(Optional openOnly As Boolean = True) As DataTable
            Dim sql = "SELECT B.BreakdownID,B.BreakdownRef,A.AssetCode,A.EquipmentName,W.WardName,B.Severity,B.ReportedAt,B.ResponseDeadline,B.Status FROM (Breakdowns AS B INNER JOIN Assets AS A ON B.AssetID=A.AssetID) INNER JOIN Wards AS W ON A.WardID=W.WardID"
            If openOnly Then sql &= " WHERE B.Status NOT IN ('Closed','Cancelled')"
            sql &= " ORDER BY B.ReportedAt ASC"
            Dim rawTable = Db.Query(sql)
            ' Rank active breakdowns through the in-memory PriorityQueueService binary max-heap
            Dim pq As New PriorityQueueService()
            Dim rowMap As New Dictionary(Of Integer, DataRow)()
            For Each r As DataRow In rawTable.Rows
                Dim id = CInt(r("BreakdownID"))
                rowMap(id) = r
                pq.Enqueue(New BreakdownItem With {
                    .BreakdownID = id,
                    .BreakdownRef = CStr(r("BreakdownRef")),
                    .AssetCode = CStr(r("AssetCode")),
                    .EquipmentName = CStr(r("EquipmentName")),
                    .WardName = CStr(r("WardName")),
                    .Severity = ParseSeverity(CStr(r("Severity"))),
                    .ReportedAt = CDate(r("ReportedAt")),
                    .ResponseDeadline = CDate(r("ResponseDeadline")),
                    .Status = CStr(r("Status"))
                })
            Next
            Dim ordered = rawTable.Clone()
            ordered.Columns.Add("PriorityRank", GetType(Integer))
            Dim rank = 1
            For Each item In pq.Snapshot()
                Dim dest = ordered.NewRow()
                Dim src = rowMap(item.BreakdownID)
                For Each col As DataColumn In rawTable.Columns
                    dest(col.ColumnName) = src(col.ColumnName)
                Next
                dest("PriorityRank") = rank
                ordered.Rows.Add(dest)
                rank += 1
            Next
            Return ordered
        End Function

        Public Shared Function GetAssets() As DataTable
            Return Db.Query("SELECT A.AssetID,A.AssetCode,A.EquipmentName,A.EquipmentCategory,W.WardName,A.Criticality,A.AssetStatus FROM Assets AS A INNER JOIN Wards AS W ON A.WardID=W.WardID ORDER BY A.AssetCode")
        End Function
        Public Shared Function GetParts() As DataTable
            Return Db.Query("SELECT PartID,PartCode,PartName,QuantityAvailable,ReorderLevel,UnitCost FROM SpareParts WHERE IsActive=True ORDER BY PartName")
        End Function
        Public Shared Function GetWards() As DataTable
            Return Db.Query("SELECT WardID,WardCode,WardName,DepartmentName,LocationDescription FROM Wards WHERE IsActive=True ORDER BY WardName")
        End Function
        Public Shared Function GetVendors() As DataTable
            Return Db.Query("SELECT VendorID,VendorCode,VendorName,ContactPerson,Phone,Email FROM Vendors WHERE IsActive=True ORDER BY VendorName")
        End Function
        Public Shared Function GetVendorSlas() As DataTable
            Return Db.Query("SELECT S.SLAID,V.VendorName,S.SLAName,S.ResponseHours,S.ResolutionHours,S.EffectiveFrom FROM VendorSLAs AS S INNER JOIN Vendors AS V ON S.VendorID=V.VendorID WHERE S.IsActive=True ORDER BY S.SLAID")
        End Function
        Public Shared Function GetMaintenanceJobs() As DataTable
            Return Db.Query("SELECT J.JobID, B.BreakdownRef & ' | ' & A.AssetCode & ' (' & J.JobStatus & ')' AS JobLabel, J.JobStatus FROM (MaintenanceJobs AS J INNER JOIN Breakdowns AS B ON J.BreakdownID=B.BreakdownID) INNER JOIN Assets AS A ON B.AssetID=A.AssetID ORDER BY J.JobID DESC")
        End Function
        Public Shared Function GetRepairCostsSummary() As DataTable
            Return Db.Query("SELECT C.CostID, B.BreakdownRef, C.CostType, C.Description, C.Amount, C.RecordedAt FROM (RepairCosts AS C INNER JOIN MaintenanceJobs AS J ON C.JobID=J.JobID) INNER JOIN Breakdowns AS B ON J.BreakdownID=B.BreakdownID ORDER BY C.CostID DESC")
        End Function
        Public Shared Function GetEscalationLogs() As DataTable
            Return Db.Query("SELECT E.EscalationID, B.BreakdownRef, A.AssetCode, A.EquipmentName, E.EscalationLevel, E.EscalatedAt, E.NotifiedTo, E.NotificationStatus, E.Reason FROM (EscalationLogs AS E INNER JOIN Breakdowns AS B ON E.BreakdownID=B.BreakdownID) INNER JOIN Assets AS A ON B.AssetID=A.AssetID ORDER BY E.EscalationID DESC")

    End Class
End Namespace
