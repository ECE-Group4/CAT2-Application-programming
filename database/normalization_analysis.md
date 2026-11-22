# Relational Database Normalization Analysis (1NF to 3NF)
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Document Version:** 1.0  
**Tracking Issue:** [Issue #6: [TASK-2.2] Database Normalization Analysis (1NF to 3NF) & Entity-Relationship Diagram (ERD)](https://github.com/ECE-Group4/CAT2-/issues/6)

---

## 1. Executive Summary & Normalization Objectives

In compliance with the ECE 2423 curriculum on Relational Database Engineering, this document details the formal normalization process applied to the **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)**. Starting from an unnormalized, flat clinical maintenance log containing repeating groups and composite fields, the database structure was systematically normalized through **First Normal Form (1NF)**, **Second Normal Form (2NF)**, and **Third Normal Form (3NF)**.

### Governing Engineering Objectives:
1. **Eliminate Data Redundancy:** Avoid duplicate storage of equipment specifications, ward locations, and vendor contract terms across repetitive breakdown records.
2. **Prevent Modification Anomalies:** Ensure that adding a new biomedical device, updating a vendor phone number, or deleting a completed work order causes zero unintended data corruption.
3. **Preserve Functional Dependencies & Lossless Decomposition:** Guarantee that decomposing large unnormalized entities into smaller relations retains all data integrity constraints and allows full relational reconstruction via standard SQL `JOIN` operations.

---

## 2. Unnormalized Form (UNF)

In typical legacy paper logbooks or non-relational spreadsheets, a single hospital maintenance log entry attempts to capture all operational information in one unnormalized record:

$$\text{UNF\_MaintenanceLog}(\underline{\text{BreakdownRef}}, \text{ReportedAt}, \text{AssetCode}, \text{EquipmentName}, \text{Category}, \text{Model}, \text{SerialNo}, \text{WardName},$$
$$\text{Department}, \text{Severity}, \text{VendorName}, \text{VendorPhone}, \text{SLA\_Hours}, \text{EngineerName}, \text{LaborHours},$$
$$\{\text{PartCode}, \text{PartName}, \text{PartQty}, \text{PartCost}\}, \text{JobTotalCost}, \text{EscalationReason}, \text{Status})$$

### Flaws & Vulnerabilities in UNF:
- **Repeating Groups:** Multiple spare parts used during a single maintenance job are stored as repeating, comma-separated lists or variable-length repeating groups ($\{\text{PartCode}, \text{PartName}, \dots\}$).
- **Multi-Valued Cells:** A single database field holds composite arrays, violating basic relational atomicity.
- **Extreme Data Duplication:** Every time a breakdown occurs on the same Hamilton-C6 ventilator, the manufacturer, model, serial number, ward name, vendor contact details, and contractual SLA hours are re-typed.

---

## 3. First Normal Form (1NF)

### 3.1 Definition & Transformation Rule
> **A relation is in First Normal Form (1NF) if and only if:**
> 1. All attribute values are atomic (each cell contains exactly one scalar value; no repeating groups, arrays, or comma-separated lists).
> 2. Every row is unique and identifiable by a defined Primary Key.

### 3.2 Transformation to 1NF:
To achieve 1NF, the repeating groups of spare parts are eliminated by creating separate rows for each consumed spare part, and atomic surrogate primary keys (`BreakdownID`, `AssetID`, `PartID`, etc.) are established.

$$\text{1NF\_Breakdown}(\underline{\text{BreakdownRef}}, \underline{\text{PartCode}}, \text{ReportedAt}, \text{AssetCode}, \text{EquipmentName}, \text{Category}, \text{Model}, \text{SerialNo},$$
$$\text{WardName}, \text{Department}, \text{Severity}, \text{VendorName}, \text{VendorPhone}, \text{SLA\_Hours}, \text{EngineerName},$$
$$\text{LaborHours}, \text{PartName}, \text{PartQty}, \text{PartCost}, \text{JobTotalCost}, \text{Status})$$

### 3.3 Functional Dependencies in 1NF:
1. $\text{BreakdownRef} \rightarrow \text{ReportedAt}, \text{AssetCode}, \text{EquipmentName}, \text{Category}, \text{Model}, \text{SerialNo}, \text{WardName}, \text{Department}, \text{Severity}, \text{VendorName}, \text{SLA\_Hours}$
2. $\{\text{BreakdownRef}, \text{PartCode}\} \rightarrow \text{PartQty}, \text{PartCost}$
3. $\text{PartCode} \rightarrow \text{PartName}, \text{PartCost}$
4. $\text{AssetCode} \rightarrow \text{EquipmentName}, \text{Category}, \text{Model}, \text{SerialNo}, \text{WardName}, \text{Department}$
5. $\text{VendorName} \rightarrow \text{VendorPhone}, \text{SLA\_Hours}$

### 3.4 Remaining Flaws in 1NF:
- **Partial Functional Dependencies:** Attributes like `PartName` depend only on `PartCode`, not on the entire composite key $\{\text{BreakdownRef}, \text{PartCode}\}$.
- **Massive Redundancy:** Repeating `BreakdownRef` for every part consumed duplicates all breakdown, asset, and vendor data.

---

## 4. Second Normal Form (2NF)

### 4.1 Definition & Transformation Rule
> **A relation is in Second Normal Form (2NF) if and only if:**
> 1. It is already in 1NF.
> 2. Every non-key attribute is **fully functionally dependent** on the primary key (i.e., no partial dependencies exist where an attribute depends on only a subset of a composite primary key).

