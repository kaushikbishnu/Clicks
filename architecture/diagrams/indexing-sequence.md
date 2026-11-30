# Indexing sequence

## Discovery and delivery

```mermaid
sequenceDiagram
    participant Source as Read-only provider
    participant Discovery as Discovery job
    participant DB as PostgreSQL
    participant Queue as Service Bus
    Discovery->>Source: Enumerate bounded page
    Source-->>Discovery: Identifiers, versions and continuation
    Discovery->>DB: Commit checkpoint, work and outbox
    Discovery->>Queue: Send outbox work identifier
    Queue-->>Discovery: Accepted
    Discovery->>DB: Mark dispatched
```

Following a complete live scan, discovery confirms absence for unseen known paths before tombstoning them. Authoritative provider absence or a qualified snapshot is required. Reconciliation retries a stranded outbox. Publishing may repeat when the broker accepted a send before the updated outbox state committed.

## Processing and completion

```mermaid
sequenceDiagram
    participant Queue as Service Bus
    participant Worker as Indexing job
    participant DB as PostgreSQL
    participant Source as Read-only provider
    participant Blob as Private Blob
    Worker->>Worker: Warm active image encoder
    Queue->>Worker: Deliver with Peek-Lock
    Worker->>DB: Lease authoritative work and bind unique claim token
    Worker->>Source: Read asset and verify source version
    Worker->>Worker: Validate, hash, decode and embed
    Worker->>Blob: Put deterministic derivative
    Worker->>DB: Commit under claim token, source fence and generation
    alt Commit succeeded or matching work already completed
        Worker->>Queue: Complete message
    else Work superseded by source change
        Worker->>DB: Mark obsolete work terminal
        Worker->>Queue: Complete obsolete delivery
    else Claim lost
        Worker->>Worker: Discard result and yield to replacement or redelivery
    else Retryable failure
        Worker->>Queue: Retry with capped backoff
    else Permanent failure
        Worker->>DB: Record redacted terminal failure
        Worker->>Queue: Dead-letter
    end
```

The active source fence and latest observed generation govern the write. The image and vector are processed outside the final transaction. Reconciliation also handles staged, unreferenced derivative blobs.
