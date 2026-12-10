# Deployment Evidence & Prototype Screenshots

Captured screenshots of the live running HBMS platform:

### HTML Executive Portal (`http://127.0.0.1:8080/index.html`)
1. `01-portal-overview.png` — Executive Operations Overview (20 Registered Assets, 17 Operational, 85.0% Availability, 3 Open Breakdowns, Department Availability Bars)
2. `02-portal-department-uptime.png` — Department Equipment Availability Table (Critical Care, Emergency Medicine, Imaging, Surgical Services, Inpatient Services)
3. `03-portal-ward-map.png` — Interactive Hospital Ward Floor Plan (`<map>`/`<area>` hotspots linking to service areas)
4. `04-portal-equipment-register.png` — Registered Biomedical Assets Table (20 units across Ventilators, Patient Monitors, Infusion Pumps, and X-Ray Units)
5. `05-portal-sla-performance.png` — Vendor SLA Management & Contracted Vendor SLA Matrix (4-Hour Critical-Care Escalation Policy & Breach Tracking)
6. `06-portal-maintenance-activity.png` — Controlled Maintenance Workflow & Work Order Repair Cost Ledger (KES 91,125.00 composite job cost rollup)

### Java TCP Alert Server, Workshop Broadcast Listener & Durable Inbox (Port `5055`)
7. `07-java-workshop-broadcast-listener.png` — Live Workshop Broadcast Monitor (`--listen`) showing `SUBSCRIBED` and real-time received CRITICAL alert packet for `ASSET-VENT-001` (ICU)
8. `08-java-ward-alert-sender-inbox.png` — Live Ward PC Alert Sender (`run-java-sample-alert.sh`) receiving `RECEIVED` JSON acknowledgement and durable persistence verified in `HBMS/integration/inbox/alerts.jsonl`

> Windows-only GUI screenshots (VB.NET WinForms `HBMS.Desktop.exe` login/console/dialogs and MS Access database tables/relationships/macros) can also be added to this folder once captured on a Windows workstation.
