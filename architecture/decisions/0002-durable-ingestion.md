# ADR-002 · Persist ingestion intent and fence source versions

**Status** Proposed.

**Context.** Checkpoint, queue, source, object upload and database transaction can fail independently. Delivery may repeat under Peek-Lock or after an interrupted send.

**Decision.** Discovery commits source observations and generation, work intent, outbox and checkpoint together. A relay sends outside the transaction and marks the outbox dispatched afterwards. Worker warms inference before receiving a Peek-Lock message, leases authoritative job state by opaque work ID, and verifies the source version before using bytes. A final work transition requires a valid unique claim token and lease. To change image or location state, it also requires the current asset generation and source fence. Stale and duplicate work settles without changing indexed data. After a complete live scan, confirm unseen candidates using authoritative provider absence before creating a tombstone. A qualified stable snapshot can establish absence directly. Access denial, interruption and transient failure cannot establish absence. Reconciliation retries outbox, repairs job state and garbage-collects aged derivatives with lease and reference checks.

**Alternatives considered.** Publishing before writing discovery progress allows stale work and ambiguous completion. Advancing only after a publish still leaves a non-atomic retry window. Relying on broker deduplication alone cannot prevent stale updates at the database.

**Consequences.** Introduces durable records and explicit terminal states. Keep network, inference and broker work outside transaction. Test crashes on both sides of publish, upload, DB commit and message settlement.
