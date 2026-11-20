# Software Requirements Specification (SRS)
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Document Version:** 1.0  
**Tracking Issue:** [Issue #1: [TASK-1.1] Software Requirements Specification (SRS) & Use Case Modeling](https://github.com/ECE-Group4/CAT2-Application-programming/issues/1)

---

## 1. Introduction

### 1.1 Purpose
This Software Requirements Specification (SRS) establishes the complete functional and non-functional requirements for the **Hospital Biomedical Equipment Maintenance & Service Level Agreement (SLA) Management System (HBMS)**. This document serves as the formal engineering baseline for system design, database implementation, desktop GUI construction, network communication, web portal visualization, and academic verification.

### 1.2 Problem Formulation & Context
County Referral Hospitals manage high volumes of life-critical biomedical assets across specialized clinical departments (e.g., Intensive Care Units, Operating Theatres, Emergency Departments, Radiology, and General Wards). Equipment downtime directly threatens patient survival, quality of care, and diagnostic throughput. Currently, healthcare facilities face several systemic operational bottlenecks:
1. **Unstructured Breakdown Logging:** Ward staff log equipment faults through informal phone calls or paper logbooks, causing communication delays and loss of incident accountability.
2. **Vendor SLA Breaches:** External medical equipment manufacturers and contracted maintenance service providers routinely exceed agreed response times with zero automated tracking or audit trails.
3. **Absence of Priority Triage:** Life-support systems (ventilators, ICU monitors) compete on an undifferentiated first-come, first-served basis with non-critical diagnostic units.
4. **Opaque Maintenance Costs & Inventory Leakage:** Spare parts consumption, engineering labor hours, and external contractor fees are untracked, preventing accurate equipment lifecycle cost accounting.

HBMS provides an integrated, multi-tier software prototype that bridges ward clinical staff, biomedical workshop engineers, hospital executives, and external vendors into an automated, accountable maintenance workflow.

### 1.3 Target Biomedical Equipment Categories
To satisfy the requirements of the ECE 2423 CAT 2 brief, the system explicitly models and manages four core clinical equipment categories:
1. **Ventilators:** Invasive and non-invasive mechanical life-support ventilators (e.g., Hamilton-C6, Draeger Evita V800, Puritan Bennett 980). *Criticality: Critical Care.*
2. **Patient Monitors:** Multi-parameter vital signs monitors tracking ECG, SpO2, NIBP, and invasive pressures (e.g., Mindray ePM 12M, Philips IntelliVue MX40). *Criticality: Critical Care / High.*
3. **Infusion Pumps:** Volumetric syringe and drip infusion pumps delivering continuous intravenous medication (e.g., Alaris GH Plus, B. Braun Infusomat Space). *Criticality: Medium.*
4. **X-Ray Units:** Mobile and stationary diagnostic radiography imaging systems (e.g., GE Optima XR220amx, Shimadzu MobileDaRt Evolution). *Criticality: High / Routine Diagnostic.*

---

## 2. Overall System Description

### 2.1 Product Perspective & System Context
HBMS operates as a three-tier client-server solution designed for a municipal or county referral hospital campus. It interfaces:
- **Presentation Layer:** Visual Basic .NET Desktop Client for Biomedical Workshop staff, Java CLI/GUI Alert Client for remote Ward Terminals, and an HTML/CSS Executive Portal for administrative oversight.
- **Application / Logic Layer:** In-memory clinical priority queues (`PriorityQueueService.vb`), automated 4-hour SLA escalation engine (`HbmsService.RunEscalations()` & `modSLAEscalation.bas`), cost computation formulas, and a multi-threaded Java TCP Socket Server (`AlertReceiver.java`) listening on port `5055`.
- **Data Persistence Layer:** Centralized Microsoft Access Relational Database (`HBMS.accdb`) maintaining normalized entity relations with referential integrity.

### 2.2 System Actors & User Roles
| Actor / User Role | Clinical / Operational Domain | System Permissions & Responsibilities |
|---|---|---|
| **Ward Personnel** (Nurses, Clinical Officers) | Clinical Wards (ICU, Theatre, Emergency, General Wards) | Submit breakdown reports, specify failure symptoms, dispatch urgent alerts via Java socket client, and track repair status. |
| **Biomedical Engineers** | Central Biomedical Engineering Workshop | Triage work orders via Priority Queue, inspect assets, record diagnostic findings, consume spare parts, log labor hours, and verify repair closure. |
| **Hospital Administrators** | Executive Administration & Quality Assurance | Audit vendor SLA compliance, analyze department-level equipment uptime/downtime percentages, and review maintenance expenditure reports. |
| **External Vendors** | Equipment Manufacturers & Contracted Technicians | Receive automated dispatch notices, acknowledge service requests, perform contractual repairs, and supply invoices. |
| **System Administrator** | IT & Biomedical Informatics | Maintain user credentials, role access levels, master ward data, and system lookup tables. |

---

## 3. Functional Requirements (FR)

The system satisfies the following functional requirements categorized by operational domain:

### 3.1 Asset & Ward Location Management
- **FR-01 (Asset Registration):** The system shall allow authorized biomedical staff to register new biomedical equipment assets, capturing `AssetCode` (unique), `EquipmentName`, `EquipmentCategory`, `Manufacturer`, `Model`, `SerialNumber` (unique), `Criticality` (Critical Care, General Care), `AssetStatus` (Operational, Malfunctioning, Under Repair, Decommissioned), and `DateCommissioned`.
- **FR-02 (Ward Mapping):** The system shall maintain hospital ward and department metadata (`WardID`, `WardName`, `DepartmentName`, `LocationDescription`, `IsActive`) and enforce referential mapping between assets and their assigned ward locations.

### 3.2 Vendor & SLA Contract Management
- **FR-03 (Vendor Master Register):** The system shall store contracted biomedical vendor profiles including `VendorID`, `VendorName`, `ContactPerson`, `Phone`, `Email`, and physical address.
- **FR-04 (SLA Configuration):** The system shall allow administrators to define Service Level Agreement terms (`VendorSLAs`) specifying maximum response time windows (`ResponseHours`) and maximum resolution targets (`ResolutionHours`) mapped to specific vendors and equipment categories.

### 3.3 Breakdown Reporting & Clinical Triage
- **FR-05 (Breakdown Intake):** The system shall allow ward staff and workshop intake officers to log equipment failure incidents, automatically generating a unique incident reference code (e.g., `BRK-2026-001`), capturing `AssetID`, `ReportedByUserID`, `ReportedAt` timestamp, `Severity` (Critical, High, Medium, Low), and symptom descriptions.
- **FR-06 (Clinical Priority Queuing):** The system shall organize incoming work orders into an in-memory priority queue structure prioritizing life-support assets (Ventilators and ICU Monitors) ahead of routine general equipment, applying Secondary FIFO ordering based on `ReportedAt`.

### 3.4 Automated 4-Hour SLA Escalation Engine
- **FR-07 (Automated 4-Hour Escalation):** For all breakdown incidents involving Critical Care equipment (Ventilators / ICU Monitors) or flagged with `Severity = 'Critical'`, the system shall automatically set:
