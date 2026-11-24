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
(1, 'Draeger Medical East Africa Ltd', 'Alex Kamau', '+254720100100', 'service.ke@draeger.com', 'Mombasa Road, Apex Business Park, Nairobi', 'KNY-MED-2025-01', TRUE),
(2, 'Mindray Healthcare Kenya', 'Grace Njoroge', '+254721200200', 'service@mindray.co.ke', 'Westlands Commercial Center, Nairobi', 'KNY-MED-2025-04', TRUE),
(3, 'Philips Medical Systems Kenya', 'Dennis Omondi', '+254722300300', 'dispatch@philips.co.ke', 'Upper Hill, Landmark Plaza, Nairobi', 'KNY-MED-2025-07', TRUE),
(4, 'B. Braun Medical East Africa', 'Fatuma Hassan', '+254723400400', 'support@bbraun.co.ke', 'Industrial Area, Commercial Street, Nairobi', 'KNY-MED-2025-09', TRUE),
(5, 'GE Healthcare Africa', 'Brian Rotich', '+254724500500', 'emea.service@ge.com', 'Gigiri, Courtyard Block B, Nairobi', 'KNY-MED-2025-11', TRUE);

-- =============================================================================
-- 4. SEED DATA: VendorSLAs (Contractual Service Level Agreements)
-- =============================================================================
INSERT INTO VendorSLAs (SLAID, VendorID, SLAName, EquipmentCategory, ResponseHours, ResolutionHours, SLABreachPenaltyRate, EffectiveFrom, EffectiveTo, IsActive) VALUES
(1, 1, 'Critical Care Ventilator 4-Hour Response SLA', 'Ventilators', 4.0, 24.0, 0.05, #2026-01-01 00:00:00#, #2027-12-31 23:59:59#, TRUE),
(2, 2, 'ICU & Emergency Patient Monitor 4-Hour SLA', 'Patient Monitors', 4.0, 18.0, 0.05, #2026-01-01 00:00:00#, #2027-12-31 23:59:59#, TRUE),
(3, 3, 'Cardiac Monitor & Diagnostic 8-Hour SLA', 'Patient Monitors', 8.0, 36.0, 0.00, #2026-01-01 00:00:00#, #2027-12-31 23:59:59#, TRUE),
(4, 4, 'Infusion Pump Standard 12-Hour SLA', 'Infusion Pumps', 12.0, 48.0, 0.00, #2026-01-01 00:00:00#, #2027-12-31 23:59:59#, TRUE),
(5, 5, 'Radiology & X-Ray Specialized 6-Hour SLA', 'X-Ray Units', 6.0, 30.0, 0.08, #2026-01-01 00:00:00#, #2027-12-31 23:59:59#, TRUE);

