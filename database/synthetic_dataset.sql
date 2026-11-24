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

-- =============================================================================
-- 5. SEED DATA: Assets (20 Assets across 4 Required Categories)
-- Categories: Ventilators (5), Patient Monitors (5), Infusion Pumps (5), X-Ray Units (5)
-- =============================================================================
INSERT INTO Assets (AssetID, AssetCode, EquipmentName, EquipmentCategory, Manufacturer, Model, SerialNumber, WardID, Criticality, AssetStatus, DateCommissioned, PurchaseCost, WarrantyExpiry) VALUES
-- Ventilators (5 units)
(1, 'EQ-VENT-001', 'Intensive Care Mechanical Ventilator', 'Ventilators', 'Hamilton Medical', 'Hamilton-C6', 'SN-HAM-9011', 1, 'Critical Care', 'Operational', #2025-03-15#, 3200000.00, #2027-03-15#),
(2, 'EQ-VENT-002', 'High-Frequency Neonatal Ventilator', 'Ventilators', 'Draeger Medical', 'Evita V800', 'SN-DRA-4421', 1, 'Critical Care', 'Operational', #2025-04-10#, 3500000.00, #2027-04-10#),
(3, 'EQ-VENT-003', 'Emergency Transport Ventilator', 'Ventilators', 'Hamilton Medical', 'Hamilton-T1', 'SN-HAM-1088', 3, 'Critical Care', 'Operational', #2025-06-20#, 1800000.00, #2027-06-20#),
(4, 'EQ-VENT-004', 'Surgical Anaesthesia Ventilator Unit', 'Ventilators', 'Draeger Medical', 'Perseus A500', 'SN-DRA-7732', 2, 'Critical Care', 'Under Maintenance', #2025-01-18#, 4100000.00, #2027-01-18#),
(5, 'EQ-VENT-005', 'ICU Non-Invasive BiPAP Ventilator', 'Ventilators', 'Philips Healthcare', 'V60 Plus', 'SN-PHI-5519', 1, 'Critical Care', 'Operational', #2025-08-05#, 1600000.00, #2027-08-05#),

-- Patient Monitors (5 units)
(6, 'EQ-MON-001', 'Multi-Parameter ICU Patient Monitor', 'Patient Monitors', 'Mindray', 'ePM 12M', 'SN-MIN-3301', 1, 'Critical Care', 'Operational', #2025-02-14#, 650000.00, #2027-02-14#),
(7, 'EQ-MON-002', 'Anaesthesia Vital Signs Monitor', 'Patient Monitors', 'Philips Healthcare', 'IntelliVue MX40', 'SN-PHI-8820', 2, 'Critical Care', 'Operational', #2025-02-20#, 850000.00, #2027-02-20#),
(8, 'EQ-MON-003', 'Emergency Trauma Bedside Monitor', 'Patient Monitors', 'Mindray', 'BeneVision N15', 'SN-MIN-4411', 3, 'Critical Care', 'Under Maintenance', #2025-05-12#, 720000.00, #2027-05-12#),
(9, 'EQ-MON-004', 'Continuous Cardiac Telemetry Monitor', 'Patient Monitors', 'Philips Healthcare', 'IntelliVue MP50', 'SN-PHI-9014', 1, 'Critical Care', 'Operational', #2025-07-22#, 920000.00, #2027-07-22#),
(10, 'EQ-MON-005', 'General Ward Bedside Vitals Monitor', 'Patient Monitors', 'Mindray', 'VS-900', 'SN-MIN-1123', 5, 'General Care', 'Operational', #2025-09-01#, 380000.00, #2027-09-01#),
