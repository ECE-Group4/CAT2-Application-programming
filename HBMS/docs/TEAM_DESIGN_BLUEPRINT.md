# ECE 2423: Advanced Programming — Group 4
# Project Design, Architecture & Implementation Blueprint
## County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)

**Unit Code & Title:** ECE 2423 – Advanced Programming  
**Programme:** Bachelor of Technology in Electrical and Computer Engineering (Year IV, Semester I)  
**Academic Year:** 2026/2027  
**Institution:** Kirinyaga University — School of Pure and Applied Sciences  
**Department:** Department of Pure and Applied Sciences  
**Lecturer:** Dr. Stephen Kahara Wanjau, PhD  
**Group:** Group 4  
**Assigned Case Study:** County Referral Hospital Biomedical Equipment Maintenance & SLA System  
**Document Status:** Working Design Baseline & Team Reference — Version 1.0  
**CAT Submission Deadline:** Friday, 11 December 2026 (via email to `swanjau@kyu.ac.ke`)  
**Shared GitHub Repository:** [https://github.com/ECE-Group4/CAT2-](https://github.com/ECE-Group4/CAT2-)  

---

## Document Guide & Contents
1. [Executive Summary](#1-executive-summary)
2. [Assignment Requirements and Traceability Matrix](#2-assignment-requirements-and-traceability-matrix)
3. [Project Goals, Scope and Boundaries](#3-project-goals-scope-and-boundaries)
4. [Stakeholders, Actors and Main Use Cases](#4-stakeholders-actors-and-main-use-cases)
5. [System Requirements Specification (SRS)](#5-system-requirements-specification-srs)
6. [Proposed System Workflow & Breakdown Lifecycle](#6-proposed-system-workflow--breakdown-lifecycle)
7. [System Architecture and Data Flow (Context Diagram & DFD Level-1)](#7-system-architecture-and-data-flow)
8. [Database Design — Microsoft Access (1NF to 3NF)](#8-database-design--microsoft-access)
9. [Four-Hour Critical Response Escalation Engine](#9-four-hour-critical-response-escalation-engine)
10. [Visual Basic Desktop Application Design](#10-visual-basic-desktop-application-design)
11. [HTML Executive Dashboard Design](#11-html-executive-dashboard-design)
12. [Java TCP Client-Server Notification Prototype](#12-java-tcp-client-server-notification-prototype)
13. [Component Integration Plan](#13-component-integration-plan)
14. [Testing, Demonstration and Evidence Matrix](#14-testing-demonstration-and-evidence-matrix)
15. [Work Plan, Team Coordination and Review Gates](#15-work-plan-team-coordination-and-review-gates)
16. [Final Report and Submission Package](#16-final-report-and-submission-package)
17. [Confirmed Decisions for the Team](#17-confirmed-decisions-for-the-team)
18. [Course Notes Alignment and Design Principles](#18-course-notes-alignment-and-design-principles)
19. [Team Working Agreement](#19-team-working-agreement)

---

## 1. Executive Summary

This document establishes the comprehensive technical architecture, software engineering design, and implementation reference for the **County Referral Hospital Biomedical Equipment Maintenance & SLA System (HBMS)**.

The platform provides a unified, standalone operational solution to register biomedical equipment assets, record clinical breakdown reports, prioritize engineering work orders, automate 4-hour vendor Service Level Agreement (SLA) response escalation, log repair activities and spare parts, calculate operational equipment downtime/uptime, and broadcast emergency network alerts across hospital wards.

### Governing Objectives:
- **Full Operational Scope:** The platform delivers complete end-to-end functionality across systems analysis, relational database storage, Windows desktop operations, Java TCP socket networking, and executive web dashboards.
- **Unified Architectural Cohesion:** The platform operates as **one integrated system**, not disconnected demonstrations.
- **Academic Distinction:** The implementation provides an academic prototype simulating realistic hospital engineering workflows without misrepresenting itself as certified clinical software.

---

## 2. System Architectural Modules & Engineering Deliverables
