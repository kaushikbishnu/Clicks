# Data model specification

Status: proposed. Store UTC instants as timestamptz, identifiers as UUID, and hashes as 32-byte bytea. All owned data includes a tenant_id and user_id and uses composite ownership foreign keys. Logical tenant and user IDs come from the application identity mapping.

| ID | Requirement |
|---|---|
| DA-01 | Model one image per owner-scoped SHA-256 byte hash, with multiple distinct source locations and independent source lifecycle. |
| DA-02 | Store the embedding and model manifest separately, migrate schema under a dedicated role, and change model versions by verified backfill and atomic switching. |
| DA-03 | Use monotonic event generations, an outbox and conditional writes to make asynchronous work replayable. Reconcile orphaned blobs without racing live writers. |
| DA-04 | Apply ownership RLS, minimise sensitive metadata and preserve retention and deletion state in backups and restored environments. |

| Relation | Key fields and constraints |
|---|---|
| Tenants | id, status, created_at |
| Users | tenant_id, id, issuer, subject, status, created_at. Resolve validated issuer and subject through a unique identity mapping. |
| Sources | scoped id, provider, owner-approved connection binding, root key, status, source epoch, created_at, modified_at. Configuration contains server-owned aliases. |
| Images | scoped id, sha256, byte_length, MIME, width, height, state, created_at, modified_at. Unique owner-scope hash. |
| ImageLocations | scoped id, image_id, source_id, external_asset_id, source_version, event_generation, seen_scan_id, filename, state, created_at, modified_at. Unique owner/source/external ID. Record filename and capture provenance separately from content. |
| ImageMetadata | scoped image_id, nullable capture UTC instant and local civil timestamp, timezone origin, orientation, camera make/model, allowlisted EXIF, restricted optional GPS and provenance, optional description and tags. |
| ImageDerivatives | scoped image_id, derivative kind, pipeline version, private object key, digest, size, state. Unique image/kind/pipeline version. |
| ImageEmbeddings | scoped image_id, model_version_id, vector, created_at. Unique image/model. Validate finite CPU-produced normalized vectors. First CLIP model uses dimension 512 after artifact qualification. |
| ModelVersions | id, model family, encoder, tokenizer and preprocessing hashes, dimensions, normalisation and metric, manifest, approval status. Global read-only catalogue for runtime. |
| OwnerIndexState | owner scope, active model version, published visibility revision, modified_at. |
| IndexingJobs | scoped id, source_id, status, kind, requested_at, attempt, pending/indexed/failed counts, lease expiry, redacted error code. |
| AssetWork | scoped source_id, external_asset_id, event_generation, job_id, source epoch, idempotency key, state, attempts, lease expiry, lease fence. Unique idempotency key per owner. |
| SynchronisationCheckpoints | scoped source_id, scan_id, completed generation, continuation marker, provider cursor if supported, state. Protect cursor if sensitive. |
| Outbox | scoped id and work reference, state, retry_at, attempts, lease expiry, lease fence, opaque message payload. |
| Conversations | scoped id, status, created_at, expires_at. Post-MVP. |
| ConversationMessages | scoped conversation_id and sequence, role, bounded content, plan version, created_at. Post-MVP. |
| SearchHistory | scoped id, optional conversation_id, query/plan kept only when enabled, outcome metadata, expires_at. Post-MVP. MVP metrics use aggregated anonymous dimensions. |

## Persistence and indexes

Start with exact cosine in pgvector under owner and model predicates. Index active location source/scope, metadata capture time, work-state scheduling, outbox due time, and model ownership using B-tree indexes. Future full-text uses bounded, language-configured tsvector and GIN. HNSW requires proved CPU/recall benefit, including selective owner/source predicates. Consider model-specific tables or partial indexes for mixed dimensions after measuring. Verify vector allow-listing and extension creation in the target Flexible Server region/version. Use forward-compatible, reviewed migrations with expand/contract operations for breaking changes.

Use parameterised queries and database-owned invariants. Set owner scope transaction-locally on each connection. Enforce USING and WITH CHECK under RLS. Force RLS on owned tables and deny runtime table ownership and BYPASSRLS. Runtime transactions missing scope must fail closed. Cross-owner scheduler enumeration uses a narrowly scoped job-claim interface returning opaque work references. Resolve job ownership authoritatively, then access photo data separately under that owner scope. Test pooled connection reuse and concurrent role separation.

## Recovery and lifecycle

Before a tombstone, verify a prior unseen path is definitively absent via point lookup, a qualified snapshot, or an authoritative deletion feed. If the scan was partial, its unseen set is invalid. If the point check is denied or transient, defer the decision.

Discovery checkpoint and outbox work commit together. Publish at least once using idempotent work identity. Scope, source epoch, event generation, provider version and current unexpired lease fence guard late writes. Rotate the fence on every acquisition, even for the same generation. Publishing and cleanup claims also use unique fences. A stale publisher may repeat a send but cannot change the authoritative outbox state. Derived object keys are deterministic per scope, content and pipeline version, with staged writes and conditional object operations. Claim generation write lease before blob upload. Before deletion, reconciliation checks age, live write claims and committed references under a cleanup claim, then deletes conditionally by object version or ETag to avoid deleting a replacement. Database writes never hold transactions during provider I/O or model inference. Source deletion prevents new reads and late publication immediately, then garbage-collects unreferenced owner data after a defined grace period. A previously authorised in-flight stream may finish. On recovery, replay deletions newer than the restored point before restoring access.

Model roll-forward requires a per-owner backfill, measured coverage, matched query encoder availability in API and worker, and one active version per search. Preserve old embeddings for a time-limited rollback, then expire them.
