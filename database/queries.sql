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
