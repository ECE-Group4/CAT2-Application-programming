# System Design Package

## Context view

```mermaid
flowchart LR
  Ward[Ward staff / ward PC] -->|Breakdown report or urgent alert| HBMS[HBMS]
  Eng[Biomedical engineers] <-->|Assignments, response, repairs| HBMS
  Vendor[External biomedical vendor] <-->|SLA and service response records| HBMS
  Admin[Hospital administration] <-->|Reference data and reports| HBMS
  Exec[Executive users] -->|Read-only KPI request| Portal[Executive portal]
  HBMS -->|Published aggregate snapshot| Portal
  HBMS <-->|Assets, jobs, costs, inventory, audit| DB[(Access database)]
  Ward -->|TCP JSON alert| Java[Java alert receiver]
  Java -->|Durable JSONL inbox| HBMS
```
