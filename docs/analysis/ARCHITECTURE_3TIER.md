# 3-Tier Client/Server Deployment Architecture Design
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** Group 4 — County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Document Version:** 1.0  
**Tracking Issue:** [Issue #4: [TASK-1.4] 3-Tier Client/Server Deployment Architecture Design](https://github.com/ECE-Group4/CAT2-Application-programming/issues/4)

---

## 1. Architectural Overview

The **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)** is engineered upon a classical, highly decoupled **3-Tier Client/Server Architecture**. This design separates presentation, business logic, and relational data persistence into autonomous layers to maximize maintainability, fault tolerance, data security, and operational responsiveness across hospital departments.

```mermaid
graph TD
    %% Styling
    classDef clientTier fill:#1e3a8a,stroke:#3b82f6,stroke-width:2px,color:#ffffff,font-weight:bold;
    classDef appTier fill:#065f46,stroke:#10b981,stroke-width:2px,color:#ffffff,font-weight:bold;
    classDef dataTier fill:#4c1d95,stroke:#8b5cf6,stroke-width:2px,color:#ffffff,font-weight:bold;

    subgraph Tier1["Tier 1: Presentation Layer - Client Nodes"]
        C1["Ward Clinical Terminals<br/>• Java TCP Alert Client (AlertSender)<br/>• Ward Intake Forms<br/>(ICU, Theatre, Emergency, Wards)"]:::clientTier
        C2["Biomedical Workshop Terminals<br/>• VB.NET Desktop Application (HBMS.Desktop)<br/>• Engineer Dispatch & Priority Dashboard<br/>• Spare Parts, Costs & SLA Escalations"]:::clientTier
        C3["Executive Web Browser<br/>• HTML Multi-Frame Executive Portal<br/>• Interactive Ward Image Map (wards.html)<br/>• Department Uptime Metrics (uptime.html)"]:::clientTier
    end

    subgraph Tier2["Tier 2: Application & Business Logic Layer"]
        A1["Java TCP Socket Server Daemon<br/>• AlertReceiver.java (Port 5055)<br/>• Multi-threaded Client & Broadcast Pool<br/>• Durable JSONL Inbox (alerts.jsonl)"]:::appTier
        A2["VB.NET Business Logic Engine<br/>• PriorityQueueService (Binary Max-Heap)<br/>• HbmsService & AlertInboxImporter<br/>• Maintenance Job Costing & Snapshot Export"]:::appTier
        A3["Automated SLA Escalation Engine<br/>• Access VBA Macro (modSLAEscalation.bas)<br/>• Background Poller Timer (Every 60s)<br/>• Non-duplication 4-Hour Breach Detector"]:::appTier
    end

    subgraph Tier3["Tier 3: Relational Data Persistence Layer"]
        D1["Central Microsoft Access Relational Database<br/>(HBMS.accdb / HBMS.mdb)<br/>• 11 Core Normalized Tables in 3NF (+ Audit/Bridge)<br/>• 6 Pre-compiled Reporting Queries & Views<br/>• Primary/Foreign Key Referential Integrity"]:::dataTier
    end

    %% Network Connections
    C1 -- "TCP Socket Stream (Port 5055)<br/>JSON Alert / RECEIVED ACK" --> A1
    C2 -- "ADO.NET / OleDb Service Calls<br/>(Microsoft.ACE.OLEDB.12.0)" --> A2
    A2 -- "Publish uptime.json & live-snapshot.json<br/>(HTTP / Local Portal)" --> C3

    A1 -- "Durable alerts.jsonl -> AlertInboxImporter" --> A2
    A2 -- "Parameterized SQL CRUD Operations" --> D1
    A3 -- "Automated 4-Hour SLA Queries & EscalationLogs" --> D1
```

---

## 2. Layered Tier Specifications

### 2.1 Tier 1: Presentation Layer (User Interfaces)
The presentation layer decouples user interaction from business algorithms and database logic:
1. **Ward Terminal Client (`AlertSender.java` / `AlertApplication.java`):**
   - Deployed on clinical workstations across critical hospital wards (ICU, Operating Theatre, Emergency, Radiology, General Wards).
   - Transmits validated urgent JSON breakdown alert packets over TCP port `5055` to the biomedical engineering workshop server and waits for a durable `RECEIVED` acknowledgement.
2. **Biomedical Engineer Desktop Dashboard (`HBMS.Desktop` - VB.NET Windows Forms):**
   - Deployed on engineering workstations in the central Biomedical Workshop.
   - Hosts the operations console (`MainForm.vb`), authentication (`LoginForm.vb`), master register management (`ReferenceDataForm.vb`), breakdown intake (`BreakdownForm.vb`), maintenance progression (`MaintenanceUpdateForm.vb`), spare-part usage (`SparePartUsageForm.vb`), repair cost capture (`RepairCostForm.vb`), and live SLA escalation monitoring.
   - Utilizes custom modal dialogs (`ConfirmDialog.vb`) to enforce human factors safety and prevent operational mistakes.
3. **Executive Management Web Portal (`HBMS/portal/` - HTML/CSS/JS):**
   - Accessible via any standard web browser by hospital administrators.
   - Implements traditional multi-frame layouts (`<frameset>`, `<frame>`) with client-side interactive image maps (`wards.html`) detailing departmental availability, active SLA audits, and uptime percentages.

### 2.2 Tier 2: Application / Business Logic Layer
The business logic tier processes rules, computations, and workflows independently of storage and presentation:
1. **Multi-Threaded Java TCP Workshop Server (`AlertReceiver.java`):**
   - Listens continuously on dedicated TCP port `5055`.
   - Uses a concurrent `ExecutorService` worker pool to validate bounded newline-delimited JSON alert frames, durably append them to `integration/inbox/alerts.jsonl` (`FileChannel.force(true)`), broadcast urgent alerts in real time to subscribed workshop monitors (`--listen` / `SUBSCRIBE`), and return structured `RECEIVED` / `REJECTED` JSON acknowledgements.
2. **Clinical Priority Queue Dispatcher (`PriorityQueueService.vb`):**
   - In-memory binary max-heap data structure ranking work orders by clinical urgency:
     - Priority 1: Critical Care life-support devices (Ventilators, ICU Monitors).
     - Priority 2: High-severity emergency & critical diagnostic units.
     - Priority 3: Medium-severity general inpatient infusion pumps.
     - Priority 4: Routine low-severity diagnostic equipment (with FIFO tie-breaking on `ReportedAt`).
3. **Automated 4-Hour SLA Escalation Engine (`HbmsService.RunEscalations()` & `modSLAEscalation.bas`):**
   - Enforces the statutory response rule: for critical care assets, if $\text{ResponseAt IS NULL}$ and $\text{CurrentTime} > \text{ReportedAt} + 4\text{ Hours}$, the engine logs a formal non-duplicate breach into `EscalationLogs` and raises visual modal alerts on the engineer dashboard.
4. **Financial Costing Engine:**
   - Calculates composite job expenditure:
     $$\text{Job Cost} = \text{Labor Hours} \times \text{Hourly Rate} + \sum (\text{Part Qty} \times \text{Unit Cost}) + \text{Vendor Fees}$$

### 2.3 Tier 3: Data Persistence Layer (Database)
The persistence tier provides centralized, ACID-compliant relational data management:
1. **Microsoft Access Database (`HBMS.accdb` / `HBMS.mdb`):**
   - Hosted on a secured, high-availability local network file server in the biomedical workshop.
   - Comprises 11 core normalized relational tables in Third Normal Form (3NF), plus `AuditLogs`, `ImportedAlerts`, and `NotificationLogs`, along with 6 pre-compiled Access SQL queries/views.
   - Enforces Primary Key (PK) and Foreign Key (FK) referential integrity with cascade protection on critical audit tables.
2. **ADO.NET / OleDb Connection Management:**
   - Uses `Microsoft.ACE.OLEDB.12.0` (with automatic fallback to `Microsoft.Jet.OLEDB.4.0` for `.mdb`) with parameterized SQL commands to completely prevent SQL injection vulnerabilities.

---

## 3. Physical Hospital Deployment & Network Topology

```mermaid
graph LR
    subgraph VLAN10["VLAN 10: Clinical Wards Subnet (192.168.10.0/24)"]
        ICU["ICU Terminal<br/>192.168.10.11"]
        OT["Theatre Terminal<br/>192.168.10.12"]
        ED["Emergency Terminal<br/>192.168.10.13"]
        GW["General Ward Terminal<br/>192.168.10.14"]
    end

    subgraph CoreNet["Hospital Core Network Backbone"]
        SW["Core L3 Managed Switch<br/>Hospital Backbone (10 Gbps)"]
    end

    subgraph VLAN20["VLAN 20: Biomedical Workshop Subnet (192.168.20.0/24)"]
        SRV["Central Biomedical Server<br/>192.168.20.5<br/>• Java Socket Daemon (Port 5055)<br/>• MS Access File Share (SMB 445)<br/>• HBMS.accdb / HBMS.mdb Database"]
        ENG1["Biomedical Workstation 1<br/>192.168.20.10<br/>• HBMS.Desktop"]
        ENG2["Biomedical Workstation 2<br/>192.168.20.11<br/>• HBMS.Desktop"]
    end

    subgraph VLAN30["VLAN 30: Executive Administration Subnet (192.168.30.0/24)"]
        ADM["CEO / Medical Director Workstation<br/>192.168.30.15<br/>• HTML Executive Portal"]
    end

    ICU --> SW
    OT --> SW
    ED --> SW
    GW --> SW

    SW -- "TCP Port 5055 (JSON Alert Packets)" --> SRV
    SW -- "SMB / CIFS (Port 445)" --> SRV

    ENG1 --> SW
    ENG2 --> SW
    ADM --> SW
```

### 3.1 Network Port Allocation & Firewall Rules
| Protocol / Port | Source | Destination | Purpose | Security Policy |
|---|---|---|---|---|
| **TCP 5055** | Ward Terminals (VLAN 10) | Biomedical Server (192.168.20.5) | Urgent breakdown JSON alert packets & workshop broadcasts | Restricted to internal VLAN traffic. |
| **SMB / CIFS (TCP 445)** | Workshop Terminals (VLAN 20) | Central File Share (192.168.20.5) | Shared access to `HBMS.accdb` / `HBMS.mdb` | Windows Authenticated Share permissions; encrypted SMB. |
| **HTTP (TCP 80 / 8080)** | Administration (VLAN 30) | Web Server / Local Portal | Executive portal viewing (`index.html`) | Read-only administrative access. |

---

## 4. Architectural Non-Functional Qualities

1. **Decoupling & Modularity:** Changes to user interface forms do not alter relational table structures, and database schema migrations do not break the network socket communication protocol.
2. **Concurrency & Locking:** MS Access employs page-level/record-level locking; ADO.NET connection pooling minimizes lock contention by keeping connections open only during active query execution.
3. **Resilience & Fault Tolerance:** If the executive web portal or desktop application is closed, the Java socket listener continues operating as an independent daemon on the server. If the network experiences temporary interruption, ward clients report descriptive timeout errors without terminating unexpectedly.
4. **Academic Compliance:** The 3-tier architecture directly satisfies the ECE 2423 CAT 2 requirement for a structured deployment model connecting wards, the workshop, and management.
