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
