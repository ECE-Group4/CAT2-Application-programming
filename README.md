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
