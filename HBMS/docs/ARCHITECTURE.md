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
