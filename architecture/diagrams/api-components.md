# API components

```mermaid
flowchart TB
    HTTP["Minimal APIs"] --> Auth["JWT and ownership scope"]
    Auth --> Search["Search use case"]
    Auth --> Media["Image read use case"]
    Auth --> Sources["Source and job use cases"]
    Search --> Text["CLIP text encoder"]
    Search --> Repo["Scoped Npgsql queries"]
    Sources --> Repo
    Media --> Repo
    Media --> Derivatives["Derivative store"]
```

Request contracts validate outside adapter code. Stream access uses the same API policy and persistence ownership as search. Model sessions are cached per process with bounded concurrency. Original streaming through a read-only provider is planned after MVP.
