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
