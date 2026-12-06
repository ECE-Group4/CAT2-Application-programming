# Architecture and Deployment

## Logical architecture

```text
Ward PCs / Engineering PCs / Admin PC
        |                         |
        | TCP alert protocol      | HTTPS/local OLEDB
        v                         v
Java Alert Receiver          VB.NET Desktop Client
        |                         |
        | durable JSONL inbox     | ADO.NET / OleDb
        v                         v
integration/inbox/          Microsoft Access (ACE)
alerts.jsonl                     |
                                +--> Assets, Wards, Vendors, SLAs
                                +--> Breakdowns, Jobs, Parts, Costs
                                +--> Escalations, Audit, Notifications

Executive Browser --> Static HTML Portal --> uptime snapshot JSON
```

## Three-tier deployment model
1. **Presentation tier:** ward reporting interface, VB desktop forms and HTML executive portal.
2. **Application tier:** VB domain services (triage, queue, SLA, maintenance, stock and reporting) and Java TCP alert receiver.
3. **Data tier:** Access database for structured operational records; append-only JSON Lines inbox for received network messages pending controlled import; JSON snapshot for portal reporting.
