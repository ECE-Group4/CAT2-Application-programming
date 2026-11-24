# Database Engineering & Demonstration Guide
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Database File:** `HBMS.accdb`  
**Tracking Issues:**
- [Issue #5: [TASK-2.1] Microsoft Access Database Schema & Data Dictionary Design](https://github.com/ECE-Group4/CAT2-/issues/5)
- [Issue #6: [TASK-2.2] Database Normalization Analysis (1NF to 3NF) & Entity-Relationship Diagram (ERD)](https://github.com/ECE-Group4/CAT2-/issues/6)
- [Issue #7: [TASK-2.3] MS Access SQL Queries, Data Views & Synthetic Demonstration Dataset](https://github.com/ECE-Group4/CAT2-/issues/7)

---

## 1. Directory Structure

```
database/
├── schema.sql                   # Complete DDL script creating all 11 relational tables
├── data_dictionary.md           # Detailed technical data dictionary for all entities & attributes
├── normalization_analysis.md    # Formal 1NF to 3NF normalization study & anomaly proofs
├── erd.md                       # Crow's Foot Entity-Relationship Diagram & cardinalities
├── queries.sql                  # Pre-compiled MS Access SQL reporting queries & views
├── synthetic_dataset.sql        # Comprehensive realistic demonstration dataset
└── README.md                    # Database documentation & execution guide (this file)
```

---

## 2. Summary of Database Entities

The relational database enforces 11 normalized tables in Third Normal Form (3NF):

| # | Entity Name | Primary Key | Description | Record Count in Dataset |
|---|---|---|---|---|
| 1 | **`Users`** | `UserID` | Hospital staff accounts, roles, and authentication credentials | 4 |
| 2 | **`Wards`** | `WardID` | Hospital clinical locations and departmental divisions | 5 |
| 3 | **`Assets`** | `AssetID` | Master biomedical equipment register (Ventilators, Monitors, Pumps, X-Ray) | 20 |
| 4 | **`Vendors`** | `VendorID` | Medical equipment manufacturers and service contractors | 5 |
| 5 | **`VendorSLAs`** | `SLAID` | Contractual response and resolution SLA commitments | 5 |
| 6 | **`BreakdownLogs`** | `BreakdownID` | Equipment failure events, triage, response times, and state | 5 |
