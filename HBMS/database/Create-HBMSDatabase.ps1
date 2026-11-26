param(
  [string]$DatabasePath = "$PSScriptRoot\HBMS.accdb",
  [switch]$Force
)
$ErrorActionPreference = 'Stop'

function Test-OleDbProvider([string]$providerName) {
  try {
    $enum = [System.Data.OleDb.OleDbEnumerator]::GetRootEnumerator()
    while ($enum.Read()) {
      if ($enum.GetValue(0) -eq $providerName) { return $true }
    }
  } catch {}
  return $false
}

$hasAce = Test-OleDbProvider 'Microsoft.ACE.OLEDB.12.0'
if (-not $hasAce) {
  # If 64-bit ACE is absent, delegate to 32-bit PowerShell using Microsoft.Jet.OLEDB.4.0 (.mdb)
  if ([Environment]::Is64BitProcess) {
    $wowPs = Join-Path $env:WINDIR 'SysWOW64\WindowsPowerShell\v1.0\powershell.exe'
    if (Test-Path $wowPs) {
      $mdbTarget = [System.IO.Path]::ChangeExtension($DatabasePath, '.mdb')
      $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $MyInvocation.MyCommand.Path, '-DatabasePath', $mdbTarget)
      if ($Force) { $argList += '-Force' }
      Write-Host "[*] Microsoft.ACE.OLEDB.12.0 not registered; creating 32-bit Jet Access database (.mdb): $mdbTarget" -ForegroundColor Yellow
      & $wowPs @argList
      exit $LASTEXITCODE
    }
  }
  if (-not (Test-OleDbProvider 'Microsoft.Jet.OLEDB.4.0')) {
    throw 'Neither Microsoft.ACE.OLEDB.12.0 nor Microsoft.Jet.OLEDB.4.0 is available on this system.'
  }
  $DatabasePath = [System.IO.Path]::ChangeExtension($DatabasePath, '.mdb')
  $useJet = $true
} else {
  $useJet = ($DatabasePath -match '\.mdb$')
}

if (Test-Path $DatabasePath) {
  if (-not $Force) { throw "Database already exists: $DatabasePath. Use -Force to replace it." }
  Remove-Item $DatabasePath -Force
}

$catalog = New-Object -ComObject ADOX.Catalog
$conn = New-Object -ComObject ADODB.Connection
if ($useJet) {
  $connectionString = "Provider=Microsoft.Jet.OLEDB.4.0;Data Source=$DatabasePath;Jet OLEDB:Engine Type=5;"
} else {
  $connectionString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=$DatabasePath;Jet OLEDB:Engine Type=6;"
}

$catalog.Create($connectionString) | Out-Null
if ($catalog.ActiveConnection -and $catalog.ActiveConnection.State -eq 1) { $catalog.ActiveConnection.Close() }
[void][Runtime.InteropServices.Marshal]::ReleaseComObject($catalog)
$conn.Open($connectionString)
try {
  $sql = (Get-Content (Join-Path $PSScriptRoot 'schema.sql') | Where-Object { -not $_.Trim().StartsWith('--') }) -join [Environment]::NewLine
  foreach ($statement in ($sql -split ';' | Where-Object { $_.Trim() })) {
    $conn.Execute($statement.Trim()) | Out-Null
  }

  # Referential integrity declared separately so Access creates all tables first.
  $relations = @(
    'ALTER TABLE Assets ADD CONSTRAINT FK_Assets_Wards FOREIGN KEY (WardID) REFERENCES Wards (WardID)',
    'ALTER TABLE Assets ADD CONSTRAINT FK_Assets_Vendors FOREIGN KEY (VendorID) REFERENCES Vendors (VendorID)',
    'ALTER TABLE VendorSLAs ADD CONSTRAINT FK_VendorSLAs_Vendors FOREIGN KEY (VendorID) REFERENCES Vendors (VendorID)',
    'ALTER TABLE Breakdowns ADD CONSTRAINT FK_Breakdowns_Assets FOREIGN KEY (AssetID) REFERENCES Assets (AssetID)',
    'ALTER TABLE Breakdowns ADD CONSTRAINT FK_Breakdowns_Users FOREIGN KEY (ReportedByUserID) REFERENCES Users (UserID)',
    'ALTER TABLE Breakdowns ADD CONSTRAINT FK_Breakdowns_ResponseUsers FOREIGN KEY (ResponseByUserID) REFERENCES Users (UserID)',
    'ALTER TABLE Breakdowns ADD CONSTRAINT FK_Breakdowns_SLA FOREIGN KEY (SLAID) REFERENCES VendorSLAs (SLAID)',
    'ALTER TABLE MaintenanceJobs ADD CONSTRAINT FK_Jobs_Breakdowns FOREIGN KEY (BreakdownID) REFERENCES Breakdowns (BreakdownID)',
    'ALTER TABLE JobSpareParts ADD CONSTRAINT FK_JobParts_Jobs FOREIGN KEY (JobID) REFERENCES MaintenanceJobs (JobID)',
    'ALTER TABLE JobSpareParts ADD CONSTRAINT FK_JobParts_Parts FOREIGN KEY (PartID) REFERENCES SpareParts (PartID)',
    'ALTER TABLE RepairCosts ADD CONSTRAINT FK_Costs_Jobs FOREIGN KEY (JobID) REFERENCES MaintenanceJobs (JobID)',
    'ALTER TABLE RepairCosts ADD CONSTRAINT FK_Costs_Users FOREIGN KEY (RecordedByUserID) REFERENCES Users (UserID)',
    'ALTER TABLE MaintenanceJobs ADD CONSTRAINT FK_Jobs_Users FOREIGN KEY (EngineerUserID) REFERENCES Users (UserID)',
    'ALTER TABLE AuditLogs ADD CONSTRAINT FK_Audit_Users FOREIGN KEY (UserID) REFERENCES Users (UserID)',
    'ALTER TABLE EscalationLogs ADD CONSTRAINT FK_Escalations_Breakdowns FOREIGN KEY (BreakdownID) REFERENCES Breakdowns (BreakdownID)',
    'ALTER TABLE ImportedAlerts ADD CONSTRAINT FK_ImportedAlerts_Breakdowns FOREIGN KEY (BreakdownID) REFERENCES Breakdowns (BreakdownID)'
  )
  foreach ($relation in $relations) {
    try { $conn.Execute($relation) | Out-Null } catch { Write-Warning "Relation note: $relation — $($_.Exception.Message)" }
  }

  # Password hash helper: PBKDF2-SHA256, 150,000 iterations
  function New-Pbkdf2Hash([string]$pw) {
    $salt = New-Object byte[] 16
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($salt)
    $rng.Dispose()
    $derive = New-Object Security.Cryptography.Rfc2898DeriveBytes($pw, $salt, 150000, [Security.Cryptography.HashAlgorithmName]::SHA256)
    $hash = $derive.GetBytes(32)
    $derive.Dispose()
    return 'PBKDF2$150000$' + [Convert]::ToBase64String($salt) + '$' + [Convert]::ToBase64String($hash)
  }

  $defaultHash = New-Pbkdf2Hash 'ChangeMe123!'

  $seed = @(
    # 5 Clinical Wards
    "INSERT INTO Wards (WardCode,WardName,DepartmentName,LocationDescription,IsActive) VALUES ('ICU','Intensive Care Unit','Critical Care','Block A, Level 2, Wing North',True)",
    "INSERT INTO Wards (WardCode,WardName,DepartmentName,LocationDescription,IsActive) VALUES ('ER','Emergency','Emergency Medicine','Block A, Ground Floor, East',True)",
    "INSERT INTO Wards (WardCode,WardName,DepartmentName,LocationDescription,IsActive) VALUES ('RAD','Radiology','Imaging','Block B, Ground Floor, West',True)",
    "INSERT INTO Wards (WardCode,WardName,DepartmentName,LocationDescription,IsActive) VALUES ('THEATRE','Operating Theatre','Surgical Services','Block C, Level 1, Suite 3',True)",
    "INSERT INTO Wards (WardCode,WardName,DepartmentName,LocationDescription,IsActive) VALUES ('GEN','General Ward','Inpatient Services','Block D, Level 1',True)",

    # 4 Staff Users (Default initial credential: admin / ChangeMe123!)
    "INSERT INTO Users (FullName,Username,PasswordHash,RoleName,IsActive,CreatedAt) VALUES ('HBMS Administrator','admin','$defaultHash','ADMIN',True,Now())",
    "INSERT INTO Users (FullName,Username,PasswordHash,RoleName,IsActive,CreatedAt) VALUES ('Eng. David Kiprono','dkiprono','$defaultHash','ENGINEER',True,Now())",
    "INSERT INTO Users (FullName,Username,PasswordHash,RoleName,IsActive,CreatedAt) VALUES ('Eng. Mercy Wambui','mwambui','$defaultHash','ENGINEER',True,Now())",
    "INSERT INTO Users (FullName,Username,PasswordHash,RoleName,IsActive,CreatedAt) VALUES ('Sr. Beatrice Achieng','bachieng','$defaultHash','WARD_REPORTER',True,Now())",

    # 5 Biomedical Vendors
    "INSERT INTO Vendors (VendorCode,VendorName,ContactPerson,Phone,Email,IsActive) VALUES ('VND-001','Draeger Medical East Africa Ltd','Alex Kamau','+254720100100','service.ke@draeger.invalid',True)",
    "INSERT INTO Vendors (VendorCode,VendorName,ContactPerson,Phone,Email,IsActive) VALUES ('VND-002','Mindray Healthcare Kenya','Grace Njoroge','+254721200200','service@mindray.invalid',True)",
    "INSERT INTO Vendors (VendorCode,VendorName,ContactPerson,Phone,Email,IsActive) VALUES ('VND-003','Philips Medical Systems Kenya','Dennis Omondi','+254722300300','dispatch@philips.invalid',True)",
    "INSERT INTO Vendors (VendorCode,VendorName,ContactPerson,Phone,Email,IsActive) VALUES ('VND-004','B. Braun Medical East Africa','Fatuma Hassan','+254723400400','support@bbraun.invalid',True)",
    "INSERT INTO Vendors (VendorCode,VendorName,ContactPerson,Phone,Email,IsActive) VALUES ('VND-005','GE Healthcare Africa','Brian Rotich','+254724500500','emea.service@ge.invalid',True)",

    # 5 Vendor SLAs
    "INSERT INTO VendorSLAs (VendorID,SLAName,ResponseHours,ResolutionHours,EffectiveFrom,IsActive) VALUES (1,'Critical Care 4-Hour Response SLA',4,24,Date(),True)",
    "INSERT INTO VendorSLAs (VendorID,SLAName,ResponseHours,ResolutionHours,EffectiveFrom,IsActive) VALUES (2,'ICU & ER Monitor 4-Hour SLA',4,18,Date(),True)",
    "INSERT INTO VendorSLAs (VendorID,SLAName,ResponseHours,ResolutionHours,EffectiveFrom,IsActive) VALUES (3,'Cardiac & Diagnostic 8-Hour SLA',8,36,Date(),True)",
    "INSERT INTO VendorSLAs (VendorID,SLAName,ResponseHours,ResolutionHours,EffectiveFrom,IsActive) VALUES (4,'Infusion Pump Standard 12-Hour SLA',12,48,Date(),True)",
    "INSERT INTO VendorSLAs (VendorID,SLAName,ResponseHours,ResolutionHours,EffectiveFrom,IsActive) VALUES (5,'Radiology Specialized 6-Hour SLA',6,30,Date(),True)",

    # 20 Biomedical Assets across 4 required categories (17 OPERATIONAL, 3 UNDER_MAINTENANCE)
    # Ventilators (5)
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-VENT-001','ICU Ventilator 01','Ventilator','Hamilton Medical','Hamilton-C6','SN-HAM-9011',1,'CRITICAL_CARE','OPERATIONAL',Date(),1)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-VENT-002','Neonatal Ventilator 02','Ventilator','Draeger Medical','Evita V800','SN-DRA-4421',1,'CRITICAL_CARE','OPERATIONAL',Date(),1)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-VENT-003','Emergency Transport Ventilator','Ventilator','Hamilton Medical','Hamilton-T1','SN-HAM-1088',2,'CRITICAL_CARE','OPERATIONAL',Date(),1)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-VENT-004','Surgical Anaesthesia Ventilator','Ventilator','Draeger Medical','Perseus A500','SN-DRA-7732',4,'CRITICAL_CARE','UNDER_MAINTENANCE',Date(),1)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-VENT-005','ICU BiPAP Ventilator 05','Ventilator','Philips Healthcare','V60 Plus','SN-PHI-5519',4,'CRITICAL_CARE','OPERATIONAL',Date(),3)",

    # Patient Monitors (5)
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-MON-001','ICU Patient Monitor 01','Patient Monitor','Mindray','ePM 12M','SN-MIN-3301',2,'CRITICAL_CARE','OPERATIONAL',Date(),2)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-MON-002','Theatre Vital Signs Monitor','Patient Monitor','Philips Healthcare','IntelliVue MX40','SN-PHI-8820',4,'CRITICAL_CARE','OPERATIONAL',Date(),3)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-MON-003','Emergency Trauma Monitor','Patient Monitor','Mindray','BeneVision N15','SN-MIN-4411',2,'CRITICAL_CARE','UNDER_MAINTENANCE',Date(),2)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-MON-004','Cardiac Telemetry Monitor','Patient Monitor','Philips Healthcare','IntelliVue MP50','SN-PHI-9014',5,'CRITICAL_CARE','OPERATIONAL',Date(),3)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-MON-005','General Ward Vitals Monitor','Patient Monitor','Mindray','VS-900','SN-MIN-1123',5,'STANDARD','OPERATIONAL',Date(),2)",

    # Infusion Pumps (5)
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-PUMP-001','Volumetric Infusion Pump 01','Infusion Pump','B. Braun','Infusomat Space','SN-BBR-6011',5,'STANDARD','OPERATIONAL',Date(),4)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-PUMP-002','Dual-Channel Syringe Pump','Infusion Pump','Becton Dickinson','Alaris GH Plus','SN-BD-3390',4,'STANDARD','OPERATIONAL',Date(),4)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-PUMP-003','Theatre Anaesthetic Infuser','Infusion Pump','B. Braun','Perfusor Space','SN-BBR-7712',4,'STANDARD','OPERATIONAL',Date(),4)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-PUMP-004','General Ward Syringe Driver','Infusion Pump','Becton Dickinson','Alaris CC Plus','SN-BD-9021',5,'STANDARD','UNDER_MAINTENANCE',Date(),4)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-PUMP-005','Inpatient Infusion Drip 05','Infusion Pump','B. Braun','Infusomat Compact','SN-BBR-1189',5,'STANDARD','OPERATIONAL',Date(),4)",

    # X-Ray Units (5)
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-XRAY-001','Mobile Ward X-Ray Unit 01','X-Ray','GE Healthcare','Optima XR220amx','SN-GE-5510',3,'HIGH','OPERATIONAL',Date(),5)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-XRAY-002','Theatre C-Arm Fluoroscopy','X-Ray','GE Healthcare','OEC One CFD','SN-GE-8842',5,'CRITICAL_CARE','OPERATIONAL',Date(),5)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-XRAY-003','Emergency Portable X-Ray','X-Ray','Shimadzu','MobileDaRt','SN-SHI-2219',2,'HIGH','OPERATIONAL',Date(),5)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-XRAY-004','Stationary Bucky X-Ray','X-Ray','GE Healthcare','Discovery XR656','SN-GE-9021',3,'STANDARD','OPERATIONAL',Date(),5)",
    "INSERT INTO Assets (AssetCode,EquipmentName,EquipmentCategory,Manufacturer,Model,SerialNumber,WardID,Criticality,AssetStatus,DateCommissioned,VendorID) VALUES ('ASSET-XRAY-005','Orthopaedic Mobile X-Ray','X-Ray','Shimadzu','MobileArt Plus','SN-SHI-6701',3,'STANDARD','OPERATIONAL',Date(),5)",

    # 10 Spare Parts (matching QA guide & database catalog)
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PART-FUSE-01','Medical-grade fuse','piece',25,5,150,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PART-CABLE-01','Power cable assembly','piece',8,2,1200,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-VENT-O2','Galvanic O2 Sensor Cell','piece',6,2,35000,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-VENT-EXP','Expiratory Valve Assembly','kit',4,2,48000,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-VENT-FLT','HEPA Intake Filter Kit','kit',12,4,9500,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-MON-SPO2','Adult SpO2 Sensor Clip','piece',15,5,8500,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-MON-ECG','5-Lead ECG Trunk Cable','piece',8,3,12000,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-PUMP-BAT','Backup Battery 12V 2.2Ah','piece',7,3,7500,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-PUMP-PRS','Occlusion Pressure Sensor','piece',3,2,22000,True)",
    "INSERT INTO SpareParts (PartCode,PartName,UnitName,QuantityAvailable,ReorderLevel,UnitCost,IsActive) VALUES ('PRT-XRAY-TUB','X-Ray Anode Tube','piece',1,1,450000,True)",

    # 5 Breakdowns (2 Closed, 1 Overdue Critical Care -> triggers 4-hour escalation, 1 High Reported, 1 Medium InProgress)
    "INSERT INTO Breakdowns (BreakdownRef,AssetID,ReportedByUserID,SLAID,ReportedAt,Severity,Description,ResponseDeadline,ResolutionDeadline,ResponseAt,ResponseByUserID,Status,ClosedAt) VALUES ('BRK-2026-001',1,4,1,DateAdd('d',-5,Now()),'CRITICAL','Ventilator inspiratory pressure drift during calibration.',DateAdd('h',4,DateAdd('d',-5,Now())),DateAdd('h',24,DateAdd('d',-5,Now())),DateAdd('h',1,DateAdd('d',-5,Now())),2,'Closed',DateAdd('h',7,DateAdd('d',-5,Now())))",
    "INSERT INTO Breakdowns (BreakdownRef,AssetID,ReportedByUserID,SLAID,ReportedAt,Severity,Description,ResponseDeadline,ResolutionDeadline,ResponseAt,ResponseByUserID,Status,ClosedAt) VALUES ('BRK-2026-002',6,4,2,DateAdd('d',-3,Now()),'HIGH','ECG Lead II trace dropout on trauma monitor.',DateAdd('h',4,DateAdd('d',-3,Now())),DateAdd('h',18,DateAdd('d',-3,Now())),DateAdd('h',2,DateAdd('d',-3,Now())),2,'Closed',DateAdd('h',4,DateAdd('d',-3,Now())))",
    "INSERT INTO Breakdowns (BreakdownRef,AssetID,ReportedByUserID,SLAID,ReportedAt,Severity,Description,ResponseDeadline,ResolutionDeadline,Status) VALUES ('BRK-2026-003',4,4,1,DateAdd('h',-6,Now()),'CRITICAL','Surgical Anaesthesia Ventilator low oxygen pressure delivery during preoperative check.',DateAdd('h',-2,Now()),DateAdd('h',18,Now()),'Reported')",
    "INSERT INTO Breakdowns (BreakdownRef,AssetID,ReportedByUserID,SLAID,ReportedAt,Severity,Description,ResponseDeadline,ResolutionDeadline,Status) VALUES ('BRK-2026-004',8,4,2,DateAdd('n',-45,Now()),'HIGH','Touchscreen digitizer unresponsive in Emergency Trauma bay.',DateAdd('n',195,Now()),DateAdd('h',17,Now()),'Reported')",
    "INSERT INTO Breakdowns (BreakdownRef,AssetID,ReportedByUserID,SLAID,ReportedAt,Severity,Description,ResponseDeadline,ResolutionDeadline,ResponseAt,ResponseByUserID,Status) VALUES ('BRK-2026-005',14,4,4,DateAdd('h',-5,Now()),'MEDIUM','Downstream occlusion false alarm despite clear IV cannula.',DateAdd('h',7,Now()),DateAdd('h',43,Now()),DateAdd('h',-3,Now()),3,'InProgress')",

    # 3 Maintenance Jobs
    "INSERT INTO MaintenanceJobs (BreakdownID,EngineerUserID,AssignedAt,StartedAt,CompletedAt,Diagnosis,WorkPerformed,VerificationNotes,JobStatus) VALUES (1,2,DateAdd('d',-5,Now()),DateAdd('d',-5,Now()),DateAdd('h',7,DateAdd('d',-5,Now())),'Worn expiratory diaphragm.','Replaced expiratory valve and HEPA filter; recalibrated flow sensors.','Passed 100% tidal volume check (<2% error).','Closed')",
    "INSERT INTO MaintenanceJobs (BreakdownID,EngineerUserID,AssignedAt,StartedAt,CompletedAt,Diagnosis,WorkPerformed,VerificationNotes,JobStatus) VALUES (2,3,DateAdd('d',-3,Now()),DateAdd('d',-3,Now()),DateAdd('h',4,DateAdd('d',-3,Now())),'Damaged ECG trunk shield.','Replaced 5-lead ECG cable.','Electrical safety leakage <10uA verified.','Closed')",
    "INSERT INTO MaintenanceJobs (BreakdownID,EngineerUserID,AssignedAt,StartedAt,Diagnosis,WorkPerformed,JobStatus) VALUES (5,3,DateAdd('h',-4,Now()),DateAdd('h',-3,Now()),'Occlusion pressure sensor drift.','Disassembled pump housing; awaiting replacement sensor PRT-PUMP-PRS.','InProgress')",

    # 3 JobSpareParts
    "INSERT INTO JobSpareParts (JobID,PartID,QuantityUsed,UnitCostAtUse,UsedAt) VALUES (1,4,1,48000,DateAdd('d',-5,Now()))",
    "INSERT INTO JobSpareParts (JobID,PartID,QuantityUsed,UnitCostAtUse,UsedAt) VALUES (1,5,1,9500,DateAdd('d',-5,Now()))",
    "INSERT INTO JobSpareParts (JobID,PartID,QuantityUsed,UnitCostAtUse,UsedAt) VALUES (2,7,1,12000,DateAdd('d',-3,Now()))",

    # 5 RepairCosts
    "INSERT INTO RepairCosts (JobID,CostType,Description,Amount,RecordedAt,RecordedByUserID) VALUES (1,'Internal Labor','5.75 hrs Specialist Biomedical Calibration @ KES 1,500/hr',8625,DateAdd('d',-5,Now()),2)",
    "INSERT INTO RepairCosts (JobID,CostType,Description,Amount,RecordedAt,RecordedByUserID) VALUES (1,'Spare Parts','Expiratory Valve Assembly + HEPA Filter Kit',57500,DateAdd('d',-5,Now()),2)",
    "INSERT INTO RepairCosts (JobID,CostType,Description,Amount,RecordedAt,RecordedByUserID) VALUES (1,'External Vendor Fee','Draeger On-Site Calibration & Safety Certification',25000,DateAdd('d',-5,Now()),2)",
    "INSERT INTO RepairCosts (JobID,CostType,Description,Amount,RecordedAt,RecordedByUserID) VALUES (2,'Internal Labor','2.25 hrs Engineering Labor @ KES 1,500/hr',3375,DateAdd('d',-3,Now()),3)",
    "INSERT INTO RepairCosts (JobID,CostType,Description,Amount,RecordedAt,RecordedByUserID) VALUES (2,'Spare Parts','5-Lead ECG Trunk Cable Replacement',12000,DateAdd('d',-3,Now()),3)"
  )
  foreach ($statement in $seed) {
    $conn.Execute($statement) | Out-Null
  }

  # Pre-compiled MS Access SQL Queries / Views for reporting and 4-hour SLA escalation
  $views = @(
    "CREATE VIEW qry_ActiveBreakdowns AS SELECT B.BreakdownID, B.BreakdownRef, A.AssetCode, A.EquipmentName, A.EquipmentCategory, A.Criticality, W.WardName, W.DepartmentName, B.Severity, B.ReportedAt, B.ResponseDeadline, B.ResponseAt, B.Status FROM (Breakdowns AS B INNER JOIN Assets AS A ON B.AssetID = A.AssetID) INNER JOIN Wards AS W ON A.WardID = W.WardID WHERE B.Status NOT IN ('Closed','Cancelled')",
    "CREATE VIEW qry_OverdueCriticalCareBreakdowns AS SELECT B.BreakdownID, B.BreakdownRef, A.AssetCode, A.EquipmentName, W.WardName, B.ReportedAt, B.ResponseDeadline, B.Status FROM (Breakdowns AS B INNER JOIN Assets AS A ON B.AssetID = A.AssetID) INNER JOIN Wards AS W ON A.WardID = W.WardID WHERE A.Criticality = 'CRITICAL_CARE' AND B.ResponseAt IS NULL AND B.ResponseDeadline < Now() AND B.Status NOT IN ('Closed','Cancelled') AND NOT EXISTS (SELECT E.EscalationID FROM EscalationLogs AS E WHERE E.BreakdownID = B.BreakdownID AND E.EscalationLevel = 'FOUR_HOUR_RESPONSE')",
    "CREATE VIEW qry_DepartmentUptime AS SELECT W.DepartmentName, Count(A.AssetID) AS TotalAssets, Sum(IIF(A.AssetStatus = 'OPERATIONAL', 1, 0)) AS OperationalAssets, Sum(IIF(A.AssetStatus <> 'OPERATIONAL', 1, 0)) AS UnavailableAssets FROM Wards AS W INNER JOIN Assets AS A ON W.WardID = A.WardID GROUP BY W.DepartmentName",
    "CREATE VIEW qry_JobCostSummary AS SELECT J.JobID, B.BreakdownRef, A.AssetCode, A.EquipmentName, J.JobStatus, Sum(C.Amount) AS TotalRepairCost FROM ((MaintenanceJobs AS J INNER JOIN Breakdowns AS B ON J.BreakdownID = B.BreakdownID) INNER JOIN Assets AS A ON B.AssetID = A.AssetID) LEFT JOIN RepairCosts AS C ON J.JobID = C.JobID GROUP BY J.JobID, B.BreakdownRef, A.AssetCode, A.EquipmentName, J.JobStatus",
    "CREATE VIEW qry_VendorSLACompliance AS SELECT V.VendorName, S.SLAName, S.ResponseHours, Count(B.BreakdownID) AS TotalIncidents, Sum(IIF(B.ResponseAt IS NOT NULL AND B.ResponseAt <= B.ResponseDeadline, 1, 0)) AS CompliantResponses, Sum(IIF(B.ResponseAt IS NULL OR B.ResponseAt > B.ResponseDeadline, 1, 0)) AS BreachedResponses FROM (Vendors AS V INNER JOIN VendorSLAs AS S ON V.VendorID = S.VendorID) INNER JOIN Breakdowns AS B ON S.SLAID = B.SLAID GROUP BY V.VendorName, S.SLAName, S.ResponseHours",
    "CREATE VIEW qry_PriorityQueueOrder AS SELECT B.BreakdownID, B.BreakdownRef, A.AssetCode, A.EquipmentName, W.WardName, B.Severity, IIF(B.Severity='CRITICAL',1,IIF(B.Severity='HIGH',2,IIF(B.Severity='MEDIUM',3,4))) AS PriorityRank, B.ReportedAt, B.ResponseDeadline, B.Status FROM (Breakdowns AS B INNER JOIN Assets AS A ON B.AssetID = A.AssetID) INNER JOIN Wards AS W ON A.WardID = W.WardID WHERE B.Status NOT IN ('Closed','Cancelled')"
  )
  foreach ($viewSql in $views) {
    try { $conn.Execute($viewSql) | Out-Null } catch { Write-Warning "Saved query note: $($_.Exception.Message)" }
  }

  Write-Host "HBMS database created: $DatabasePath" -ForegroundColor Green
  Write-Host 'Seeded: 5 wards, 4 users, 5 vendors, 5 SLAs, 20 assets, 10 spare parts, 5 breakdowns, 3 jobs, 5 repair costs, 6 saved queries.' -ForegroundColor Cyan
  Write-Host 'Initial synthetic account: admin / ChangeMe123! — change immediately.' -ForegroundColor Yellow
} finally {
  if ($conn.State -eq 1) { $conn.Close() }
  [void][Runtime.InteropServices.Marshal]::ReleaseComObject($conn)
}
