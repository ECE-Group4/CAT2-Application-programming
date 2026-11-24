-- =============================================================================
-- ECE 2423: Advanced Programming - Group 4
-- Academic Year: 2026/2027 | Kirinyaga University
-- Lecturer: Dr. Stephen Kahara Wanjau, PhD
-- Case Study: County Referral Hospital Biomedical Equipment Maintenance & SLA System
-- Database: HBMS.accdb (Synthetic Demonstration Dataset)
-- Tracking Issue: Issue #7: [TASK-2.3] MS Access SQL Queries, Data Views & Synthetic Demonstration Dataset
-- =============================================================================

-- =============================================================================
-- 1. SEED DATA: Wards (5 Clinical Departments)
-- =============================================================================
INSERT INTO Wards (WardID, WardName, DepartmentName, LocationDescription, BedCapacity, IsActive) VALUES
(1, 'Intensive Care Unit (ICU)', 'Critical Care', 'Building A, 2nd Floor, Wing North', 15, TRUE),
(2, 'Operating Theatre (OT)', 'Surgical Services', 'Building A, 1st Floor, Suite 3', 8, TRUE),
(3, 'Emergency Department (ED)', 'Emergency Care', 'Ground Floor, Main Entrance East', 25, TRUE),
