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
