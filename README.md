# Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)

**System Name:** HBMS (Hospital Biomedical Maintenance System)  
**Target Organization:** County Referral Hospital  
**Repository:** [https://github.com/ECE-Group4/CAT2-Application-programming](https://github.com/ECE-Group4/CAT2-Application-programming)

---

## 1. System Overview

A County Referral Hospital relies on critical biomedical assets to sustain life-support, critical care, and diagnostic operations. Equipment downtime directly affects patient safety, while external biomedical vendors frequently breach contracted Service Level Agreements (SLAs).

The **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)** is an integrated three-tier maintenance management platform connecting clinical hospital wards, the central biomedical engineering workshop, hospital administration, and external service vendors into an accountable operational workflow.

### Core Biomedical Equipment Categories Managed
1. **Mechanical Ventilators:** Life-support invasive and non-invasive ventilators (e.g., Hamilton-C6, Draeger Evita V800, Perseus A500). *Priority: Critical Care (Statutory 4-Hour Response Rule).*
2. **Patient Monitors:** Multi-parameter vital signs monitors tracking ECG, SpO2, and arterial pressures (e.g., Mindray ePM 12M, Philips IntelliVue MX40). *Priority: Critical Care / High.*
3. **Infusion Pumps:** Volumetric syringe and drip infusion pumps delivering continuous intravenous medication (e.g., Alaris GH Plus, B. Braun Infusomat Space). *Priority: General Care / Medium.*
4. **X-Ray Units:** Mobile and stationary diagnostic radiography imaging systems (e.g., GE Optima XR220amx, Shimadzu MobileDaRt). *Priority: Diagnostic / Routine.*

---

## 2. Integrated 3-Tier Architecture

```text
[ Ward Client Terminals ]                [ Executive Management ]
  (Java AlertSender / Forms)              (HTML Multi-Frame Portal)
            |                                         ^
   TCP 5055 | (JSON Alerts & Broadcasts)              | HTTP 8080 / Local
            v                                         |
+-------------------------------------------------------------------+
|               HBMS Application & Business Logic Tier              |
|                                                                   |
|   • Java TCP Workshop Server & Broadcast Hub (AlertReceiver:5055) |
|   • In-Memory Binary Max-Heap Priority Queue (PriorityQueueService)|
|   • Automated 4-Hour Critical-Care SLA Escalation Engine & Macros |
|   • Maintenance Cost Accounting Engine (Labor + Parts + Vendor)   |
|   • Durable JSON Lines Ingestion Bridge (alerts.jsonl)            |
+-------------------------------------------------------------------+
                                |
           ADO.NET / OleDb      |  (ACE OLEDB 12.0 / Jet OLEDB 4.0)
                                v
+-------------------------------------------------------------------+
|                   Relational Persistence Tier                     |
|                                                                   |
|   • Microsoft Access Relational Database (HBMS.accdb / HBMS.mdb)  |
|   • 11 Core Normalized Tables in 3NF (+ Audit/Bridge Tables)      |
|   • Primary / Foreign Key Referential Integrity                   |
|   • 6 Pre-Compiled Reporting Queries & VBA Escalation Macros      |
|   • Cross-Platform SQLite Verification Mirror (database/HBMS.sqlite)|
+-------------------------------------------------------------------+
                                ^
                                | Parameterized SQL
[ Biomedical Engineering Workstations ]
   (VB.NET 6-Tab Windows Forms Desktop Client — HBMS.Desktop)
```

---

## 3. Platform Modules & Component Guide

### 3.1 Systems Analysis & Modeling (`docs/analysis/`)
- **Software Requirements Specification (`docs/analysis/SRS.md`):** Functional requirements (`FR-01` to `FR-13`), non-functional requirements, use-case diagram, and requirements traceability matrix.
- **System Context Diagram (`docs/analysis/CONTEXT_DIAGRAM.md`):** Level-0 DFD delineating system boundaries and information flows across Ward Personnel, Biomedical Engineers, Hospital Administration, and External Vendors.
- **DFD Level-1 (`docs/analysis/DFD_LEVEL_1.md`):** Functional decomposition across Processes `1.0`–`6.0` and persistent stores `D1`–`D5`.
- **3-Tier Deployment Architecture (`docs/analysis/ARCHITECTURE_3TIER.md`):** Logical layering and physical hospital VLAN topology connecting wards, workshop servers, and administration.

### 3.2 Relational Database & 4-Hour Escalation Macros (`database/` and `HBMS/database/`)
- **3NF Relational Model:** Normalization study (`database/normalization_analysis.md`), Crow's Foot ERD (`database/erd.md`), Data Dictionary (`database/data_dictionary.md`), and DDL schemas (`database/schema.sql`, `HBMS/database/schema.sql`).
- **Automated Windows Bootstrapper (`HBMS/database/Create-HBMSDatabase.ps1`):** Creates native `HBMS.accdb` (ACE OLEDB 12.0) or `HBMS.mdb` (Jet OLEDB 4.0), enforces FK constraints, seeds realistic hospital records, and installs **6 saved Access SQL views** (`qry_ActiveBreakdowns`, `qry_OverdueCriticalCareBreakdowns`, `qry_DepartmentUptime`, `qry_JobCostSummary`, `qry_VendorSLACompliance`, `qry_PriorityQueueOrder`).
- **Native MS Access VBA Escalation Macros (`HBMS/database/macros/modSLAEscalation.bas` & `database/macros/modSLAEscalation.bas`):** Implements `AutoEscalateCriticalBreakdowns()` (4-hour critical-care SLA enforcement with non-duplicate logging to `EscalationLogs` & `AuditLogs`), `CheckLowStockSpareParts()`, and `CalculateJobTotalCost()`. See [`HBMS/database/macros/ACCESS_MACROS_GUIDE.md`](./HBMS/database/macros/ACCESS_MACROS_GUIDE.md).
- **Cross-Platform SQLite Mirror (`database/Create-HBMSSqlite.py` & `database/verify_database.py`):** Enables full schema, FK, and 6/6 analytical query verification on Linux, macOS, and Windows.

### 3.3 Visual Basic .NET Biomedical Engineer Dashboard (`HBMS/desktop/`)
- **Authentication (`LoginForm.vb`, `PasswordHasher.vb`):** PBKDF2-SHA256 verification (150,000 iterations) with role-based access control.
- **6-Tab Operations Console (`MainForm.vb`):**
  1. **Breakdown queue** — Binary max-heap priority queue (`Critical > High > Medium > Low`, FIFO tie-break), intake, response locking, engineer dispatch, maintenance lifecycle, Java alert import, and live portal publishing.
  2. **Equipment assets** — Live 20-unit biomedical asset register.
  3. **Spare parts** — Stock catalog with transactional consumption (`SparePartUsageForm.vb`).
  4. **Repair costs** — Itemized maintenance cost ledger (`RepairCostForm.vb`) with live `KES` expenditure summary.
  5. **SLA escalations** — `EscalationLogs` audit grid with 60-second timer surveillance and on-demand **Run 4-hour escalation check** trigger.
  6. **Department uptime** — Live departmental availability table.
- **Custom Modal Dialogs & Reference Management:** `ConfirmDialog.vb`, `BreakdownForm.vb`, `MaintenanceUpdateForm.vb`, and 6-tab `ReferenceDataForm.vb`.
- **Cross-Platform CLI & Automated Unit Tests:** `HBMS.Cli` (6-step workflow simulation) and `HBMS.Tests` (10 automated VB.NET unit tests).

### 3.4 HTML Executive Portal & Java TCP Alert Service (`HBMS/portal/` & `HBMS/java/`)
- **Multi-Frame HTML Executive Portal (`HBMS/portal/`):** Classic `<frameset>` layout (`index.html`, `header.html`, `navigation.html`) serving 6 styled views:
  - `overview.html` (KPIs & department availability bars)
  - `uptime.html` (department equipment availability table)
  - `wards.html` (interactive `<map>`/`<area>` hospital ward floor plan via `images/ward-map.svg`)
  - `equipment.html` (20 registered biomedical assets across 4 device categories)
  - `sla.html` (contracted vendor SLA matrix & 4-hour critical-care escalation tracker)
  - `maintenance.html` (controlled engineering workflow & `KES 91,125.00` repair cost ledger)
- **Java 17+ TCP Alert Server, Broadcast Hub & Ward Client (`HBMS/java/`):**
  - `AlertReceiver.java`: Multi-threaded `ServerSocket` on port `5055` validating bounded JSON alert packets, durably writing to `HBMS/integration/inbox/alerts.jsonl` (`FileChannel.force(true)`), broadcasting urgent alerts in real time to subscribed workshop monitors (`--listen` / `SUBSCRIBE`), and returning `{"messageId":"...","status":"RECEIVED"}` (or `REJECTED`).
  - `AlertSender.java` & `AlertApplication.java`: Ward PC client (`--send`), Workshop server (`--server`), and Workshop broadcast monitor (`--listen`).
  - `AlertInboxImporter.vb`: Idempotent bridge importing `alerts.jsonl` directly into the Access database breakdown queue.

---

## 4. Complete Run & Verification Instructions

### 4.1 Running Everything on Windows 10 / 11 (Full GUI + Access + Java + Portal)

> **Prerequisites:** Windows 10/11 (works with **.NET 8 SDK** or built-in **.NET Framework 4.8**, and **ACE OLEDB 12.0** or built-in **Jet OLEDB 4.0**). Install **JDK 17+** (`winget install EclipseAdoptium.Temurin.17.JDK`) for the Java TCP network service and **Python 3** (`winget install Python.Python.3.12`) for SQLite QA checks.

1. **Initialize the Microsoft Access Database (14 Tables, Relationships, Seed Data & 6 Saved Queries):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\HBMS\database\Create-HBMSDatabase.ps1 -Force
   ```
   - Open `HBMS\database\HBMS.accdb` (or `HBMS.mdb`) in Microsoft Access to view tables, relationships, and the 6 saved SQL queries.
   - Press `Alt+F11` -> **File -> Import File...** -> `HBMS\database\macros\modSLAEscalation.bas` to run `AutoEscalateCriticalBreakdowns()` directly in Access.

2. **Build & Launch the VB.NET 6-Tab Desktop GUI + Executive Portal:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\HBMS\scripts\build-desktop.ps1
   ```
   Then double-click **[`Launch-HBMS.bat`](./Launch-HBMS.bat)**.
   - **Default Login:** `admin` / `ChangeMe123!`
   - Opens `HBMS.Desktop.exe` (6 interactive tabs) alongside the Executive Web Portal in your browser.

3. **Run the Live Java TCP Alert Server & Broadcast Ward Alerts into Desktop:**
   - Double-click **[`Start-Alert-Server.bat`](./Start-Alert-Server.bat)** to launch the workshop TCP server on port `5055`.
   - *(Optional)* Open PowerShell to watch live workshop broadcasts:
     ```powershell
     cd HBMS\java\src\main\java
     java org/hbms/alerts/AlertApplication.java --listen --host 127.0.0.1 --port 5055
     ```
   - Double-click **[`Simulate-Ward-Alert.bat`](./Simulate-Ward-Alert.bat)** to transmit a live `CRITICAL` ICU Ventilator alert (`ASSET-VENT-001`).
   - In **`HBMS.Desktop.exe`**, click **Import ward alerts** to pull the alert into the Breakdown Queue, then click **Publish portal data** and refresh your browser.

4. **Run All 7 Automated Windows QA & Access Integration Tests:**
   - Double-click **[`Run-All-Tests.bat`](./Run-All-Tests.bat)** (or run `.\run-all-qa-checks.ps1`).
   - See [`docs/USER_QA_END_TO_END_TESTING_GUIDE.md`](./docs/USER_QA_END_TO_END_TESTING_GUIDE.md) for the complete UI QA walkthrough.

---

### 4.2 Running Everything on Linux / macOS

1. **Run All 6 Automated QA Suites in One Command:**
   ```bash
   ./run-all-qa-checks.sh
   ```
   Verifies:
   - Web Portal HTML/CSS/JS/JSON syntax (`verify-portal.sh`)
   - Web Portal live HTTP server & DOM rendering tests (`8/8` tests in `dashboard.test.js`)
   - Java validation & live TCP socket broadcast test (`13/13` checks in `AlertMessageSmokeTest.java`)
   - Cross-platform SQLite relational database integrity & analytical QA (`6/6` checks in `verify_database.py`)
   - VB.NET automated unit tests (`10/10` tests in `HBMS.Tests`)
   - VB.NET cross-platform CLI end-to-end simulation (`6/6` workflow steps in `HBMS.Cli`)

2. **Launch the Executive Web Portal Locally (Browser GUI):**
   ```bash
   bash HBMS/scripts/run-portal-server.sh 8080
   ```
   Open `http://127.0.0.1:8080/index.html` in any browser to explore all 6 executive portal pages and the interactive hospital ward map.

3. **Run the Live Java TCP Alert Server, Workshop Broadcast Monitor & Ward Client:**
   ```bash
   # Terminal 1: Start Workshop TCP Server on port 5055
   bash HBMS/scripts/run-java-server.sh

   # Terminal 2: Connect Workshop Broadcast Monitor
   cd HBMS/java/src/main/java
   java org/hbms/alerts/AlertApplication.java --listen --host 127.0.0.1 --port 5055

   # Terminal 3: Send Urgent Ward PC Breakdown Alert
   bash HBMS/scripts/run-java-sample-alert.sh

   # Inspect durable inbox
   cat HBMS/integration/inbox/alerts.jsonl
   ```

4. **Run Individual Subsystems Directly:**
   ```bash
   # Rebuild and verify cross-platform SQLite database
   python3 database/Create-HBMSSqlite.py && python3 database/verify_database.py

   # Run VB.NET automated unit tests & 6-step CLI simulation
   bash HBMS/tests/run-desktop-tests.sh
   bash HBMS/scripts/run-desktop-simulation.sh

   # Run Java validation & live TCP broadcast smoke test
   bash HBMS/tests/run-java-smoke.sh

   # Run HTML Portal lint & live HTTP/DOM tests
   bash HBMS/scripts/verify-portal.sh
   bash HBMS/tests/run-portal-tests.sh
   ```

---

## 5. Captured Prototype Evidence (`HBMS/evidence/`)

Live screenshots of the running platform are cataloged in [`HBMS/evidence/README.md`](./HBMS/evidence/README.md):
- `01-portal-overview.png` — Executive Overview KPIs & Department Availability Bars
- `02-portal-department-uptime.png` — Department Equipment Availability Table
- `03-portal-ward-map.png` — Interactive Hospital Ward Floor Plan (`<map>`/`<area>`)
- `04-portal-equipment-register.png` — Registered Biomedical Assets (20 Units)
- `05-portal-sla-performance.png` — Vendor SLA Management & 4-Hour Escalation Matrix
- `06-portal-maintenance-activity.png` — Maintenance Workflow & Repair Cost Ledger (`KES 91,125.00`)
- `07-java-workshop-broadcast-listener.png` — Live Java Workshop Broadcast Monitor (`--listen`)
- `08-java-ward-alert-sender-inbox.png` — Live Java Ward Alert Sender (`RECEIVED` ACK) & `alerts.jsonl` Inbox

---

## 6. Repository Structure

```text
├── database/                         # 3NF relational schema, queries, VBA macros & SQLite QA
│   ├── schema.sql                    # SQL DDL defining all 11 core tables
│   ├── data_dictionary.md            # Attribute specifications, types, and constraints
│   ├── normalization_analysis.md     # 1NF to 3NF formal normalization study
│   ├── erd.md                        # Entity-Relationship Diagram (Crow's Foot notation)
│   ├── queries.sql                   # Stored Access SQL queries & views
│   ├── synthetic_dataset.sql         # Synthetic demonstration dataset
│   ├── macros/modSLAEscalation.bas   # MS Access VBA automated 4-hour escalation macros
│   ├── Create-HBMSSqlite.py          # Cross-platform SQLite database generator
│   ├── HBMS.sqlite                   # Pre-compiled cross-platform SQLite database
│   └── verify_database.py            # Automated 6/6 database QA & query verification runner
│
├── docs/                             # Engineering analysis, architecture & testing guides
│   ├── analysis/
│   │   ├── SRS.md                    # Software Requirements Specification & Use Cases
│   │   ├── CONTEXT_DIAGRAM.md        # Level-0 Context Diagram & Information Flows
│   │   ├── DFD_LEVEL_1.md            # Functional Process Decomposition (1.0 to 6.0)
│   │   └── ARCHITECTURE_3TIER.md     # 3-Tier Physical & Logical Deployment Architecture
│   ├── GROUP4_HBMS_TEAM_DESIGN_BLUEPRINT.md
│   └── USER_QA_END_TO_END_TESTING_GUIDE.md
│
├── HBMS/                             # Standalone runnable multi-tier application package
│   ├── database/                     # Access schema, Create-HBMSDatabase.ps1, HBMS.mdb & VBA macros
│   ├── desktop/
│   │   ├── HBMS.Desktop/             # VB.NET 6-tab WinForms application (.sln, .vbproj, Forms, Services)
│   │   └── HBMS.Cli/                 # Cross-platform VB.NET CLI simulation runner
│   ├── java/                         # Pure Java 17+ TCP alert server, broadcast hub & ward client
│   ├── portal/                       # Multi-frame HTML executive portal, CSS, JS, SVG map & snapshots
│   ├── integration/                  # Alert TCP protocol spec & durable inbox contract
│   ├── evidence/                     # Live prototype screenshots (01–08)
│   ├── docs/                         # Technical design, workflows, operations & diagrams
│   ├── scripts/                      # Build, HTTP/Java server, simulation & QA scripts
│   └── tests/                        # VB.NET unit tests, Access integration, Java & Portal suites
│
├── Launch-HBMS.bat                   # Windows one-click launcher (Access + Desktop GUI + Portal)
├── Start-Alert-Server.bat            # Windows launcher for Java TCP Workshop Alert Server (Port 5055)
├── Simulate-Ward-Alert.bat           # Windows launcher to broadcast a live ICU ward alert
├── Run-All-Tests.bat                 # Windows launcher for all 7 automated QA suites
├── run-all-qa-checks.sh              # Linux/macOS unified 6/6 QA suite entrypoint
└── run-all-qa-checks.ps1             # Windows unified 7/7 QA suite entrypoint
```
