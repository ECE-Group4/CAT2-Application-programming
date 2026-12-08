# HBMS User-Side End-to-End Quality Assurance (QA) & Operations Guide

**System:** Hospital Biomedical Equipment Maintenance & SLA Management System (HBMS)  
**Target Organization:** County Referral Hospital  
**Course:** ECE 2423 – Advanced Programming, Kirinyaga University  
**Target Platform:** Windows 10 / 11 (Graphical User Interface) & Cross-Platform Web  

---

## 1. Quick Launch for Windows Users (No Terminal Required)

On any Windows 10 or 11 computer, you do not need to open a terminal or type command lines. The project includes double-click shortcuts:

1. **Launch Full System:** Double-click [`Launch-HBMS.bat`](../Launch-HBMS.bat) in the repository root folder.
   - Automatically initializes the Microsoft Access database (`HBMS.accdb` or `HBMS.mdb`) if running for the first time.
   - Automatically builds and launches the Visual Basic .NET Desktop Application (`HBMS.Desktop.exe`).
   - Opens the Executive Management Portal (`index.html`) side-by-side in your default web browser (Edge/Chrome).
2. **Simulate Ward Emergency Alert:** Double-click [`Simulate-Ward-Alert.bat`](../Simulate-Ward-Alert.bat).
   - Generates an immediate simulated ICU emergency network alert for a mechanical ventilator.
3. **Run Automated Test Suite:** Double-click [`Run-All-Tests.bat`](../Run-All-Tests.bat).
   - Executes all 6 validation test suites and displays a formatted test summary.

---

## 2. Default Access Credentials

| Field | Value | Notes |
| :--- | :--- | :--- |
| **Username** | `admin` | System Administrator & Chief Biomedical Engineer profile |
| **Password** | `ChangeMe123!` | Protected with PBKDF2/SHA-256 (150,000 iterations) |
| **Role** | `ADMIN` / `SUPERVISOR` | Full access to breakdown triage, work orders, costs, and master registers |

---

## 3. Step-by-Step End-to-End User QA Walkthrough

### Phase 1: Authentication & User Interface Bootstrapping
1. Double-click `Launch-HBMS.bat`.
2. The **HBMS | Sign in** dialog appears on screen.
3. Enter `admin` in the Username box and `ChangeMe123!` in the Password box.
4. Click **Sign in** (or press `<Enter>`).
5. **Expected Result:**
   - The login window closes.
   - The maximized **HBMS | Operations Console** window appears with a deep blue header displaying:
     `HOSPITAL BIOMEDICAL MAINTENANCE | HBMS Administrator | ADMIN`.
   - Four primary navigation tabs are visible: **Breakdown queue**, **Equipment assets**, **Spare parts**, and **Department uptime**.

