# Search and preview sequence

```mermaid
sequenceDiagram
    actor User
    participant Client as Thin client
    participant API as Search API
    participant DB as PostgreSQL
    participant Blob as Private Blob
    User->>Client: Enter query
    Client->>API: POST search with bearer token
    API->>API: Verify token and derive internal ownership
    API->>API: Encode query with active CLIP text encoder
    API->>DB: Bind scope and rank active image vectors
    DB-->>API: Ordered IDs, source tags and page information
    API-->>Client: Results and opaque cursor
    Client->>API: GET thumbnail or preview with bearer token
    API->>DB: Validate ownership and active location
    API->>Blob: Read derivative
    Blob-->>API: Media bytes
    API-->>Client: Stream authorised media
```

Client obtains access through the configured Entra public-client registration before making these requests. Original streaming is planned after MVP and will reuse the scoped read path with authorisation and source version checks.
