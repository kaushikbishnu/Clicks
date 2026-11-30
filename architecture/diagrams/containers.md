# Container view

```mermaid
flowchart TB
    Web["Blazor WebAssembly"] -->|"HTTPS API"| API["Search API"]
    Desktop["Windows MAUI Hybrid"] -->|"HTTPS API"| API
    Web -->|"OIDC with PKCE"| Identity["Microsoft Entra ID"]
    Desktop -->|"OIDC with PKCE"| Identity
    API -->|"Scoped read and write"| DB[("PostgreSQL with pgvector")]
    API -->|"Read derivatives"| Blob[("Private Blob Storage")]
    Discovery["Discovery job"] -->|"Enumerate"| Files["Read-only Azure Files"]
    Discovery -->|"Checkpoint and outbox"| DB
    Discovery -->|"Publish work"| Queue["Service Bus"]
    Queue -->|"Trigger and leased delivery"| Index["Indexing job"]
    Index -->|"Read originals"| Files
    Index -->|"Commit index"| DB
    Index -->|"Write derivatives"| Blob
    Recovery["Reconciliation job"] -->|"Repair state"| DB
    Recovery -->|"Republish stranded work"| Queue
    Recovery -->|"Retire orphaned derivatives"| Blob
```

CLIP text inference runs in the Search API. CLIP image inference runs in the indexing job. The development provider substitutes a configured folder for Azure Files.
