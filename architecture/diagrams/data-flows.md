# Data flows

## Indexing original photographs

```mermaid
flowchart TB
    Source["Provider asset and version"] -->|"Asset reference"| Job["Durable work record"]
    Job -->|"Opaque work identity"| Queue["Service Bus"]
    Queue -->|"Leased delivery"| Process["Scoped worker and decoder"]
    Source -->|"Read-only image bytes"| Process
    Process -->|"Versioned embedding and allowed metadata"| DB[("RLS-protected PostgreSQL")]
    Process -->|"Metadata-stripped derivative"| Blob[("Private Blob Storage")]
```

## Search and image access

```mermaid
flowchart TB
    Client["Authenticated client"] -->|"Query and optional typed filters"| API["Search API"]
    API -->|"Text embedding and owner filter"| DB[("RLS-protected PostgreSQL")]
    DB -->|"Authorised image IDs and metadata"| API
    API -->|"Authorised thumbnail or preview"| Client
    Blob[("Private Blob Storage")] -->|"Derivative bytes"| API
```

Original download is planned after MVP and will stream a source version through the authenticated API. Queue messages exclude image bytes, tokens and EXIF. The future planner may receive an allowlisted query and explicit conversation context after consent and policy validation. It has no provider, SQL or command execution interface.
