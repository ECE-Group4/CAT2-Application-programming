# Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)

[![HBMS Multi-Tier CI](https://github.com/ECE-Group4/CAT2-Application-programming/actions/workflows/ci.yml/badge.svg)](https://github.com/ECE-Group4/CAT2-Application-programming/actions/workflows/ci.yml)

A complete, multi-tier maintenance management platform built for a **County Referral Hospital** to track life-critical biomedical devices, prioritize equipment repairs, enforce vendor Service Level Agreements (SLAs), automatically escalate overdue critical-care breakdowns, account for spare parts and repair costs, broadcast urgent ward alerts over TCP/IP, and display live departmental equipment availability to hospital leadership.

**Repository:** [https://github.com/ECE-Group4/CAT2-Application-programming](https://github.com/ECE-Group4/CAT2-Application-programming) · **[Changelog](./CHANGELOG.md)**

---

## Table of Contents

1. [What Problem HBMS Solves](#1-what-problem-hbms-solves)
2. [Biomedical Equipment & Hospital Wards Covered](#2-biomedical-equipment--hospital-wards-covered)
3. [How Everything Connects (3-Tier Architecture)](#3-how-everything-connects-3-tier-architecture)
4. [Complete System Components](#4-complete-system-components)
   - [4.1 Systems Analysis & Design Diagrams](#41-systems-analysis--design-diagrams)
   - [4.2 Relational Database & 4-Hour Escalation Macros](#42-relational-database--4-hour-escalation-macros)
   - [4.3 Visual Basic .NET Biomedical Engineer Desktop App](#43-visual-basic-net-biomedical-engineer-desktop-app)
   - [4.4 HTML Executive Web Portal](#44-html-executive-web-portal)
   - [4.5 Java TCP Ward Alert Server, Broadcast Hub & Client](#45-java-tcp-ward-alert-server-broadcast-hub--client)
5. [Core Business Rules & Calculations (Explained Simply)](#5-core-business-rules--calculations-explained-simply)
6. [How to Run Everything on Windows 10 / 11](#6-how-to-run-everything-on-windows-10--11)
7. [How to Run Everything on Linux / macOS](#7-how-to-run-everything-on-linux--macos)
8. [What Runs on Linux vs. Windows](#8-what-runs-on-linux-vs-windows)
9. [Working Prototype Screenshots](#9-working-prototype-screenshots)
10. [Complete Repository Structure](#10-complete-repository-structure)
11. [Troubleshooting & Common Questions](#11-troubleshooting--common-questions)

---

## 1. What Problem HBMS Solves

In a County Referral Hospital, clinicians depend on life-support and diagnostic devices every minute. When a mechanical ventilator, ICU monitor, infusion pump, or X-ray unit fails:

- Paper logbooks and informal phone calls delay repair response and lose accountability.
- Critical life-support breakdowns compete with routine equipment faults when there is no clinical priority queue.
- External equipment vendors miss contractual SLA response targets without automated tracking or escalation alerts.
- Workshop spare parts and composite repair expenses (labor + replacement parts + vendor fees) go untracked.
- Hospital leadership lacks a clear, real-time view of which departments have operational equipment.

**HBMS solves all five problems in one integrated platform** serving four user groups:

| Role | Where They Work | What They Do in HBMS |
| :--- | :--- | :--- |
| **Ward Personnel** (Nurses, Clinical Officers) | ICU, Theatre, Emergency, Radiology, General Wards | Report equipment faults and send urgent TCP breakdown alerts directly to the biomedical workshop. |
| **Biomedical Engineers** | Central Biomedical Workshop | Triage prioritized work orders, record first response, diagnose faults, deduct spare parts, log repair costs, verify repairs, and close jobs. |
| **Hospital Administration** | Executive Offices | View live department equipment availability, interactive hospital ward map, vendor SLA performance, and repair expenditure via the HTML Executive Portal. |
| **External Biomedical Vendors** | Contracted OEM / Service Partners | Governed by contractual response/resolution SLA windows tracked automatically per asset and breakdown. |

---

## 2. Biomedical Equipment & Hospital Wards Covered

The pre-seeded hospital dataset models **20 realistic biomedical assets** across **4 clinical equipment categories**, **5 hospital wards**, **5 contracted vendors**, and **10 biomedical spare parts**:

### Equipment Categories (20 Registered Units)
| Category | Units | Example Devices | Typical Criticality |
| :--- | :---: | :--- | :--- |
| **Mechanical Ventilators** | 5 | Hamilton-C6, Draeger Evita V800, Hamilton-T1, Perseus A500, Philips V60 Plus | `CRITICAL_CARE` (4-hour response rule) |
| **Patient Monitors** | 5 | Mindray ePM 12M, Philips IntelliVue MX40 / MP50, BeneVision N15, Mindray VS-900 | `CRITICAL_CARE` / `STANDARD` |
| **Infusion Pumps** | 5 | B. Braun Infusomat Space / Compact, Alaris GH Plus / CC Plus, Perfusor Space | `STANDARD` |
| **X-Ray Units** | 5 | GE Optima XR220amx, OEC One C-Arm Fluoroscopy, Shimadzu MobileDaRt, Discovery XR656 | `CRITICAL_CARE` / `HIGH` / `STANDARD` |

### Hospital Wards & Service Areas
1. **Intensive Care Unit (ICU)** — Critical Care (Block A, Level 2, Wing North)
2. **Emergency Department (ER)** — Emergency Medicine (Block A, Ground Floor, East)
3. **Radiology & Imaging (RAD)** — Imaging (Block B, Ground Floor, West)
4. **Operating Theatre (THEATRE)** — Surgical Services (Block C, Level 1, Suite 3)
5. **General Inpatient Ward (GEN)** — Inpatient Services (Block D, Level 1)
6. **Biomedical Engineering Workshop** — Central calibration bench, spare-parts store, and triage desk

---

## 3. How Everything Connects (3-Tier Architecture)

HBMS separates user interfaces, business logic, and data storage into three clean tiers:

```text
+-------------------------------------------------------------------------+
|                        TIER 1 — PRESENTATION                            |
|                                                                         |
|  [Ward PC Alert Client]     [VB.NET Desktop GUI]     [Executive Portal] |
|  Java AlertSender           6-Tab WinForms Console   Multi-Frame HTML   |
|  (TCP Port 5055)            (HBMS.Desktop.exe)       (HTTP Port 8080)   |
+------------+-------------------------+------------------------^---------+
             | JSON Alert Frames       | Service Calls          | Live JSON/JS
             v                         v                        | Snapshots
+-------------------------------------------------------------------------+
|                   TIER 2 — APPLICATION & BUSINESS LOGIC                 |
|                                                                         |
|  • AlertReceiver.java    — Multi-threaded TCP server & live broadcast   |
|  • alerts.jsonl          — Durable append-only JSON Lines inbox         |
|  • AlertInboxImporter.vb — Idempotent alert-to-breakdown DB importer    |
|  • PriorityQueueService  — Binary max-heap clinical triage queue        |
|  • HbmsService.vb        — Auth, workflows, 4-hr SLA escalation, costs  |
|  • modSLAEscalation.bas  — Native MS Access VBA escalation macros       |
+--------------------------------------+----------------------------------+
                                       | Parameterized SQL (OleDb)
                                       v
+-------------------------------------------------------------------------+
|                     TIER 3 — DATA PERSISTENCE                           |
|                                                                         |
|  • Microsoft Access Database (HBMS.accdb / HBMS.mdb via ACE / Jet)      |
|  • 11 Core 3NF Tables + 3 Operational Support Tables + 6 Saved Views    |
|  • Cross-Platform SQLite Verification Mirror (database/HBMS.sqlite)     |
+-------------------------------------------------------------------------+
```

**End-to-End Flow in Plain English:**
1. A nurse in ICU experiences a ventilator failure and triggers a ward alert (via the Java TCP client).
2. The Java Workshop Server (`AlertReceiver` on port `5055`) validates the alert, writes it durably to `HBMS/integration/inbox/alerts.jsonl`, broadcasts it live to any connected workshop monitor, and replies `RECEIVED`.
3. In the Biomedical Workshop, the engineer clicks **Import ward alerts** inside `HBMS.Desktop.exe`. HBMS creates a `CRITICAL` breakdown in Microsoft Access, sets a strict **4-hour response deadline**, and places it at **Rank #1** in the priority queue.
4. If 4 hours pass with no recorded response on any critical-care device, both the desktop 60-second monitor and the Access VBA macro (`AutoEscalateCriticalBreakdowns`) automatically log an escalation in `EscalationLogs` and display a critical warning dialog.
5. The engineer records response, assigns a technician, logs diagnosis, deducts spare parts (updating inventory transactionally), records itemized repair costs, verifies safety, and closes the job—returning the asset to `OPERATIONAL`.
6. Clicking **Publish portal data** updates `uptime.json`, `uptime.js`, and `live-snapshot.json` so hospital executives immediately see updated department availability in the HTML Executive Portal.

---

## 4. Complete System Components

### 4.1 Systems Analysis & Design Diagrams
All system modeling documents live in [`docs/analysis/`](./docs/analysis/) and render visually in VS Code (`Ctrl + Shift + V`) or directly on GitHub:
- **[Software Requirements Specification (`docs/analysis/SRS.md`)](./docs/analysis/SRS.md):** Problem scope, user roles, functional requirements (`FR-01`–`FR-13`), non-functional requirements (`NFR-01`–`NFR-06`), Mermaid use-case diagram, detailed use cases, and traceability table.
- **[System Context Diagram (`docs/analysis/CONTEXT_DIAGRAM.md`)](./docs/analysis/CONTEXT_DIAGRAM.md):** Level-0 DFD showing external entities and every inbound/outbound information flow.
- **[Data Flow Diagram Level-1 (`docs/analysis/DFD_LEVEL_1.md`)](./docs/analysis/DFD_LEVEL_1.md):** Six functional processes (`1.0`–`6.0`) and five relational data stores (`D1`–`D5`).
- **[3-Tier Deployment Architecture (`docs/analysis/ARCHITECTURE_3TIER.md`)](./docs/analysis/ARCHITECTURE_3TIER.md):** Layered software architecture, hospital VLAN network topology (`VLAN 10`, `20`, `30`), and port allocations.
- **[Team Design Blueprint (`docs/GROUP4_HBMS_TEAM_DESIGN_BLUEPRINT.md`)](./docs/GROUP4_HBMS_TEAM_DESIGN_BLUEPRINT.md)** and standalone technical guides in [`HBMS/docs/`](./HBMS/docs/).

### 4.2 Relational Database & 4-Hour Escalation Macros
Designed in **Third Normal Form (3NF)** with full primary/foreign key referential integrity:
- **Design Docs:** [Normalization Analysis (1NF to 3NF)](./database/normalization_analysis.md), [Crow's Foot ERD](./database/erd.md), [Data Dictionary](./database/data_dictionary.md), [SQL Queries](./database/queries.sql), [Synthetic Dataset](./database/synthetic_dataset.sql).
- **11 Core Relational Entities:** `Wards`, `Users`, `Vendors`, `VendorSLAs`, `Assets`, `Breakdowns` (`BreakdownLogs`), `MaintenanceJobs`, `SpareParts`, `JobSpareParts`, `RepairCosts`, `EscalationLogs`.
- **3 Operational Support Tables (in `HBMS/database/schema.sql`):** `AuditLogs` (action history), `ImportedAlerts` (duplicate prevention for Java TCP alerts), and `NotificationLogs`.
- **Automated Access Bootstrapper ([`HBMS/database/Create-HBMSDatabase.ps1`](./HBMS/database/Create-HBMSDatabase.ps1)):** Creates native `HBMS.accdb` (64-bit ACE OLEDB 12.0) or automatically falls back to `HBMS.mdb` (built-in Windows 32-bit Jet OLEDB 4.0), seeds all records, and installs **6 pre-compiled Access SQL Views**:
  1. `qry_ActiveBreakdowns` — Open breakdown queue with ward and equipment details
  2. `qry_OverdueCriticalCareBreakdowns` — Unacknowledged critical-care faults past the 4-hour response window
  3. `qry_DepartmentUptime` — Department-level operational vs. unavailable asset counts
  4. `qry_JobCostSummary` — Composite maintenance expenditure per work order
  5. `qry_VendorSLACompliance` — Vendor response SLA compliance vs. breaches
  6. `qry_PriorityQueueOrder` — Clinical urgency ranking (`CRITICAL -> HIGH -> MEDIUM -> LOW`, then oldest first)
- **Native Microsoft Access VBA Escalation Macros:**
  - [`HBMS/database/macros/modSLAEscalation.bas`](./HBMS/database/macros/modSLAEscalation.bas) & [`database/macros/modSLAEscalation.bas`](./database/macros/modSLAEscalation.bas)
  - Provides `AutoEscalateCriticalBreakdowns()` (4-hour critical-care escalation with duplicate prevention and executive alert popup), `CheckLowStockSpareParts()`, and `CalculateJobTotalCost(lngJobID)`.
  - Step-by-step Access import and `AutoExec` binding instructions are in [`HBMS/database/macros/ACCESS_MACROS_GUIDE.md`](./HBMS/database/macros/ACCESS_MACROS_GUIDE.md).
- **Cross-Platform SQLite Mirror ([`database/Create-HBMSSqlite.py`](./database/Create-HBMSSqlite.py) & [`database/verify_database.py`](./database/verify_database.py)):** Generates `database/HBMS.sqlite` and verifies foreign keys and all 6 analytical checks on Linux, macOS, and Windows.

### 4.3 Visual Basic .NET Biomedical Engineer Desktop App
Located in [`HBMS/desktop/`](./HBMS/desktop/) (`HBMS.Desktop.sln`), targeting **.NET 8** with automatic **.NET Framework 4.8 (`vbc.exe`)** fallback on Windows:
- **Authentication ([`LoginForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/LoginForm.vb), [`PasswordHasher.vb`](./HBMS/desktop/HBMS.Desktop/Services/PasswordHasher.vb)):** Salted PBKDF2-SHA256 (150,000 iterations) with constant-time comparison.
- **6-Tab Operations Console ([`MainForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/MainForm.vb)):**
  1. **Breakdown queue** — Priority-ranked active queue (`PriorityRank`) with toolbar actions: *Log breakdown*, *Manage registers*, *Record response*, *Assign engineer*, *Update maintenance*, *Import ward alerts*, *Publish portal data*, *Refresh*.
  2. **Equipment assets** — Full 20-unit biomedical inventory showing ward, criticality, and live operational status.
  3. **Spare parts** — Live inventory table with *Record part usage* (transactional deduction) and *Record repair cost*.
  4. **Repair costs** — Itemized repair expenditure ledger with live total `KES` expenditure in the status bar.
  5. **SLA escalations** — Escalation history table with automatic 60-second background timer and on-demand **Run 4-hour escalation check** button.
  6. **Department uptime** — Live departmental availability percentages computed directly from the database.
- **Interactive Forms & Custom Dialogs:**
  - [`BreakdownForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/BreakdownForm.vb) — Report new equipment faults with input validation.
  - [`ReferenceDataForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/ReferenceDataForm.vb) — 6-tab master register editor (*Equipment assets*, *Wards*, *Vendors*, *Vendor SLAs*, *Spare parts*, *Staff accounts*).
  - [`MaintenanceUpdateForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/MaintenanceUpdateForm.vb) — Progress work orders (`InProgress -> Repaired -> Verified -> Closed`) with mandatory verification notes before closure.
  - [`SparePartUsageForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/SparePartUsageForm.vb) & [`RepairCostForm.vb`](./HBMS/desktop/HBMS.Desktop/Forms/RepairCostForm.vb) — Consume spare parts safely (blocks over-allocation) and itemize repair costs.
  - [`ConfirmDialog.vb`](./HBMS/desktop/HBMS.Desktop/Forms/ConfirmDialog.vb) — Custom modal dialog for confirmations and critical-care 4-hour SLA escalation alerts.
- **Data Structures & Services:** [`Models.vb`](./HBMS/desktop/HBMS.Desktop/Domain/Models.vb) (`EquipmentRecord`, `BreakdownQueueRecord`, `BreakdownItem`, `Severity`, `BreakdownStatus`), [`PriorityQueueService.vb`](./HBMS/desktop/HBMS.Desktop/Services/PriorityQueueService.vb) (binary max-heap), [`HbmsService.vb`](./HBMS/desktop/HBMS.Desktop/Services/HbmsService.vb), [`Db.vb`](./HBMS/desktop/HBMS.Desktop/Data/Db.vb) (parameterized OleDb), and [`AlertInboxImporter.vb`](./HBMS/desktop/HBMS.Desktop/Services/AlertInboxImporter.vb).
- **Cross-Platform CLI & Automated Tests:** [`HBMS.Cli`](./HBMS/desktop/HBMS.Cli/Program.vb) (6-step console workflow simulation) and [`HBMS.Tests`](./HBMS/tests/desktop/HBMS.Tests/TestRunner.vb) (10 automated VB.NET unit tests).

### 4.4 HTML Executive Web Portal
Located in [`HBMS/portal/`](./HBMS/portal/) — a clean, read-only executive dashboard built with classic HTML 4.01 frames, CSS styling, JavaScript live data loading, and an interactive hospital floor plan:
- **Frameset Layout:** [`index.html`](./HBMS/portal/index.html) loads [`header.html`](./HBMS/portal/header.html) (top banner), [`navigation.html`](./HBMS/portal/navigation.html) (left menu), and [`overview.html`](./HBMS/portal/overview.html) (main content frame), with a `<noframes>` fallback.
- **Six Executive Views:**
  1. **Overview (`overview.html`):** KPI cards (Registered Assets, Operational Assets, Department Uptime %, Open Breakdowns), visual department availability bars, and operational priorities.
  2. **Department Uptime (`uptime.html`):** Tabular availability breakdown with color-coded badges (`>= 90%` green, `< 90%` amber).
  3. **Ward Directory & Map (`wards.html` + `images/ward-map.svg`):** Interactive HTML `<map name="hospital-map">` / `<area>` floor plan with responsive coordinate scaling linking ICU, Emergency, Radiology, Operating Theatre, General Ward, and Biomedical Workshop directly to their sections in `equipment.html`.
  4. **Equipment Register (`equipment.html`):** Service area cards plus the full 20-unit biomedical asset table with criticality and status badges.
  5. **SLA Performance (`sla.html`):** Response vs. resolution definitions, 4-hour critical-care escalation rule, and the 5-vendor Contracted Vendor SLA Matrix.
  6. **Maintenance Activity (`maintenance.html`):** 4-stage repair lifecycle timeline and Work Order & Repair Cost Ledger (`KES 91,125.00`, `KES 15,375.00`, `KES 2,250.00`).
- **Offline & HTTP Compatibility:** [`dashboard.js`](./HBMS/portal/js/dashboard.js) fetches `data/uptime.json` over HTTP and falls back automatically to `data/uptime.js` (`window.HBMS_UPTIME_DATA`) when opened directly via `file://`.

### 4.5 Java TCP Ward Alert Server, Broadcast Hub & Client
Located in [`HBMS/java/`](./HBMS/java/) — pure zero-dependency **Java 17+** socket networking:
- **[`AlertReceiver.java`](./HBMS/java/src/main/java/org/hbms/alerts/AlertReceiver.java):** Multi-threaded `ServerSocket` listening on TCP port `5055` (`8192`-byte frame limit). Validates incoming JSON alerts, writes durably to `HBMS/integration/inbox/alerts.jsonl` (`FileChannel.force(true)`), broadcasts accepted alerts immediately to all subscribed workshop monitors, and replies `{"messageId":"...","status":"RECEIVED"}` (or `{"status":"REJECTED","reason":"..."}`).
- **[`AlertSender.java`](./HBMS/java/src/main/java/org/hbms/alerts/AlertSender.java):** Ward PC TCP client that packages and transmits urgent breakdown JSON packets and verifies `RECEIVED` acknowledgement.
- **[`AlertApplication.java`](./HBMS/java/src/main/java/org/hbms/alerts/AlertApplication.java):** Unified CLI supporting three modes:
  - `--server` — Start the Biomedical Workshop TCP server
  - `--listen` — Connect as a live Workshop Broadcast Monitor (`SUBSCRIBE`)
  - `--send` — Send an urgent breakdown alert from a Ward PC
- **[`AlertMessage.java`](./HBMS/java/src/main/java/org/hbms/alerts/AlertMessage.java):** Validates UUID `messageId`, `assetCode`, `ward`, `severity` (`CRITICAL|HIGH|MEDIUM|LOW`), ISO-8601 `reportedAt`, and `description`, with built-in JSON serialization/parsing.
- **Protocol Docs:** [`HBMS/integration/ALERT_PROTOCOL.md`](./HBMS/integration/ALERT_PROTOCOL.md) & [`HBMS/integration/INBOX_CONTRACT.md`](./HBMS/integration/INBOX_CONTRACT.md).

---

## 5. Core Business Rules & Calculations (Explained Simply)

1. **4-Hour Critical-Care SLA Response Rule:**
   When a breakdown is logged for `CRITICAL_CARE` equipment (such as ICU ventilators or monitors):
   $$\text{ResponseDeadline} = \text{ReportedAt} + \min(\text{VendorSLA.ResponseHours},\ 4.0\text{ Hours})$$
   If `ResponseAt` is still empty after `ResponseDeadline` passes (and status is not `Closed` or `Cancelled`), HBMS logs one non-duplicate escalation entry in `EscalationLogs` and alerts the workshop console.

2. **Clinical Priority Queue Ordering (Binary Max-Heap):**
   Active breakdowns are always ordered strictly by clinical severity first, then oldest report first (FIFO) within the same severity:
   $$\text{CRITICAL (4)} > \text{HIGH (3)} > \text{MEDIUM (2)} > \text{LOW (1)} \quad \xrightarrow{\text{tie-break}} \quad \text{Earliest ReportedAt}$$

3. **Composite Maintenance Repair Cost:**
   $$\text{Total Job Cost} = (\text{Labor Hours} \times \text{Hourly Rate}) + \sum (\text{Part Qty Used} \times \text{Unit Cost at Use}) + \text{External Vendor Fees}$$

4. **Department Equipment Availability Snapshot:**
   $$\text{Department Availability (\%)} = \left( \frac{\text{Operational Registered Assets}}{\text{Total Registered Assets}} \right) \times 100$$

5. **Password Security:**
   All user passwords are stored as salted `PBKDF2$150000$<base64-salt>$<base64-hash>` (PBKDF2-HMAC-SHA256, 150,000 iterations) and checked using constant-time byte comparison.

---

## 6. How to Run Everything on Windows 10 / 11

### Prerequisites on Windows
- **VB.NET Desktop & MS Access Database:** Works out-of-the-box on Windows 10/11!
  - [`build-desktop.ps1`](./HBMS/scripts/build-desktop.ps1) uses **.NET 8 SDK** if installed, or automatically compiles with Windows' built-in **.NET Framework 4.8 (`vbc.exe`)**.
  - [`Create-HBMSDatabase.ps1`](./HBMS/database/Create-HBMSDatabase.ps1) uses **ACE OLEDB 12.0** (`.accdb`) if installed, or automatically falls back to Windows' built-in 32-bit **Jet OLEDB 4.0** (`.mdb`).
- **Java 17+ (for live TCP Alert Server & Client):**
  ```powershell
  winget install EclipseAdoptium.Temurin.17.JDK
  ```
- **Python 3 (for SQLite database checks in `Run-All-Tests.bat`):**
  ```powershell
  winget install Python.Python.3.12
  ```

### Step 1 — Create or Refresh the Microsoft Access Database & Saved Views
Open PowerShell in the repository root and run:
```powershell
powershell -ExecutionPolicy Bypass -File .\HBMS\database\Create-HBMSDatabase.ps1 -Force
```
- Open `HBMS\database\HBMS.accdb` (or `HBMS\database\HBMS.mdb`) in **Microsoft Access** to inspect all 14 tables, **Database Tools -> Relationships**, and the 6 saved SQL queries.
- To run the native VBA escalation macro inside Access: press **`Alt + F11`** -> **File -> Import File...** -> select `HBMS\database\macros\modSLAEscalation.bas` -> run `AutoEscalateCriticalBreakdowns()`.

### Step 2 — Build & Launch the 6-Tab VB.NET Desktop App + Executive Portal
```powershell
powershell -ExecutionPolicy Bypass -File .\HBMS\scripts\build-desktop.ps1
```
Then **double-click [`Launch-HBMS.bat`](./Launch-HBMS.bat)**:
- **Default Login:** Username **`admin`** | Password **`ChangeMe123!`**
- Launches both **`HBMS.Desktop.exe`** (6 interactive tabs) and the **Executive Web Portal** (`HBMS\portal\index.html`) in your browser.

### Step 3 — Run Live Java TCP Ward Alerts & Import into Desktop
1. Double-click **[`Start-Alert-Server.bat`](./Start-Alert-Server.bat)** to start the Workshop TCP Server on port `5055`.
2. *(Optional)* In a PowerShell window, watch live broadcasts in real time:
   ```powershell
   cd HBMS\java\src\main\java
   java org/hbms/alerts/AlertApplication.java --listen --host 127.0.0.1 --port 5055
   ```
3. Double-click **[`Simulate-Ward-Alert.bat`](./Simulate-Ward-Alert.bat)** to send a live `CRITICAL` ICU Ventilator alert (`ASSET-VENT-001`).
4. In **`HBMS.Desktop.exe`**, click **Import ward alerts** -> watch the alert appear in the **Breakdown queue**, then click **Publish portal data** and refresh your browser (`F5`) to see live changes in the portal.

### Step 4 — Run All 7 Automated Windows Verification Suites
Double-click **[`Run-All-Tests.bat`](./Run-All-Tests.bat)** (or run `.\run-all-qa-checks.ps1` in PowerShell). This verifies:
1. Web Portal HTML/CSS/JS/JSON integrity
2. Web Portal live HTTP/DOM tests (`8/8`)
3. Java validation & live TCP broadcast smoke test (`13/13`)
4. Relational SQLite database schema & analytical queries (`6/6`)
5. VB.NET automated unit tests (`10/10`)
6. VB.NET end-to-end CLI simulation (`6/6`)
7. Live MS Access OleDb + `HbmsService` end-to-end integration test (`Run-AccessIntegrationTest.ps1`)

For a full screen-by-screen UI walkthrough, see [`docs/USER_QA_END_TO_END_TESTING_GUIDE.md`](./docs/USER_QA_END_TO_END_TESTING_GUIDE.md).

---

## 7. How to Run Everything on Linux / macOS

### Prerequisites on Linux / macOS
- **Java 17+**, **Node.js 18+**, **Python 3**, and **.NET 8 SDK** (for VB.NET builds, unit tests, and CLI simulation).

### Step 1 — Run All 6 Automated Verification Suites in One Command
```bash
./run-all-qa-checks.sh
```

### Step 2 — Launch the Executive Web Portal Locally
```bash
bash HBMS/scripts/run-portal-server.sh 8080
```
Open **`http://127.0.0.1:8080/index.html`** in your browser to explore all 6 executive views and the interactive hospital ward map.

### Step 3 — Run the Live Java TCP Server, Workshop Broadcast Monitor & Ward Sender
Open 3 terminal tabs in the repository root:
```bash
# Terminal 1 — Start Workshop TCP Server on port 5055
bash HBMS/scripts/run-java-server.sh

# Terminal 2 — Connect Live Workshop Broadcast Monitor
cd HBMS/java/src/main/java
java org/hbms/alerts/AlertApplication.java --listen --host 127.0.0.1 --port 5055

# Terminal 3 — Send Urgent ICU Ventilator Breakdown Alert
bash HBMS/scripts/run-java-sample-alert.sh

# Inspect durable JSONL inbox
cat HBMS/integration/inbox/alerts.jsonl
```

### Step 4 — Run Individual Subsystems Directly
```bash
# Rebuild and verify the cross-platform SQLite database (6/6 checks)
python3 database/Create-HBMSSqlite.py && python3 database/verify_database.py

# Run VB.NET automated unit tests (10/10) & 6-step CLI simulation
bash HBMS/tests/run-desktop-tests.sh
bash HBMS/scripts/run-desktop-simulation.sh

# Run Java validation & live TCP socket broadcast test (13/13)
bash HBMS/tests/run-java-smoke.sh

# Run Executive Portal syntax check & live HTTP/DOM tests (8/8)
bash HBMS/scripts/verify-portal.sh
bash HBMS/tests/run-portal-tests.sh
```

---

## 8. What Runs on Linux vs. Windows

| Component | Linux / macOS | Windows 10 / 11 |
| :--- | :--- | :--- |
| **HTML Executive Portal (all 6 pages + ward map)** | Full Browser GUI (`run-portal-server.sh 8080`) | Full Browser GUI (`Launch-HBMS.bat` or `index.html`) |
| **Java TCP Alert Server, Broadcast Monitor & Ward Client** | Full Live TCP Server, Listener & Sender | Full Live TCP Server, Listener & Sender (`Start-Alert-Server.bat`, `Simulate-Ward-Alert.bat`) |
| **VB.NET Core Logic, Priority Queue & Unit Tests** | Full CLI Simulation (`HBMS.Cli`) + 10 Unit Tests (`HBMS.Tests`) + Solution Compile | All of Linux **PLUS** Full 6-Tab Windows Forms Desktop GUI (`HBMS.Desktop.exe`) |
| **Relational Database & 4-Hour Escalation Macros** | Full SQLite Mirror (`HBMS.sqlite`) + 6 Analytical Queries + VBA Source | All of Linux **PLUS** Native Microsoft Access GUI (`HBMS.mdb`/`HBMS.accdb`), 6 Saved Queries, Relationships & Live VBA Macro Execution |
| **Systems Analysis & Architecture Diagrams** | Rendered Mermaid Diagrams in VS Code / GitHub | Rendered Mermaid Diagrams in VS Code / GitHub |

---

## 9. Working Prototype Screenshots

### Windows 11 Live Desktop GUI & Executive Portal (`Pics/`)
Captured during end-to-end execution on Windows 11:
- **[`Pics/Screenshot 2026-12-11 233042.png`](./Pics/Screenshot%202026-12-11%20233042.png)** — `HBMS.Desktop.exe` Login Window (`LoginForm`)
- **[`Pics/Screenshot 2026-12-11 233134.png`](./Pics/Screenshot%202026-12-11%20233134.png)** — 6-Tab Operations Console (`MainForm`) displaying priority-ranked breakdowns and live **Critical Care 4-Hour SLA Escalation** modal (`ConfirmDialog`)
- **[`Pics/Screenshot 2026-12-11 233146.png`](./Pics/Screenshot%202026-12-11%20233146.png) – [`233403.png`](./Pics/Screenshot%202026-12-11%20233403.png)** — Logging breakdowns, recording response (`ConfirmDialog`), assigning engineer, updating maintenance (`MaintenanceUpdateForm`), spare parts, repair costs, SLA escalations, and publishing live portal data
- **[`Pics/Screenshot 2026-12-11 233516.png`](./Pics/Screenshot%202026-12-11%20233516.png) – [`233630.png`](./Pics/Screenshot%202026-12-11%20233630.png)** — Live updated Executive Web Portal views in Microsoft Edge

### Linux Live Executive Portal & Java TCP Broadcast Evidence (`HBMS/evidence/`)
Indexed in [`HBMS/evidence/README.md`](./HBMS/evidence/README.md):
- [`01-portal-overview.png`](./HBMS/evidence/01-portal-overview.png) — Executive Overview KPIs & Department Availability Bars
- [`02-portal-department-uptime.png`](./HBMS/evidence/02-portal-department-uptime.png) — Department Equipment Availability Table
- [`03-portal-ward-map.png`](./HBMS/evidence/03-portal-ward-map.png) — Interactive Hospital Ward Floor Plan (`<map>`/`<area>`)
- [`04-portal-equipment-register.png`](./HBMS/evidence/04-portal-equipment-register.png) — Registered Biomedical Assets Table (20 Units)
- [`05-portal-sla-performance.png`](./HBMS/evidence/05-portal-sla-performance.png) — Contracted Vendor SLA Matrix & 4-Hour Escalation Policy
- [`06-portal-maintenance-activity.png`](./HBMS/evidence/06-portal-maintenance-activity.png) — Engineering Workflow & Repair Cost Ledger
- [`07-java-workshop-broadcast-listener.png`](./HBMS/evidence/07-java-workshop-broadcast-listener.png) — Live Java Workshop Broadcast Monitor (`--listen`)
- [`08-java-ward-alert-sender-inbox.png`](./HBMS/evidence/08-java-ward-alert-sender-inbox.png) — Live Java Ward Alert Sender (`RECEIVED` ACK) & `alerts.jsonl` Durable Inbox

---

## 10. Complete Repository Structure

```text
├── README.md                         # Master project documentation & run guide (this file)
├── Launch-HBMS.bat                   # Windows one-click launcher (Access + Desktop GUI + Portal)
├── Start-Alert-Server.bat            # Windows launcher for Java TCP Workshop Server (Port 5055)
├── Simulate-Ward-Alert.bat           # Windows launcher to send a live ICU ward alert
├── Run-All-Tests.bat                 # Windows launcher for all 7 automated verification suites
├── run-all-qa-checks.sh              # Linux/macOS unified 6-suite verification runner
├── run-all-qa-checks.ps1             # Windows unified 7-suite verification runner
│
├── docs/                             # Systems analysis, architecture & testing documentation
│   ├── analysis/
│   │   ├── SRS.md                    # Software Requirements Specification & Use Cases
│   │   ├── CONTEXT_DIAGRAM.md        # Level-0 System Context Diagram
│   │   ├── DFD_LEVEL_1.md            # Data Flow Diagram Level-1 (Processes 1.0–6.0)
│   │   └── ARCHITECTURE_3TIER.md     # 3-Tier Logical & Hospital VLAN Deployment Architecture
│   ├── GROUP4_HBMS_TEAM_DESIGN_BLUEPRINT.md
│   ├── GROUP4_FINAL_SUBMISSION_REPORT.md
│   └── USER_QA_END_TO_END_TESTING_GUIDE.md
│
├── database/                         # 3NF schema, ERD, queries, VBA macros & SQLite mirror
│   ├── schema.sql                    # 11-table relational schema DDL
│   ├── data_dictionary.md            # Complete table & column specifications
│   ├── normalization_analysis.md     # 1NF to 3NF formal normalization study
│   ├── erd.md                        # Crow's Foot Entity-Relationship Diagram
│   ├── queries.sql                   # 6 analytical Access SQL queries
│   ├── synthetic_dataset.sql         # Seed dataset (20 assets, 5 wards, 5 vendors, 5 SLAs)
│   ├── macros/modSLAEscalation.bas   # MS Access VBA 4-hour escalation & low-stock macros
│   ├── Create-HBMSSqlite.py          # Cross-platform SQLite database generator
│   ├── HBMS.sqlite                   # Pre-built cross-platform SQLite database
│   ├── verify_database.py            # Automated 6-check database verifier
│   └── README.md                     # Database engineering guide
│
├── Pics/                             # Windows 11 live Desktop GUI & Edge Portal screenshots
│
└── HBMS/                             # Standalone runnable multi-tier application package
    ├── README.md                     # Standalone package guide
    ├── PROJECT_MANIFEST.txt          # Complete index of files inside HBMS/
    ├── config/                       # Example configuration template
    ├── database/                     # Access DDL, Create-HBMSDatabase.ps1, HBMS.mdb & VBA macros
    ├── desktop/
    │   ├── HBMS.Desktop/             # VB.NET 6-tab WinForms app (.sln, Forms, Services, Data, Domain)
    │   └── HBMS.Cli/                 # Cross-platform VB.NET CLI simulation runner
    ├── java/                         # Pure Java 17+ TCP Alert Server, Broadcast Hub, Sender & JUnit tests
    ├── portal/                       # Multi-frame HTML portal, CSS, JS, SVG ward map & JSON/JS snapshots
    ├── integration/                  # TCP alert wire protocol & durable JSONL inbox contract
    ├── evidence/                     # Linux live portal & Java TCP broadcast screenshots (01–08)
    ├── docs/                         # System design, workflows, operations, user guide & diagrams
    ├── scripts/                      # Build, HTTP/Java server, simulation & verification scripts
    └── tests/                        # VB.NET unit tests, Access OleDb integration, Java & Portal tests
```

---

## 11. Troubleshooting & Common Questions

- **Portal shows `Loading...` when opened directly via `file://`:**
  Make sure `HBMS/portal/data/uptime.js` exists (it is bundled automatically and updated by **Publish portal data**), or serve the portal via `bash HBMS/scripts/run-portal-server.sh 8080` and open `http://127.0.0.1:8080/index.html`.
- **Windows doesn't have Microsoft Access Database Engine (ACE OLEDB 12.0) installed:**
  No extra install is required—`Create-HBMSDatabase.ps1` and `Db.vb` automatically fall back to Windows' built-in 32-bit `Microsoft.Jet.OLEDB.4.0` provider using `HBMS\database\HBMS.mdb`.
- **Windows doesn't have .NET 8 SDK installed:**
  `HBMS\scripts\build-desktop.ps1` automatically compiles `HBMS.Desktop.exe`, `HBMS.Cli.exe`, and `HBMS.Tests.exe` using Windows' built-in .NET Framework 4.8 `vbc.exe` compiler.
- **Java alert client reports `Connection refused` on port `5055`:**
  Start the workshop server first (`Start-Alert-Server.bat` on Windows or `bash HBMS/scripts/run-java-server.sh` on Linux). Note that port `5055` speaks raw TCP JSON lines, not HTTP—use `--listen` or `--send` in a terminal rather than a web browser.
- **Default login credentials:**
  Username: **`admin`** | Password: **`ChangeMe123!`** (synthetic local demo credentials—change before any shared use).
