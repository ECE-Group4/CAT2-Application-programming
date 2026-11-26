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
