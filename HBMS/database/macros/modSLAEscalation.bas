Attribute VB_Name = "modSLAEscalation"
Option Compare Database
Option Explicit

' =============================================================================
' ECE 2423: Advanced Programming - Group 4 (Kirinyaga University)
' County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)
' Module: modSLAEscalation (Microsoft Access VBA Automated Escalation Macros)
'
' Purpose:
'   1. AutoEscalateCriticalBreakdowns() - Scans for critical-care biomedical
'      equipment breakdowns that have exceeded the 4-hour response window
'      without a recorded response, inserts non-duplicate escalation records
'      into EscalationLogs and AuditLogs, and raises an executive alert.
'   2. CheckLowStockSpareParts()        - Flags spare parts at or below
'      their configured ReorderLevel threshold.
'   3. CalculateJobTotalCost(lngJobID)  - Returns composite repair expenditure
'      (Internal Labor + Spare Parts + External Vendor Fees) for a work order.
'
' Binding to MS Access Macros:
'   - AutoExec Macro Action: RunCode -> AutoEscalateCriticalBreakdowns()
'   - Dashboard Form Timer (TimerInterval = 60000 ms): Call AutoEscalateCriticalBreakdowns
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
    Dim dtmReportedAt As Date
    Dim dtmDeadline As Date
    Dim dblOverdueHours As Double
    Dim qdfInsEsc As DAO.QueryDef
    Dim qdfInsAudit As DAO.QueryDef

    Set db = CurrentDb
    lngEscalatedCount = 0
    strAlertSummary = ""

    ' Identify unacknowledged CRITICAL_CARE equipment breakdowns exceeding the 4-hour response window
    ' while preventing duplicate escalation entries for (BreakdownID, 'FOUR_HOUR_RESPONSE').
    strSQL = _
        "SELECT B.BreakdownID, B.BreakdownRef, A.AssetCode, A.EquipmentName, " & _
        "       W.WardName, B.ReportedAt, B.ResponseDeadline " & _
        "FROM (Breakdowns AS B " & _
        "INNER JOIN Assets AS A ON B.AssetID = A.AssetID) " & _
        "INNER JOIN Wards AS W ON A.WardID = W.WardID " & _
        "WHERE A.Criticality = 'CRITICAL_CARE' " & _
        "  AND B.ResponseAt IS NULL " & _
        "  AND B.ResponseDeadline < Now() " & _
        "  AND B.Status NOT IN ('Closed', 'Cancelled') " & _
        "  AND NOT EXISTS (" & _
        "      SELECT E.EscalationID FROM EscalationLogs AS E " & _
        "      WHERE E.BreakdownID = B.BreakdownID " & _
        "        AND E.EscalationLevel = 'FOUR_HOUR_RESPONSE'" & _
        "  ) " & _
        "ORDER BY B.ResponseDeadline ASC;"

    Set rs = db.OpenRecordset(strSQL, dbOpenSnapshot)

    Do While Not rs.EOF
        lngBreakdownID = rs!BreakdownID
        strBreakdownRef = Nz(rs!BreakdownRef, "")
        strAssetCode = Nz(rs!AssetCode, "")
        strEquipName = Nz(rs!EquipmentName, "")
        strWardName = Nz(rs!WardName, "")
        dtmReportedAt = rs!ReportedAt
        dtmDeadline = rs!ResponseDeadline
        dblOverdueHours = Round((Now() - dtmDeadline) * 24#, 2)

        ' Insert immutable 4-hour SLA breach record into EscalationLogs (parameterized)
        Set qdfInsEsc = db.CreateQueryDef("", _
            "PARAMETERS pBreakdownID Long, pEscalatedAt DateTime, pLevel Text(30), " & _
            "pReason Memo, pNotifiedTo Text(255), pStatus Text(30); " & _
            "INSERT INTO EscalationLogs (BreakdownID, EscalatedAt, EscalationLevel, Reason, NotifiedTo, NotificationStatus) " & _
            "VALUES ([pBreakdownID], [pEscalatedAt], [pLevel], [pReason], [pNotifiedTo], [pStatus]);")
        qdfInsEsc.Parameters("pBreakdownID") = lngBreakdownID
        qdfInsEsc.Parameters("pEscalatedAt") = Now()
        qdfInsEsc.Parameters("pLevel") = "FOUR_HOUR_RESPONSE"
        qdfInsEsc.Parameters("pReason") = "Critical-care 4-hour response window exceeded by " & Format(dblOverdueHours, "0.00") & " hrs without recorded response."
        qdfInsEsc.Parameters("pNotifiedTo") = "Biomedical Supervisor; Hospital Medical Superintendent"
        qdfInsEsc.Parameters("pStatus") = "DISPLAYED"
        qdfInsEsc.Execute dbFailOnError
        qdfInsEsc.Close

        ' Record corresponding audit event in AuditLogs
        Set qdfInsAudit = db.CreateQueryDef("", _
            "PARAMETERS pEntity Text(50), pEntityID Long, pAction Text(50), pDetails Memo, pOccurred DateTime; " & _
            "INSERT INTO AuditLogs (EntityName, EntityID, ActionName, Details, OccurredAt) " & _
            "VALUES ([pEntity], [pEntityID], [pAction], [pDetails], [pOccurred]);")
        qdfInsAudit.Parameters("pEntity") = "Breakdown"
        qdfInsAudit.Parameters("pEntityID") = lngBreakdownID
        qdfInsAudit.Parameters("pAction") = "AUTO_ESCALATE_4H"
        qdfInsAudit.Parameters("pDetails") = strBreakdownRef & " (" & strAssetCode & ") exceeded 4-hour critical-care SLA."
        qdfInsAudit.Parameters("pOccurred") = Now()
        qdfInsAudit.Execute dbFailOnError
        qdfInsAudit.Close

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
               "Immutable escalation records have been logged to EscalationLogs.", _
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
        "FROM SpareParts " & _
        "WHERE IsActive = True AND QuantityAvailable <= ReorderLevel " & _
        "ORDER BY PartCode ASC;", dbOpenSnapshot)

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
               lngCount & " biomedical spare part(s) are at or below reorder threshold:" & strList, _
               vbExclamation + vbOKOnly, "HBMS Inventory Monitor"
    End If

    CheckLowStockSpareParts = lngCount
    Exit Function

ErrHandler:
    If Not rs Is Nothing Then rs.Close
    CheckLowStockSpareParts = -1
End Function

Public Function CalculateJobTotalCost(ByVal lngJobID As Long) As Currency
    On Error GoTo ErrHandler

    Dim db As DAO.Database
    Dim rs As DAO.Recordset
    Dim curParts As Currency
    Dim curRecordedCosts As Currency
    Dim qdf As DAO.QueryDef

    Set db = CurrentDb

    Set qdf = db.CreateQueryDef("", _
        "PARAMETERS pJobID Long; " & _
        "SELECT Nz(Sum(Amount), 0) AS TotalRecorded FROM RepairCosts WHERE JobID = [pJobID];")
    qdf.Parameters("pJobID") = lngJobID
    Set rs = qdf.OpenRecordset(dbOpenSnapshot)
    curRecordedCosts = CCur(Nz(rs!TotalRecorded, 0))
    rs.Close
    qdf.Close

    If curRecordedCosts > 0 Then
        CalculateJobTotalCost = curRecordedCosts
    Else
        Set qdf = db.CreateQueryDef("", _
            "PARAMETERS pJobID Long; " & _
            "SELECT Nz(Sum(QuantityUsed * UnitCostAtUse), 0) AS PartsTotal FROM JobSpareParts WHERE JobID = [pJobID];")
        qdf.Parameters("pJobID") = lngJobID
        Set rs = qdf.OpenRecordset(dbOpenSnapshot)
        curParts = CCur(Nz(rs!PartsTotal, 0))
        rs.Close
        qdf.Close
        CalculateJobTotalCost = curParts
    End If

    Set db = Nothing
    Exit Function

ErrHandler:
    CalculateJobTotalCost = 0
End Function
