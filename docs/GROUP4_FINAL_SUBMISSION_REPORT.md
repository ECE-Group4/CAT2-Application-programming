# KIRINYAGA UNIVERSITY
## SCHOOL OF PURE AND APPLIED SCIENCES
### DEPARTMENT OF PURE AND APPLIED SCIENCES

**ACADEMIC YEAR:** 2026/2027  
**PROGRAMME:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**UNIT CODE & TITLE:** ECE 2423 – Advanced Programming  
**LECTURER:** Dr. Stephen Kahara Wanjau, PhD  
**ASSESSMENT:** Group Continuous Assessment Test (CAT 2)  
**SUBMISSION DATE:** Friday, December 11, 2026  

---

# GROUP 4 — CASE STUDY PROJECT REPORT

**EXACT CASE STUDY QUESTION HANDLED:**  
> **GROUP 4: County Referral Hospital Biomedical Equipment Maintenance & SLA System (100 Marks)**  
> *Scenario:* A County Referral Hospital relies on critical biomedical devices (patient monitors, infusion pumps, X-ray units, and ventilators). Equipment downtime directly impacts patient care, and external biomedical vendors frequently breach Service Level Agreements (SLAs). Hospital administration needs a digital maintenance management system.

---

## PARTICIPATING GROUP 4 MEMBERS

| # | Full Name | Registration Number | Role / Contribution |
|---|---|---|---|
| 1 | *[Enter Group Leader Full Name]* | *[Enter Reg. No.]* | Team Lead, Integration & QA |
| 2 | *[Enter Member 2 Full Name]* | *[Enter Reg. No.]* | Systems Analysis & 3-Tier Modeling |
| 3 | *[Enter Member 3 Full Name]* | *[Enter Reg. No.]* | Access Relational Database & SLA Macros |
| 4 | *[Enter Member 4 Full Name]* | *[Enter Reg. No.]* | Visual Basic Desktop Engineer Dashboard |
| 5 | *[Enter Member 5 Full Name]* | *[Enter Reg. No.]* | HTML Executive Portal & Java TCP Networking |

*(Note: Replace the bracketed entries above with the verified full names and registration numbers of all participating Group 4 members before exporting to PDF and submitting to `swanjau@kyu.ac.ke`.)*

---

## TABLE OF CONTENTS

1. [Task 1: Systems Analysis & Client-Server Modeling (20 Marks)](#1-task-1-systems-analysis--client-server-modeling-20-marks)
2. [Task 2: Access/VB Database & Automated Escalation Macros (25 Marks)](#2-task-2-accessvb-database--automated-escalation-macros-25-marks)
3. [Task 3: Visual Basic Biomedical Engineer Dashboard (25 Marks)](#3-task-3-visual-basic-biomedical-engineer-dashboard-25-marks)
4. [Task 4: HTML Executive Dashboard & Java Notification Client (30 Marks)](#4-task-4-html-executive-dashboard--java-notification-client-30-marks)
5. [End-to-End Integration, Testing & Prototype Screenshots](#5-end-to-end-integration-testing--prototype-screenshots)
6. [Source Code & Project File Index](#6-source-code--project-file-index)

---

## 1. Task 1: Systems Analysis & Client-Server Modeling (20 Marks)

Full detailed deliverables reside in:
- [`docs/analysis/SRS.md`](./analysis/SRS.md)
- [`docs/analysis/CONTEXT_DIAGRAM.md`](./analysis/CONTEXT_DIAGRAM.md)
- [`docs/analysis/DFD_LEVEL_1.md`](./analysis/DFD_LEVEL_1.md)
- [`docs/analysis/ARCHITECTURE_3TIER.md`](./analysis/ARCHITECTURE_3TIER.md)

### 1.1 Software Requirements Summary
- **Functional Requirements (FR-01 to FR-13):** Asset registration across four core categories (Ventilators, Patient Monitors, Infusion Pumps, X-Ray Units), ward location mapping, vendor and SLA registration, fault intake and clinical priority queuing, automated 4-hour critical-care escalation, work order lifecycle (`Reported -> Responded -> Assigned -> InProgress -> Repaired -> Verified -> Closed`), spare-part inventory deduction, composite repair cost accounting, executive uptime portal, and Java TCP socket ward alert transmission.
- **Non-Functional Requirements:** Role-based authentication with PBKDF2-SHA256 (150,000 iterations), parameterized SQL via OleDb to prevent SQL injection, transactional stock updates, non-duplicate escalation records, and durable JSONL alert queuing.

### 1.2 Context Diagram (Level-0 DFD)
External actors interacting with the central **HBMS Platform (Process 0.0)**:
- **Ward Personnel:** Submit equipment breakdown reports, fault symptoms, and urgent TCP alert packets; receive incident reference codes (`BRK-...`), repair status updates, and TCP `RECEIVED` acknowledgements.
- **Biomedical Engineers:** Receive prioritized work orders, 4-hour escalation warnings, and spare-part stock alerts; submit diagnoses, labor hours, part requisitions, and post-repair verification notes.
- **Hospital Administration:** Define SLA policies and query departmental uptime, vendor SLA compliance, and maintenance expenditure logs.
- **External Vendors:** Receive critical work order dispatches and 4-hour SLA breach notices; provide response timestamps and external calibration invoices.

### 1.3 Data Flow Diagram (DFD Level-1)
Decomposes HBMS into six cohesive processes:
1. **1.0 Asset & Ward Management** $\leftrightarrow$ `D1: Assets & Wards`
2. **2.0 Breakdown Reporting & Fault Triage** $\leftrightarrow$ `D1`, `D3: Breakdowns`
3. **3.0 Priority Queuing & SLA Tracking** $\leftrightarrow$ `D2: Vendors & SLAs`, `D3`
4. **4.0 Maintenance Work Order Execution** $\leftrightarrow$ `D1`, `D3`, `D4: Jobs, Parts & Costs`
5. **5.0 Notification & 4-Hour Automated Escalation** $\leftrightarrow$ `D3`, `D5: Escalation Logs`
6. **6.0 Executive Reporting & Uptime Analytics** $\leftrightarrow$ `D1..D5`

### 1.4 3-Tier Client/Server Deployment Model
- **Tier 1 (Presentation):** VB.NET Windows Forms Desktop Client (`HBMS.Desktop.exe`) at the Biomedical Workshop, Java Ward Alert Client (`AlertSender.java`) on Ward PCs, and HTML Multi-Frame Executive Portal (`HBMS/portal/index.html`) for Hospital Administration.
- **Tier 2 (Application & Business Logic):** `HbmsService.vb` (priority queue sorting, 4-hour SLA escalation engine, transactional stock & repair cost accounting), `AlertInboxImporter.vb`, and `AlertReceiver.java` multi-threaded TCP server on port `5055`.
- **Tier 3 (Data Persistence):** Microsoft Access relational database (`HBMS.accdb` / `HBMS.mdb` via ACE/Jet OLEDB) enforcing primary/foreign key integrity.

---

## 2. Task 2: Access/VB Database & Automated Escalation Macros (25 Marks)

Full detailed deliverables reside in:
- [`database/normalization_analysis.md`](../database/normalization_analysis.md)
- [`database/erd.md`](../database/erd.md)
- [`database/data_dictionary.md`](../database/data_dictionary.md)
- [`database/schema.sql`](../database/schema.sql) and [`HBMS/database/schema.sql`](../HBMS/database/schema.sql)
- [`database/queries.sql`](../database/queries.sql)
- [`HBMS/database/Create-HBMSDatabase.ps1`](../HBMS/database/Create-HBMSDatabase.ps1) (creates all 14 tables, foreign keys, synthetic seed records, and 6 stored Access SQL queries/views)
- [`HBMS/database/macros/modSLAEscalation.bas`](../HBMS/database/macros/modSLAEscalation.bas) & [`database/macros/modSLAEscalation.bas`](../database/macros/modSLAEscalation.bas) (MS Access VBA automated 4-hour escalation, low-stock reorder alert, and job cost macros)
- [`HBMS/database/macros/ACCESS_MACROS_GUIDE.md`](../HBMS/database/macros/ACCESS_MACROS_GUIDE.md)

### 2.1 Normalization (1NF to 3NF) & Relational Entities
Starting from an unnormalized paper maintenance log containing repeating spare-part groups and transitive ward/vendor attributes, the database is decomposed into **Third Normal Form (3NF)**:
1. `Wards` (`WardID` PK, `WardCode` UK, `WardName`, `DepartmentName`, `LocationDescription`, `IsActive`)
2. `Users` (`UserID` PK, `FullName`, `Username` UK, `PasswordHash`, `RoleName`, `IsActive`, `CreatedAt`)
3. `Vendors` (`VendorID` PK, `VendorCode` UK, `VendorName`, `ContactPerson`, `Phone`, `Email`, `IsActive`)
4. `VendorSLAs` (`SLAID` PK, `VendorID` FK, `SLAName`, `ResponseHours`, `ResolutionHours`, `EffectiveFrom`, `EffectiveTo`, `IsActive`)
5. `Assets` (`AssetID` PK, `AssetCode` UK, `EquipmentName`, `EquipmentCategory`, `WardID` FK, `Criticality`, `AssetStatus`, `VendorID` FK)
6. `Breakdowns` (`BreakdownID` PK, `BreakdownRef` UK, `AssetID` FK, `ReportedByUserID` FK, `SLAID` FK, `ReportedAt`, `Severity`, `ResponseDeadline`, `ResponseAt`, `Status`)
7. `MaintenanceJobs` (`JobID` PK, `BreakdownID` FK, `EngineerUserID` FK, `AssignedAt`, `StartedAt`, `CompletedAt`, `Diagnosis`, `WorkPerformed`, `VerificationNotes`, `JobStatus`)
8. `SpareParts` (`PartID` PK, `PartCode` UK, `PartName`, `QuantityAvailable`, `ReorderLevel`, `UnitCost`, `IsActive`)
9. `JobSpareParts` (`JobPartID` PK, `JobID` FK, `PartID` FK, `QuantityUsed`, `UnitCostAtUse`, `UsedAt`)
10. `RepairCosts` (`CostID` PK, `JobID` FK, `CostType`, `Description`, `Amount`, `RecordedAt`, `RecordedByUserID` FK)
11. `EscalationLogs` (`EscalationID` PK, `BreakdownID` FK, `EscalatedAt`, `EscalationLevel`, `Reason`, `NotifiedTo`, `NotificationStatus`)
*(Plus `AuditLogs`, `ImportedAlerts`, and `NotificationLogs` supporting operational auditing and idempotent Java alert ingestion.)*

### 2.2 Automated 4-Hour Critical Care SLA Escalation Rule
When a breakdown is logged for `CRITICAL_CARE` equipment (e.g., Ventilators, ICU Monitors):
$$\text{ResponseDeadline} = \text{ReportedAt} + \min(\text{VendorSLA.ResponseHours},\ 4.0\text{ Hours})$$
A 60-second background monitor (`refreshTimer` in `MainForm.vb` + `HbmsService.RunEscalations()`) checks:
- `Assets.Criticality = 'CRITICAL_CARE'`
- `Breakdowns.ResponseAt IS NULL`
- `Breakdowns.ResponseDeadline < Now()`
- `Breakdowns.Status NOT IN ('Closed', 'Cancelled')`
- `NOT EXISTS` matching record in `EscalationLogs` for `(BreakdownID, 'FOUR_HOUR_RESPONSE')`

Overdue incidents are automatically inserted into `EscalationLogs`, surfaced in the console status bar, and flagged via a custom modal dialog (`ConfirmDialog`).

---

## 3. Task 3: Visual Basic Biomedical Engineer Dashboard (25 Marks)

Full source code resides in [`HBMS/desktop/HBMS.Desktop/`](../HBMS/desktop/HBMS.Desktop/):
- **Authentication (`Forms/LoginForm.vb`, `Services/PasswordHasher.vb`):** PBKDF2-SHA256 verification (150,000 iterations) with role-based session launch.
- **Operations Console (`Forms/MainForm.vb`):** Six-tabbed command center (`Breakdown queue`, `Equipment assets`, `Spare parts`, `Repair costs`, `SLA escalations`, `Department uptime`), 60-second SLA surveillance timer, on-demand 4-hour escalation check, and action toolbar.
- **Logical Data Structures (`Domain/Models.vb`, `Services/PriorityQueueService.vb`):**
  - User-defined structured records `EquipmentRecord` and `BreakdownQueueRecord`, plus `Severity` and `BreakdownStatus` enums.
  - Binary max-heap `PriorityQueueService` ordering active breakdowns by clinical urgency (`Critical > High > Medium > Low`) with FIFO tie-breaking on `ReportedAt`.
- **Custom Modal Dialogs (`Forms/ConfirmDialog.vb`):** Custom confirmation and critical-care escalation warning dialogs alongside defensive input validation across `BreakdownForm.vb`, `MaintenanceUpdateForm.vb`, `ReferenceDataForm.vb`, `SparePartUsageForm.vb`, and `RepairCostForm.vb`.
- **Spare Parts & Repair Cost Accounting (`Services/HbmsService.vb`):** Transactional stock deduction preventing negative inventory and itemized repair cost capture (`Internal Labor + Spare Parts + External Vendor Fee`).

---

## 4. Task 4: HTML Executive Dashboard & Java Notification Client (30 Marks)

### 4.1 HTML Multi-Frame Executive Portal (`HBMS/portal/`)
- **Frameset Entry (`index.html`):** Classic HTML `<frameset>` layout dividing `header.html` (top banner), `navigation.html` (left menu), and `overview.html` (main content frame).
- **Interactive Ward Map (`wards.html`, `images/ward-map.svg`):** Client-side `<map name="hospital-map">` with responsive `<area>` hotspots linking ICU, Emergency, Radiology, Operating Theatre, General Ward, and Biomedical Workshop directly to their sections in `equipment.html`.
- **Structured Data Pages (`overview.html`, `uptime.html`, `equipment.html`, `sla.html`, `maintenance.html`):** Styled typography (`css/portal.css`), departmental availability bars & tables (`js/dashboard.js` + `data/uptime.json` / `data/uptime.js`), 20-unit biomedical asset table, vendor SLA compliance table, and repair cost ledger.

### 4.2 Java TCP Client-Server Prototype (`HBMS/java/src/main/java/org/hbms/alerts/`)
- **`AlertReceiver.java`:** Multi-threaded `java.net.ServerSocket` on port `5055` backed by a concurrent `ExecutorService` thread pool. Reads bounded newline-delimited JSON frames (max `8192` bytes), validates via `AlertMessage.validate()`, durably appends to `integration/inbox/alerts.jsonl` using `FileChannel.force(true)`, broadcasts urgent alerts in real time to all connected workshop monitor clients (`SUBSCRIBE` / `--listen`), and replies with `{"messageId":"...","status":"RECEIVED"}` (or `REJECTED` on invalid packets).
- **`AlertSender.java` & `AlertApplication.java`:** Ward terminal TCP client transmitting urgent equipment breakdown JSON packets (`--send --host ... --port 5055 --asset ... --ward ... --severity ... --description ...`).
- **`AlertInboxImporter.vb`:** Desktop bridge importing pending alerts from `alerts.jsonl` into the Access database idempotently via `ImportedAlerts`.

---

## 5. End-to-End Integration, Testing & Prototype Screenshots

### 5.1 Automated Verification Summary
- **Web Portal Verification (`HBMS/tests/portal/dashboard.test.js` & `verify-portal.sh`):** 7/7 automated checks passed (all 15 resources present, 20 assets / 17 operational across 5 departments, `<frameset>` layout, 6 navigation links, `<map>`/`<area>` interactive ward map hotspots, 20 registered assets + ward anchors, 4-hour SLA matrix, and KES 91,125.00 repair cost ledger).
- **Java Socket & Broadcast Verification (`HBMS/tests/java/AlertMessageSmokeTest.java`):** 13/13 checks passed (schema validation, JSON round-trip, live TCP `ServerSocket` bind, live workshop `SUBSCRIBE` broadcast reception, Ward PC `AlertSender` transmission & `RECEIVED` ACK, durable `alerts.jsonl` persistence, and malformed packet `REJECTED` response).
- **VB.NET Unit Tests (`HBMS.Tests`):** 10/10 passed (PriorityQueue max-heap ordering, FIFO tie-breaking, non-destructive snapshot, empty queue guard, PBKDF2 hashing & constant-time rejection, overdue SLA evaluation across open/closed/cancelled states, domain structures, 4-hour critical-care SLA cap, and composite repair cost accounting).
- **VB.NET CLI Simulation (`HBMS.Cli`):** 6/6 workflow steps passed (authentication, asset ingestion, priority queue triage, 4-hour SLA breach detection, repair cost rollup `KES 91,125.00`, live portal snapshot export).
- **Database QA (`database/verify_database.py`):** 6/6 analytical checks passed with 0 foreign-key violations across 20 assets, 5 wards, 5 vendors, 5 SLAs, 5 breakdowns, 3 jobs, 10 spare parts, and 5 repair costs.
- **Access DB + VB.NET Service Integration (`Run-AccessIntegrationTest.ps1`):** End-to-end live OleDb verification against `HBMS.mdb` ready for Windows execution (authentication, 20 assets, non-duplicate 4-hour escalation, priority queue ranking, full repair/verify/close lifecycle, idempotent ward alert import).

### 5.2 Working Prototype Screenshots
Captured local portal screenshots in `Pics/`:
- `Pics/Screenshot 2026-12-11 154641.png` — HBMS Executive Portal Overview (20 Registered Assets, 17 Operational, 85.0% Uptime, 3 Open Breakdowns)
- `Pics/Screenshot 2026-12-11 154657.png` — Vendor SLA Management View (Response Time, Resolution Time, Critical-Care Escalation)
- `Pics/Screenshot 2026-12-11 154709.png` — Department Equipment Availability Table

---

## 6. Source Code & Project File Index

| Component | Key Files |
|---|---|
| **Launchers & QA Runners** | `Launch-HBMS.bat`, `Simulate-Ward-Alert.bat`, `Start-Alert-Server.bat`, `Run-All-Tests.bat`, `run-all-qa-checks.ps1`, `run-all-qa-checks.sh` |
| **Systems Analysis Docs** | `docs/analysis/SRS.md`, `CONTEXT_DIAGRAM.md`, `DFD_LEVEL_1.md`, `ARCHITECTURE_3TIER.md`, `docs/GROUP4_HBMS_TEAM_DESIGN_BLUEPRINT.md` |
| **Database & Macros** | `HBMS/database/Create-HBMSDatabase.ps1`, `HBMS/database/schema.sql`, `HBMS/database/HBMS.mdb`, `HBMS/database/macros/modSLAEscalation.bas`, `HBMS/database/macros/ACCESS_MACROS_GUIDE.md`, `database/schema.sql`, `queries.sql`, `synthetic_dataset.sql`, `database/macros/modSLAEscalation.bas`, `verify_database.py`, `HBMS.sqlite` |
| **VB.NET Desktop & Tests** | `HBMS/desktop/HBMS.Desktop/**`, `HBMS/desktop/HBMS.Cli/**`, `HBMS/tests/desktop/HBMS.Tests/**`, `HBMS/tests/desktop/Run-AccessIntegrationTest.ps1` |
| **HTML Executive Portal** | `HBMS/portal/index.html`, `header.html`, `navigation.html`, `overview.html`, `uptime.html`, `wards.html`, `equipment.html`, `sla.html`, `maintenance.html`, `css/portal.css`, `js/dashboard.js`, `images/ward-map.svg`, `data/uptime.json`, `data/uptime.js` |
| **Java Alert Service** | `HBMS/java/pom.xml`, `HBMS/java/src/main/java/org/hbms/alerts/*.java`, `HBMS/java/src/test/java/org/hbms/alerts/AlertMessageTest.java`, `HBMS/tests/java/AlertMessageSmokeTest.java` |
