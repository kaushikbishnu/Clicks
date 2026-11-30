# Functional requirements

Status: proposed. MVP uses CLIP alone.

| ID | Release | Requirement |
|---|---|---|
| FR-01 | MVP | Accept a nonempty text query, create its CLIP embedding in the API, search the current model version and owner scope by cosine distance and return a bounded page. Order equal distances by image UUID. |
| FR-02 | MVP | Provide image preview, scrollable thumbnails, bottom search input, keyboard previous/next, zoom, fullscreen, source indicators, result count, and loading, empty and error states. Retry transient thumbnail failures independently. |
| FR-03 | MVP | Settings list approved sources and indexed folders, show queued/running/terminal jobs and failure counts, start synchronisation, disconnect sources and expose available AI capabilities. Persist user display preferences locally per platform. |
| FR-04 | MVP | Walk source pages within approved roots. Track versions by provider, with durable discovery state, a transactional outbox and per-source scan generations. A completed live scan identifies unseen deletion candidates. Confirm each candidate absent with an authoritative point lookup or use an authoritative snapshot or deletion feed before tombstoning. |
| FR-05 | MVP | Validate permissions and bytes, bound resource use, hash original bytes, decode, apply orientation, generate thumbnail, embed, persist, and settle queue delivery. Reprocessing, concurrent copies, stale updates and process interruption must converge. |
| FR-06 | MVP | Reconcile stale jobs and orphaned derived objects. Disconnect denies new access and new publication, queues cleanup and retains references still accessible from a different authorised source. An already authorised in-flight preview may finish. Preserve upstream originals. |
| FR-07 | Future | Add explicit source/capture-date filters, camera, verified location, dimensions, type and attributes. Add ranked full-text search over filename, tags and descriptions. |
| FR-08 | Future | Find similar images from an authorised existing image or bounded upload. Use matching model versions, optional self-exclusion and the same owner restrictions as text search. |
| FR-09 | Future | Retain owner-scoped conversations and resolve follow-ups into a validated SearchPlan. Provide deterministic CLIP fallback. |
| FR-10 | Future | Support Blob Storage, user-authorised local/iCloud transfer and Google Takeout or Picker as permitted. Report per-item failures and keep clear provenance. |

## Search semantics

Future filters use AND across filter categories and OR within selected sources. Date filters use inclusive lower and exclusive upper UTC bounds. EXIF without offset is retained separately. It participates after date interpretation under an explicit source timezone setting. Unknown capture time is excluded from date-constrained searches. Source selection is evaluated against active authorised locations, and only matching source references appear on a filtered result. Search returns one result per owner-scoped image.

Use exact cosine for MVP. The opaque, authenticated, expiring cursor binds caller, query, page limit, active model version, published index revision, and last distance/UUID. Invalidate it when the published owner index visibility revision changes, including disconnect, and return 409 with restart guidance. Store the revision and query comparisons in a consistent read transaction. Total count means all eligible embeddings, independent of relevance. Future filtered pagination binds the effective filter plan. Search can rank eligible but visually weak photographs. Define thresholds based on benchmark evidence before adding a relevance cutoff. Future ranking first applies mandatory filters to each retrieval leg, then uses RRF with a documented constant and deterministic tie-breaker. Never add raw full-text and cosine values.

## Indexing and change handling

1. Discovery records observations, outbox work and checkpoint together. User-triggered synchronisation persists a run request for the next discovery cycle. Duplicate requests coalesce while active.
2. A durable publisher sends versioned references and work identifiers through Service Bus. Duplicate sends and expired message locks are expected. Warm ONNX before taking a queue lock. Independently budget the job execution deadline, the Service Bus message lock and its renewal, and the database work claim.
3. Worker rechecks job source, version and permissions. Validate provider revision before decoding and again where required before promotion.
4. Perform bounded image decoding, orientation correction, derivative upload and inference outside database transactions. Reuse committed content embeddings where scope, model and pipeline permit.
5. Commit active location, metadata, embedding reference and terminal processing state only if the source remains active and the event generation and current lease fence still match and the lease is unexpired. Change the lease fence each time the same event is reclaimed. Complete message after commit. Retry temporary errors under a bounded budget and isolate poison items. Put unresolved terminal infrastructure failures in the dead-letter queue using a redacted reason code.
6. Reconciliation restores job visibility, finds stuck outbox work and unreferenced staged derivatives, and schedules retries of explicitly eligible work. Live pagination is not a snapshot. An interrupted, unauthorised or truncated listing cannot establish a deletion. A denied or transient point result defers the candidate.

## Planned query planner

The future SearchPlan schema in [OpenAPI](../api/openapi.yaml) contains semantic text, bounded keywords, typed metadata filters, source IDs, typed exclusions, sort order, result limit, and a server-generated reference to owner-scoped conversation context. Start with explicit user constraints, then validated planner changes. If the planner fails schema validation or becomes unavailable, reuse the last valid plan only with deterministic follow-up parsing for supported operations, or ask the user to restate. Plain text search remains available. The planner output is validated before the backend injects conversationContext and independently authorises filters and source IDs. Label inferred attributes and abstain on unknown values for strict exclusions. For “exclude people,” unknown is distinct from a verified zero.
