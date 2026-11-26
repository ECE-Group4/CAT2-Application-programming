# Microsoft Access Automated Escalation Macros Guide

## Overview
HBMS implements automated 4-hour critical-care SLA escalation at **both** layers of the Access/VB architecture:
1. **VB.NET Application Layer (`HBMS/desktop/HBMS.Desktop/Services/HbmsService.vb` -> `RunEscalations()`):** Triggered automatically on desktop startup, every 60 seconds via `MainForm.refreshTimer`, and on demand from the **SLA escalations** tab.
2. **Native Microsoft Access VBA Macro Layer (`modSLAEscalation.bas`):** Directly importable into `HBMS.accdb` or `HBMS.mdb` to execute inside Microsoft Access via an `AutoExec` macro or Form `OnTimer` event.

## Importing the VBA Escalation Module into Microsoft Access
1. Open `HBMS/database/HBMS.accdb` (or `HBMS.mdb`) in Microsoft Access.
2. Press **Alt + F11** to open the Visual Basic for Applications (VBA) editor.
3. Click **File -> Import File...** and select `HBMS/database/macros/modSLAEscalation.bas`.
4. Save the module (`Ctrl + S`).

## Wiring the `AutoExec` Macro in Microsoft Access
1. On the Access ribbon, choose **Create -> Macro**.
2. Add Action #1:
   - **Action:** `RunCode`
   - **Function Name:** `AutoEscalateCriticalBreakdowns()`
3. Add Action #2 (optional inventory check):
   - **Action:** `RunCode`
   - **Function Name:** `CheckLowStockSpareParts()`
4. Save the macro with the reserved name **`AutoExec`** so Access automatically executes the 4-hour SLA escalation check every time the database is opened.

## Pre-Compiled Saved Access Queries
`Create-HBMSDatabase.ps1` also installs six stored SQL queries/views inside `HBMS.accdb` / `HBMS.mdb`:
- `qry_ActiveBreakdowns` — Open breakdown queue with ward & asset details.
- `qry_OverdueCriticalCareBreakdowns` — Unacknowledged critical-care incidents past the 4-hour response deadline without an existing escalation record.
- `qry_DepartmentUptime` — Department-level operational availability breakdown.
- `qry_JobCostSummary` — Itemized maintenance job cost aggregation.
- `qry_VendorSLACompliance` — Vendor response SLA compliance audit.
- `qry_PriorityQueueOrder` — Clinical priority queue ranking (`CRITICAL -> HIGH -> MEDIUM -> LOW`, then FIFO by `ReportedAt`).
