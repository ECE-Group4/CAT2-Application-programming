-- =============================================================================
-- ECE 2423: Advanced Programming - Group 4
-- Academic Year: 2026/2027 | Kirinyaga University
-- Lecturer: Dr. Stephen Kahara Wanjau, PhD
-- Case Study: County Referral Hospital Biomedical Equipment Maintenance & SLA System
-- Database: HBMS.accdb (Microsoft Access / ANSI SQL Relational Schema)
-- Tracking Issue: Issue #5: [TASK-2.1] Microsoft Access Database Schema & Data Dictionary Design
-- =============================================================================

-- =============================================================================
-- 1. DROP EXISTING TABLES (In reverse dependency order)
-- =============================================================================
DROP TABLE IF EXISTS EscalationLogs;
DROP TABLE IF EXISTS RepairCosts;
DROP TABLE IF EXISTS JobSpareParts;
DROP TABLE IF EXISTS SpareParts;
DROP TABLE IF EXISTS MaintenanceJobs;
DROP TABLE IF EXISTS BreakdownLogs;
DROP TABLE IF EXISTS VendorSLAs;
DROP TABLE IF EXISTS Vendors;
DROP TABLE IF EXISTS Assets;
DROP TABLE IF EXISTS Wards;
DROP TABLE IF EXISTS Users;

-- =============================================================================
-- 2. CREATE ENTITY TABLES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Entity: Users
-- Description: Stores user accounts, role-based access credentials and profiles.
