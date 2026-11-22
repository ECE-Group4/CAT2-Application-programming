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
-- -----------------------------------------------------------------------------
CREATE TABLE Users (
    UserID AUTOINCREMENT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Username VARCHAR(30) NOT NULL UNIQUE,
    PasswordHash VARCHAR(128) NOT NULL,
    Role VARCHAR(30) NOT NULL,              -- 'Biomedical Engineer', 'Ward Personnel', 'Hospital Administrator'
    ContactEmail VARCHAR(100) NULL,
    ContactPhone VARCHAR(20) NULL,
    IsActive YESNO DEFAULT TRUE NOT NULL,
    CreatedAt DATETIME DEFAULT NOW() NOT NULL
);

-- -----------------------------------------------------------------------------
-- Entity: Wards
-- Description: Maintains hospital clinical locations and department metadata.
-- -----------------------------------------------------------------------------
CREATE TABLE Wards (
    WardID AUTOINCREMENT PRIMARY KEY,
    WardName VARCHAR(50) NOT NULL UNIQUE,   -- e.g. 'Intensive Care Unit (ICU)'
    DepartmentName VARCHAR(50) NOT NULL,    -- e.g. 'Critical Care', 'Surgery', 'Emergency'
    LocationDescription VARCHAR(100) NULL,  -- e.g. 'Building B, 2nd Floor'
    BedCapacity INTEGER DEFAULT 0 NOT NULL,
    IsActive YESNO DEFAULT TRUE NOT NULL
);

-- -----------------------------------------------------------------------------
-- Entity: Assets
-- Description: Master register of biomedical equipment assets in the hospital.
-- -----------------------------------------------------------------------------
CREATE TABLE Assets (
    AssetID AUTOINCREMENT PRIMARY KEY,
