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
(4, 'Radiology & Imaging', 'Diagnostic Services', 'Building B, Ground Floor, Wing West', 10, TRUE),
(5, 'General Inpatient Ward', 'Internal Medicine', 'Building C, Floors 2 & 3', 60, TRUE);

-- =============================================================================
-- 2. SEED DATA: Users (Role-Based Personnel)
-- =============================================================================
INSERT INTO Users (UserID, FullName, Username, PasswordHash, Role, ContactEmail, ContactPhone, IsActive, CreatedAt) VALUES
(1, 'Eng. David Kiprono', 'dkiprono', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Biomedical Engineer', 'dkiprono@referral.health.go.ke', '+254711002233', TRUE, #2026-01-10 08:00:00#),
(2, 'Eng. Mercy Wambui', 'mwambui', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Biomedical Engineer', 'mwambui@referral.health.go.ke', '+254722114455', TRUE, #2026-01-12 08:30:00#),
(3, 'Sister Beatrice Achieng', 'bachieng', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Ward Personnel', 'bachieng@referral.health.go.ke', '+254733225566', TRUE, #2026-02-01 07:15:00#),
(4, 'Dr. Samuel K. Mutua', 'smutua', 'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f', 'Hospital Administrator', 'smutua@referral.health.go.ke', '+254700998877', TRUE, #2026-01-05 09:00:00#);

-- =============================================================================
-- 3. SEED DATA: Vendors (5 Medical Equipment Suppliers)
-- =============================================================================
INSERT INTO Vendors (VendorID, VendorName, ContactPerson, Phone, Email, PhysicalAddress, ContractRef, IsActive) VALUES
