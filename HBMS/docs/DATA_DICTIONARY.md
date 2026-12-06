# Data Dictionary

Access SQL type conventions: `AUTOINCREMENT` primary key, `LONG` foreign key, `TEXT(n)` bounded text, `MEMO` long text, `DATETIME` timestamp, `CURRENCY` monetary value, `YESNO` boolean, `DOUBLE` fractional hours.

| Table | Key fields | Purpose |
|---|---|---|
| Wards | WardID PK; WardCode unique | Hospital ward and department directory |
| Users | UserID PK; Username unique | Staff accounts, password hashes and roles |
| Vendors | VendorID PK; VendorCode unique | External service-provider directory |
| VendorSLAs | SLAID PK; VendorID FK | Effective-dated vendor response/resolution targets |
| Assets | AssetID PK; AssetCode unique; WardID FK; VendorID FK | Biomedical equipment register |
| Breakdowns | BreakdownID PK; BreakdownRef unique; AssetID FK; ReportedByUserID FK | Fault report, severity, timestamps and status |
| MaintenanceJobs | JobID PK; BreakdownID FK; EngineerUserID FK | Engineer assignment and repair history |
| SpareParts | PartID PK; PartCode unique | Stock catalogue and reorder thresholds |
| JobSpareParts | JobPartID PK; JobID FK; PartID FK | Parts consumed by maintenance job |
| RepairCosts | CostID PK; JobID FK; RecordedByUserID FK | Labour, parts, vendor and other costs |
| EscalationLogs | EscalationID PK; BreakdownID FK | SLA escalation audit history |
| AuditLogs | AuditID PK; UserID FK | User actions and important data changes |
