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
├── java/                     Java 17 TCP alert sender/receiver and Maven build
│   └── src/                  Production Java source and JUnit tests
├── portal/                   HTML frameset executive portal, CSS, JS, SVG map and data
├── integration/              Alert wire protocol and durable inbox contract
├── docs/                      Architecture, product spec, workflows, data dictionary,
│                              lifecycle diagrams, user guide and operations
├── tests/                     Runnable portal and Java validation smoke tests
├── scripts/                   Build and run scripts
└── config/                    Example configuration
```

## Components

### 1. VB.NET desktop application

Windows Forms application targeting .NET 8 for Windows. The source includes sign-in, operational dashboard, breakdown logging and queue, equipment/ward/vendor/SLA register management, response recording, engineer assignment, maintenance progression, spare-part usage, repair-cost capture, alert inbox import, priority ordering and executive snapshot publishing. Database access is parameterised through OleDb.
