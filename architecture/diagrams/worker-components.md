# Worker components

```mermaid
flowchart TB
    Discover["Discovery mode"] --> Read["Provider registry"]
    Discover --> Checkpoint["Checkpoint and outbox"]
    Checkpoint --> Relay["Outbox relay"]
    Recover["Reconciliation mode"] --> Relay
    Recover --> Purge["Fenced orphan cleanup"]
    Index["Index mode"] --> Claim["Authoritative job claim"]
    Claim --> Read
    Read --> Process["Bounded decoder and SHA-256"]
    Process --> Embed["CLIP image encoder"]
    Process --> Blob["Derivative store"]
    Embed --> Commit["Fenced index transaction"]
    Blob --> Commit
    Commit --> Settle["Queue completion"]
```

The shared image is built once and selects a mode at startup. Worker executions have bounded memory, execution time, task batch size and concurrency.
