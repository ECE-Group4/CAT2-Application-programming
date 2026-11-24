-- =============================================================================
-- ECE 2423: Advanced Programming - Group 4
-- Academic Year: 2026/2027 | Kirinyaga University
-- Lecturer: Dr. Stephen Kahara Wanjau, PhD
-- Case Study: County Referral Hospital Biomedical Equipment Maintenance & SLA System
-- Database: HBMS.accdb (Pre-compiled Microsoft Access Relational Queries & Views)
-- Tracking Issue: Issue #7: [TASK-2.3] MS Access SQL Queries, Data Views & Synthetic Demonstration Dataset
-- =============================================================================

-- =============================================================================
-- 1. QUERY: qry_ActiveBreakdowns
-- Description: Retrieves all active, unclosed breakdown incidents, displaying
-- remaining time before response deadline and current triage status.
-- =============================================================================
SELECT 
    B.BreakdownID,
    B.BreakdownRef,
    A.AssetCode,
    A.EquipmentName,
    A.EquipmentCategory,
    A.Criticality,
    W.WardName,
    W.DepartmentName,
    B.Severity,
    B.ReportedAt,
    B.ResponseDeadline,
    ROUND((B.ResponseDeadline - NOW()) * 24, 2) AS HoursRemainingBeforeDeadline,
    B.ResponseAt,
    B.ResponseBy,
    B.Status AS IncidentStatus,
    U.FullName AS ReportedByStaff
FROM ((BreakdownLogs AS B
INNER JOIN Assets AS A ON B.AssetID = A.AssetID)
INNER JOIN Wards AS W ON A.WardID = W.WardID)
INNER JOIN Users AS U ON B.ReportedByUserID = U.UserID
WHERE B.Status <> 'Closed'
ORDER BY B.ResponseDeadline ASC;

-- =============================================================================
-- 2. QUERY: qry_OverdueCriticalCareBreakdowns
-- Description: Core query driving the automated 4-Hour SLA Escalation Engine.
-- Identifies critical care equipment breakdowns that have exceeded the 4-hour
-- response window without recorded acknowledgment.
-- =============================================================================
SELECT 
    B.BreakdownID,
    B.BreakdownRef,
    A.AssetCode,
    A.EquipmentName,
    A.EquipmentCategory,
    W.WardName,
    V.VendorName,
    V.ContactPerson AS VendorContact,
    V.Phone AS VendorEmergencyPhone,
    B.ReportedAt,
    B.ResponseDeadline,
    NOW() AS EscalationCheckTimestamp,
    ROUND((NOW() - B.ResponseDeadline) * 24, 2) AS OverdueHours,
    B.Status AS CurrentStatus
FROM (((BreakdownLogs AS B
INNER JOIN Assets AS A ON B.AssetID = A.AssetID)
INNER JOIN Wards AS W ON A.WardID = W.WardID)
LEFT JOIN VendorSLAs AS S ON B.SLAID = S.SLAID)
LEFT JOIN Vendors AS V ON S.VendorID = V.VendorID
WHERE (B.Severity = 'Critical' OR A.Criticality = 'Critical Care')
  AND B.ResponseAt IS NULL
  AND NOW() > B.ResponseDeadline
  AND B.Status <> 'Closed'
  AND B.BreakdownID NOT IN (SELECT BreakdownID FROM EscalationLogs);

-- =============================================================================
