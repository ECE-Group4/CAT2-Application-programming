# System Context Diagram (Level-0 DFD)
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Document Version:** 1.0  
**Tracking Issue:** [Issue #2: [TASK-1.2] System Context Diagram (Level-0 DFD) & Information Boundary Modeling](https://github.com/ECE-Group4/CAT2-Application-programming/issues/2)

---

## 1. System Boundary & Architectural Scope

The **System Context Diagram** (also designated as a Level-0 Data Flow Diagram) establishes the primary structural boundary of the **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)**. It models the system as a single central process interacting with external human and institutional entities.

### 1.1 Scope Delineation
- **Inside the System Boundary:** All internal automated processes, business logic engines, database transactions, priority queue algorithms, automated 4-hour SLA escalation monitoring, cost calculations, and network socket listeners.
- **Outside the System Boundary (External Terminators):** Clinical ward staff, biomedical workshop engineers, hospital executive management, and third-party medical equipment vendors.

---

## 2. Visual Context Diagram (Level-0 DFD)

```mermaid
graph TD
    %% Styling Definitions
    classDef entity fill:#1f2937,stroke:#3b82f6,stroke-width:2px,color:#ffffff,font-weight:bold;
    classDef system fill:#0f766e,stroke:#14b8a6,stroke-width:3px,color:#ffffff,font-weight:bold;

    %% External Entities
    W["Ward Personnel<br/>(Nurses / Clinical Officers)"]:::entity
    E["Biomedical Engineers<br/>(Workshop Technical Staff)"]:::entity
    A["Hospital Administration<br/>(Executive Management)"]:::entity
    V["External Equipment Vendors<br/>(Contracted Service Providers)"]:::entity

    %% Central System Process
    HBMS(("0.0<br/>Hospital Biomedical Equipment<br/>Maintenance & SLA System<br/>(HBMS Platform)")):::system

    %% Information Flows - Ward Personnel
    W -- "1. Equipment Breakdown Report<br/>2. Fault Symptoms & Location Code<br/>3. TCP Urgent Alert Packet" --> HBMS
    HBMS -- "1. Incident Reference Number (BRK-ID)<br/>2. Real-time Repair Status Updates<br/>3. TCP Alert Acknowledgment (ACK)" --> W

    %% Information Flows - Biomedical Engineers
    E -- "1. Diagnostic Findings & Labor Hours<br/>2. Spare Parts Requisitions<br/>3. Technical Closure Verification" --> HBMS
    HBMS -- "1. Priority Work Orders & Dispatches<br/>2. 4-Hour Critical Escalation Warnings<br/>3. Spare Parts Stock & Reorder Alerts" --> E

    %% Information Flows - Hospital Administration
    A -- "1. SLA Policy Definitions & Targets<br/>2. Maintenance Budget Parameters<br/>3. Executive Audit Queries" --> HBMS
    HBMS -- "1. Department Equipment Uptime %<br/>2. Vendor SLA Compliance Reports<br/>3. Total Maintenance Expenditure Logs" --> A

    %% Information Flows - External Vendors
    V -- "1. Vendor Response Timestamps<br/>2. Off-site Diagnostic Reports<br/>3. Specialized Service Invoices" --> HBMS
    HBMS -- "1. Dispatched Critical Care Work Orders<br/>2. 4-Hour SLA Breach Notices<br/>3. Contract Performance Audits" --> V
```

---
