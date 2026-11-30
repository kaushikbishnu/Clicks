# Prioritised development backlog

P0 items gate first implementation or MVP release. P1 items complete the MVP or its distribution. P2 items require a subsequent scope decision.

| Story | Priority | User outcome and technical tasks | Depends on | Acceptance |
| --- | --- | --- | --- | --- |
| B01 Toolchain | P0 | Developers reproduce Linux API/web and Windows MAUI builds. Pin SDK, workloads, packages and runners. Document CLI-only local workflow. | Approval | AC-12, AC-16 |
| B02 Model | P0 | Users get consistent text-to-image matches. Select a permitted export; pin checksums, test paired tokenizer, input/output parity, CPU memory and cold start. | B01 | AC-09, AC-10 |
| B03 PostgreSQL isolation | P0 | Users see only their images. Add extension, migrations, owner-scoped composite keys, RLS and independent roles. Exercise pgvector against real PostgreSQL and pooled connections. | B01 | AC-06, AC-07 |
| B04 Local ingestion | P0 | A developer can index an authorized fixture folder. Build provider, EXIF/image bounds, hash, dedupe, thumbnail and idempotent asset commits. | B02, B03 | AC-03, AC-04, AC-08 |
| B05 Search and assets | P0 | A user can describe a photo and open it. Add OIDC/PKCE, validated v1 endpoints, exact cosine, stable cursor, protected thumbnail and preview responses. | B02, B03, B04 | AC-01, AC-02, AC-06, AC-07 |
| B06 Shared presentation | P0 | The same workflow works in a browser and Windows. Add RCL, typed client, auth adapters, gallery, zoom, fullscreen and UI states. | B05 | AC-02, AC-12 |
| B07 Azure Files | P0 | A user connects an approved Azure Files share. Prove identity and role, scoped listing, versioned reads, bounded source config and incremental scans. | B04 and sandbox approval for live proof | AC-03, AC-05, AC-07 |
| B08 Async recovery | P0 | Indexing resumes after failures without exposing stale results. Implement durable discovery generations, checkpoint/outbox, Service Bus PeekLock, version fencing, cleanup, dead-letter and reconciliation. | B04, B07 | AC-04, AC-05, AC-06, AC-11 |
| B09 Source controls | P1 | A user sees sync progress and can disconnect. Wire settings, jobs, retry visibility, derived-data cleanup and ownership checks in both clients. | B06, B08 | AC-03, AC-05, AC-12 |
| B10 Release delivery | P1 | Operators can deploy and roll back safely. Add Terraform modules, OIDC Actions, migration gate, smoke checks, observability, retention and Chocolatey signing/packaging. | B06, B08 | AC-11, AC-13, AC-16 |
| B11 Release evidence | P0 release gate | Benchmark warm 100,000-image search and index throughput, measure golden-set relevance, cold model start, Azure run cost, and verify scaling and recovery. | B09, B10 | AC-10, AC-11, AC-12, AC-13 |
| B12 HEIC qualification | P1 | Prove Linux decoder licensing, native dependencies, sandboxing, orientation/colour and limits. Add only after the compatibility gate. | B04 | AC-08 |
| B13 Search expansion | P2 | Add image similarity, authenticated original retrieval, structured date/source filters, attribute provenance, FTS/RRF, optional constrained LLM planning and conversations. | B11 | AC-14, AC-15 |
| B14 Providers and platforms | P2 | Qualify Blob source, consent-based import, Google Takeout and Picker policy, Windows iCloud hydration agent, and mobile packaging. | B11 | AC-17 |

## Epic risk controls

- Dependency epic owns the MAUI support window, ONNX export licensing and HEIC compatibility.
- Data and ingestion epics jointly own repeated, reordered and interrupted delivery through real database tests.
- Delivery epic owns minimal permissions, observability spend, job warmup and conservative scaling limits.
- Search expansion epic gates all inferred attributes and external model calls on approved data use and quality tests.
