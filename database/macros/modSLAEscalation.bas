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
