# Changelog

All notable changes to the **Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)** are documented in this file.

## [1.0.0] - 2026-12-11

### Added
- **Systems Analysis & 3-Tier Architecture (`docs/analysis/`):**
  - Software Requirements Specification (`SRS.md`) with functional/non-functional requirements, use-case diagram, and traceability matrix.
  - Level-0 System Context Diagram (`CONTEXT_DIAGRAM.md`), DFD Level-1 (`DFD_LEVEL_1.md`), and 3-Tier Client/Server & Hospital VLAN Deployment Architecture (`ARCHITECTURE_3TIER.md`).
- **Relational Database & Automated 4-Hour Escalation Macros (`database/`, `HBMS/database/`):**
  - 3NF relational schema (11 core entities + `AuditLogs`, `ImportedAlerts`, `NotificationLogs`), Crow's Foot ERD, Data Dictionary, and normalization proof.
  - Windows PowerShell Access bootstrapper (`Create-HBMSDatabase.ps1`) supporting both 64-bit ACE OLEDB 12.0 (`.accdb`) and built-in 32-bit Jet OLEDB 4.0 (`.mdb`), plus 6 pre-compiled Access SQL reporting views.
  - Native MS Access VBA escalation macros (`modSLAEscalation.bas`) implementing `AutoEscalateCriticalBreakdowns()`, `CheckLowStockSpareParts()`, and `CalculateJobTotalCost()`.
  - Cross-platform SQLite mirror (`Create-HBMSSqlite.py`, `HBMS.sqlite`) and automated 6-check analytical verifier (`verify_database.py`).
- **Visual Basic .NET Biomedical Engineer Desktop Application (`HBMS/desktop/`):**
  - PBKDF2-SHA256 authentication (`LoginForm.vb`, `PasswordHasher.vb`).
  - 6-tab Operations Console (`MainForm.vb`): Breakdown queue, Equipment assets, Spare parts, Repair costs, SLA escalations, and Department uptime.
  - Binary max-heap clinical priority queue (`PriorityQueueService.vb`) with FIFO tie-breaking and 60-second 4-hour critical-care escalation surveillance.
  - Interactive modal dialogs (`BreakdownForm.vb`, `ReferenceDataForm.vb`, `MaintenanceUpdateForm.vb`, `SparePartUsageForm.vb`, `RepairCostForm.vb`, `ConfirmDialog.vb`).
  - Cross-platform CLI workflow runner (`HBMS.Cli`) and 10-test automated VB.NET unit suite (`HBMS.Tests`).
- **HTML Executive Portal & Java 17+ TCP Alert Service (`HBMS/portal/`, `HBMS/java/`):**
  - Multi-frame HTML executive portal (`index.html`, `header.html`, `navigation.html`) with 6 styled views, interactive `<map>`/`<area>` hospital ward floor plan (`wards.html`, `ward-map.svg`), live JSON/JS data binding (`dashboard.js`), and local HTTP server script (`run-portal-server.sh`).
  - Zero-dependency Java 17+ multi-threaded TCP alert server (`AlertReceiver.java`), live workshop broadcast subscriber hub (`--listen` / `SUBSCRIBE`), ward alert client (`AlertSender.java`), and durable `alerts.jsonl` inbox with idempotent desktop ingestion (`AlertInboxImporter.vb`).
- **Automated CI, QA Orchestration & Evidence (`HBMS/tests/`, `Pics/`, `HBMS/evidence/`):**
  - Unified Linux/macOS (`run-all-qa-checks.sh`) and Windows (`run-all-qa-checks.ps1`, `Run-All-Tests.bat`) QA suites plus GitHub Actions CI workflow (`.github/workflows/ci.yml`).
  - Windows 11 live Desktop GUI & Edge Portal screenshots (`Pics/`) and Linux Executive Portal & Java TCP Broadcast screenshots (`HBMS/evidence/`).
