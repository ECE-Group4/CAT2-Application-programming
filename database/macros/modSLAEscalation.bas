Attribute VB_Name = "modSLAEscalation"
Option Compare Database
Option Explicit

' =============================================================================
' ECE 2423: Advanced Programming - Group 4 (Kirinyaga University)
' County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)
' Module: modSLAEscalation (Microsoft Access VBA Automated Escalation Macros)
'
' Compatible with the 11-table analytical schema in database/schema.sql
' (BreakdownLogs, Assets, Wards, SpareParts, JobSpareParts, RepairCosts, EscalationLogs).
' =============================================================================

Public Function AutoEscalateCriticalBreakdowns() As Long
    On Error GoTo ErrHandler

    Dim db As DAO.Database
    Dim rs As DAO.Recordset
    Dim strSQL As String
    Dim lngEscalatedCount As Long
    Dim strAlertSummary As String
    Dim lngBreakdownID As Long
    Dim strBreakdownRef As String
    Dim strAssetCode As String
    Dim strEquipName As String
    Dim strWardName As String
    Dim dtmDeadline As Date
    Dim dblOverdueHours As Double
    Dim qdfInsEsc As DAO.QueryDef
    Dim qdfUpdBrk As DAO.QueryDef

    Set db = CurrentDb
    lngEscalatedCount = 0
    strAlertSummary = ""

    ' Identify unacknowledged Critical Care breakdowns exceeding the 4-hour response window
    strSQL = _
        "SELECT B.BreakdownID, B.BreakdownRef, A.AssetCode, A.EquipmentName, " & _
        "       W.WardName, B.ReportedAt, B.ResponseDeadline " & _
        "FROM (BreakdownLogs AS B " & _
        "INNER JOIN Assets AS A ON B.AssetID = A.AssetID) " & _
        "INNER JOIN Wards AS W ON A.WardID = W.WardID " & _
        "WHERE (B.Severity = 'Critical' OR A.Criticality = 'Critical Care') " & _
        "  AND B.ResponseAt IS NULL " & _
        "  AND Now() > B.ResponseDeadline " & _
        "  AND B.Status <> 'Closed' " & _
        "  AND NOT EXISTS (" & _
        "      SELECT E.EscalationID FROM EscalationLogs AS E " & _
        "      WHERE E.BreakdownID = B.BreakdownID" & _
        "  ) " & _
        "ORDER BY B.ResponseDeadline ASC;"

    Set rs = db.OpenRecordset(strSQL, dbOpenSnapshot)

    Do While Not rs.EOF
        lngBreakdownID = rs!BreakdownID
        strBreakdownRef = Nz(rs!BreakdownRef, "")
        strAssetCode = Nz(rs!AssetCode, "")
        strEquipName = Nz(rs!EquipmentName, "")
        strWardName = Nz(rs!WardName, "")
        dtmDeadline = rs!ResponseDeadline
        dblOverdueHours = Round((Now() - dtmDeadline) * 24#, 2)

        ' 1. Insert immutable SLA breach audit record into EscalationLogs
        Set qdfInsEsc = db.CreateQueryDef("", _
            "PARAMETERS pBreakdownID Long, pEscalatedAt DateTime, pLevel Text(30), " & _
            "pReason Text(150), pNotifiedTo Text(100), pStatus Text(20); " & _
            "INSERT INTO EscalationLogs (BreakdownID, EscalatedAt, EscalationLevel, Reason, NotifiedTo, NotificationStatus) " & _
            "VALUES ([pBreakdownID], [pEscalatedAt], [pLevel], [pReason], [pNotifiedTo], [pStatus]);")
        qdfInsEsc.Parameters("pBreakdownID") = lngBreakdownID
        qdfInsEsc.Parameters("pEscalatedAt") = Now()
        qdfInsEsc.Parameters("pLevel") = "Level-1 Executive Alert"
        qdfInsEsc.Parameters("pReason") = "4-Hour Critical Response Window Exceeded by " & Format(dblOverdueHours, "0.0") & " hrs"
        qdfInsEsc.Parameters("pNotifiedTo") = "Biomedical Director, Hospital Medical Superintendent"
        qdfInsEsc.Parameters("pStatus") = "DISPATCHED"
        qdfInsEsc.Execute dbFailOnError
        qdfInsEsc.Close

        ' 2. Update BreakdownLogs status to ESCALATED
        Set qdfUpdBrk = db.CreateQueryDef("", _
            "PARAMETERS pBreakdownID Long; " & _
            "UPDATE BreakdownLogs SET Status = 'ESCALATED' WHERE BreakdownID = [pBreakdownID];")
        qdfUpdBrk.Parameters("pBreakdownID") = lngBreakdownID
        qdfUpdBrk.Execute dbFailOnError
        qdfUpdBrk.Close

        lngEscalatedCount = lngEscalatedCount + 1
        strAlertSummary = strAlertSummary & vbCrLf & _
            " - " & strBreakdownRef & " | " & strAssetCode & " (" & strEquipName & ", " & strWardName & ") " & _
            "[Overdue by " & Format(dblOverdueHours, "0.0") & " hrs]"

        rs.MoveNext
    Loop

    rs.Close
    Set rs = Nothing
    Set db = Nothing

    If lngEscalatedCount > 0 Then
        MsgBox "CRITICAL CARE 4-HOUR SLA ESCALATION ALERT" & vbCrLf & vbCrLf & _
               lngEscalatedCount & " critical-care equipment breakdown(s) exceeded the 4-hour response window:" & _
               strAlertSummary & vbCrLf & vbCrLf & _
               "Status updated to ESCALATED and logged in EscalationLogs.", _
               vbCritical + vbOKOnly, "HBMS Automated SLA Escalation"
    End If

    AutoEscalateCriticalBreakdowns = lngEscalatedCount
    Exit Function

ErrHandler:
    If Not rs Is Nothing Then rs.Close
    MsgBox "HBMS Escalation Macro Error (" & Err.Number & "): " & Err.Description, _
           vbExclamation + vbOKOnly, "HBMS SLA Escalation"
    AutoEscalateCriticalBreakdowns = -1
End Function

Public Function CheckLowStockSpareParts() As Long
    On Error GoTo ErrHandler

    Dim db As DAO.Database
    Dim rs As DAO.Recordset
    Dim lngCount As Long
    Dim strList As String

    Set db = CurrentDb
    Set rs = db.OpenRecordset( _
        "SELECT PartCode, PartName, QuantityAvailable, ReorderLevel " & _
        "FROM SpareParts WHERE QuantityAvailable <= ReorderLevel ORDER BY PartCode ASC;", dbOpenSnapshot)

    lngCount = 0
    strList = ""
    Do While Not rs.EOF
        lngCount = lngCount + 1
        strList = strList & vbCrLf & _
            " - " & rs!PartCode & ": " & rs!PartName & _
            " (Available: " & rs!QuantityAvailable & ", Reorder Level: " & rs!ReorderLevel & ")"
        rs.MoveNext
    Loop

    rs.Close
    Set rs = Nothing
    Set db = Nothing

    If lngCount > 0 Then
        MsgBox "SPARE PARTS REORDER ALERT" & vbCrLf & vbCrLf & _
               lngCount & " spare part(s) at or below reorder level:" & strList, _
               vbExclamation + vbOKOnly, "HBMS Inventory Monitor"
    End If

    CheckLowStockSpareParts = lngCount
    Exit Function

ErrHandler:
    If Not rs Is Nothing Then rs.Close
    CheckLowStockSpareParts = -1
End Function
