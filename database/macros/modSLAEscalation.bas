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
