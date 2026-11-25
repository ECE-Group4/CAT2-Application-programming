-- =============================================================================
-- HBMS Microsoft Access SQL Schema (Run by Create-HBMSDatabase.ps1 via ACE/Jet)
-- County Referral Hospital Biomedical Equipment Maintenance & SLA System
-- =============================================================================

CREATE TABLE Wards (
    WardID AUTOINCREMENT CONSTRAINT PK_Wards PRIMARY KEY,
    WardCode TEXT(20) NOT NULL,
    WardName TEXT(100) NOT NULL,
    DepartmentName TEXT(100) NOT NULL,
    LocationDescription TEXT(255),
    IsActive YESNO
);
CREATE UNIQUE INDEX UX_Wards_WardCode ON Wards (WardCode);

CREATE TABLE Users (
