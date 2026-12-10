# HBMS — Hospital Biomedical Maintenance System

This folder contains the **actual source code and project assets** for an independent biomedical equipment maintenance management application. It is not a document-only bundle. The code is separated by executable component and includes database creation, Windows desktop source, Java networking source, browser portal, integration contracts, tests, build scripts and operator documentation.

## Source tree

```text
HBMS/
├── database/                 Access schema, seed data and database bootstrapper
├── desktop/HBMS.Desktop/     VB.NET Windows Forms application (.vb, .vbproj, .sln)
│   ├── Data/                 OleDb database access
│   ├── Domain/               Domain models
│   ├── Forms/                Login, operations, breakdown, registers, maintenance,
│   │                         spare parts, repair costs and confirmation dialogs
│   └── Services/             Application services, SLA escalation, priority queue,
│                             password hashing and alert inbox import
