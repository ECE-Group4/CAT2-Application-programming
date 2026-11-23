# Microsoft Access Data Dictionary Specification
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Database File:** `HBMS.accdb` (Microsoft Access 2016–365 Relational Format)  
**Document Version:** 1.0  
**Tracking Issue:** [Issue #5: [TASK-2.1] Microsoft Access Database Schema & Data Dictionary Design](https://github.com/ECE-Group4/CAT2-/issues/5)

---

## 1. Overview & Data Architecture

The **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)** relational database comprises **11 normalized entities** designed to track biomedical assets, ward locations, equipment breakdown incidents, vendor contracts, work orders, spare parts stock, repair expenditures, and automated SLA escalation audits.

This data dictionary provides a complete technical reference detailing:
- Table names and primary keys.
- Attributes, data types (Microsoft Access and ANSI SQL equivalents), field sizes, nullability, default values, and relational constraints.
- Clinical and operational business rules enforced at the database level.

---

## 2. Table Data Dictionaries

### 2.1 Table: `Users`
*Stores user accounts, authentication credentials, and role-based permissions across hospital personnel.*

| Column Name | MS Access Data Type | ANSI SQL Type | Size | Nullable | Key / Constraint | Default Value | Description / Business Meaning |
|---|---|---|---|---|---|---|---|
| `UserID` | AutoNumber | INTEGER | 4 | No | **PK** | Identity | System-generated unique identifier for user account. |
| `FullName` | Short Text | VARCHAR(100) | 100 | No | None | None | Legal employee full name. |
| `Username` | Short Text | VARCHAR(30) | 30 | No | **UK** | None | Unique login handle. |
| `PasswordHash` | Short Text | VARCHAR(128) | 128 | No | None | None | Cryptographic password hash (e.g. SHA-256). |
| `Role` | Short Text | VARCHAR(30) | 30 | No | Check Constraint | None | RBAC role: `Biomedical Engineer`, `Ward Personnel`, `Hospital Administrator`. |
| `ContactEmail` | Short Text | VARCHAR(100) | 100 | Yes | None | None | Work email for alerts and dispatch notifications. |
| `ContactPhone` | Short Text | VARCHAR(20) | 20 | Yes | None | None | Mobile phone number for SMS emergency notifications. |
| `IsActive` | Yes/No | BOOLEAN | 1 | No | None | `True` | Account active flag; deactivation preserves historical audit trails. |
| `CreatedAt` | Date/Time | DATETIME | 8 | No | None | `Now()` | Account provisioning timestamp. |

---

### 2.2 Table: `Wards`
*Maintains clinical hospital locations, departments, and capacity.*

| Column Name | MS Access Data Type | ANSI SQL Type | Size | Nullable | Key / Constraint | Default Value | Description / Business Meaning |
|---|---|---|---|---|---|---|---|
| `WardID` | AutoNumber | INTEGER | 4 | No | **PK** | Identity | System-generated unique identifier for ward/department. |
| `WardName` | Short Text | VARCHAR(50) | 50 | No | **UK** | None | Department name (e.g., `Intensive Care Unit (ICU)`, `Operating Theatre`). |
| `DepartmentName` | Short Text | VARCHAR(50) | 50 | No | None | None | Clinical division (e.g., `Critical Care`, `Surgical Services`, `Emergency`). |
| `LocationDescription` | Short Text | VARCHAR(100) | 100 | Yes | None | None | Physical campus location (e.g., `Block B, Level 2, Room 204`). |
| `BedCapacity` | Number (Integer) | INTEGER | 2 | No | $\ge 0$ | `0` | Number of patient beds allocated to ward. |
| `IsActive` | Yes/No | BOOLEAN | 1 | No | None | `True` | Operational status of the ward unit. |

---

### 2.3 Table: `Assets`
*Master register of all hospital biomedical equipment.*

| Column Name | MS Access Data Type | ANSI SQL Type | Size | Nullable | Key / Constraint | Default Value | Description / Business Meaning |
|---|---|---|---|---|---|---|---|
