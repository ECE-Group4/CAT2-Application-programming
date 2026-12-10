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
