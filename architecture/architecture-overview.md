# Clicks architecture

Status | Architecture approved on 30 November 2026
---|---
Scope | First working release and the boundaries for subsequent releases
Model | [FINOS CALM 1.2](architecture.calm.json)
Related | [OpenAPI contract](../specs/api/openapi.yaml) · [Data model](../specs/data/data-model.md) · [Threat model](threat-model/threat-model.md)

## System and deployments

A Blazor WebAssembly browser client and a Windows .NET MAUI Blazor Hybrid client share Razor gallery, preview, settings and search components. A typed HTTP client owns API contracts and has separate per-host token and streaming integrations. The browser is hosted as a static app and the signed Windows app is packaged for Chocolatey distribution. Each performs public-client OAuth/OIDC with PKCE. The backend owns the search, model, provider credentials, persistence and ingestion decisions.

The ASP.NET Core Minimal API runs as `photos-api` in an HTTP Azure Container App. `photos-worker` runs in three finite modes. Scheduled discovery enumerates sources and flushes durable outbox rows. Event-driven indexing is triggered by the Service Bus queue and performs bounded work. Scheduled reconciliation republishes stranded outbox work, closes inconsistent jobs and cleans orphaned derivatives. Manual sync records a durable request for discovery to claim. Status progresses asynchronously and remains available through the job API. Worker roles and concurrency are tuned independently from HTTP scaling. The API can scale to zero if cold start is acceptable. Warm p95 measurement excludes cold start, which is measured and reported separately.

PostgreSQL Flexible Server holds job, source, index and ownership state. Private Blob Storage holds derived thumbnails and optional previews. Azure Files is an authorised read-only source and keeps its original images. Local folders are an operator-configured backend development provider using named allowlist profiles bound to authorised owners. An end-user folder picker and Windows sync agent are later features. Source-provider identities and the API and worker data permissions are separated by workload. Azure Container Registry distributes images. Key Vault holds secrets where federation or managed identity cannot eliminate them. Azure Monitor receives redacted OpenTelemetry.

## Dependency boundaries

| Area | Responsibilities |
|---|---|
| Domain | Image identity, location lifecycle, indexing and ownership invariants |
| Application | Search and source use cases and interfaces for index, providers, AI, persistence, messages and derivatives |
| Contracts | Public request and response models and typed error contracts |
| API and Worker | Composition roots, public HTTP or timed/queue entry, authentication or scoped work claims |
| Infrastructure | Npgsql and pgvector, ONNX Runtime, storage providers, queue, image processing and telemetry adapters |
| Clients | Shared Razor interaction patterns, typed API client and host-specific auth and image rendering |

Domain has no framework or port dependency. Application depends on Domain. Infrastructure implements Application ports. API and Worker compose the concrete adapters, with no API-to-Worker code dependency. Clients depend on the typed API client and shared UI, with no references to provider, inference or persistence adapters. Add projects as a feature requires them. Integration and architecture tests protect these dependencies.

## Read paths

1. API validates token issuer, signature, audience, expiry and scope. It maps the verified issuer and subject to an internal tenant and user and opens a transaction bound to that identity. Postgres RLS and the application both enforce ownership.
2. An input-bounded query uses the active CLIP text encoder. L2-normalised image and text embeddings belong to one explicitly versioned encoder pair. SQL sorts by exact cosine distance with image UUID as the tie-breaker. The query applies ownership and active-location rules before ranking. An opaque expiring, integrity-protected cursor is tied to search input, owner, model and owner-visibility revision. Any observable index change increments that revision in the same transaction. A mismatched cursor returns HTTP 409 and requires a new search.
3. The UI progressively retrieves bounded authenticated thumbnails and renders a chosen preview. The API validates an accessible live location on every metadata and binary request. Source disconnect denies new authorisations and index commits and schedules derived-data cleanup. A preview stream authorised before disconnect can finish. Original retrieval is a future authenticated provider read with version checks and a bounded response.
4. Similarity, conversations, structured date/source filters, advanced hybrid retrieval and LLM planning are future capabilities. Similarity reuses the active image vector for an authorised image or a bounded transient upload. Hybrid ranking independently builds lexical and semantic candidate sets after access filters and fuses their ranks with documented weights and windows. A future LLM can propose a schema-validated search plan, while deterministic CLIP search continues through the same authorised query path. Verified and inferred attributes keep explicit provenance. An inferred absence never satisfies a verified exclusion.

## Write paths

Discovery commits observed work, the checkpoint and the matching outbox events as one scoped PostgreSQL transaction. A bounded relay sends the durable event and marks delivery after the send. A crash in between produces safe duplicate delivery. Only complete authorised scans can flag candidates as unseen. Confirm each candidate using an authoritative provider absence check or a provider snapshot with completeness guarantees before committing a tombstone. Permission loss and transient errors leave prior visibility intact until the access or source lifecycle itself is revoked. ETags indicate observed versions and are opaque. An asset's durable generation and the source's lifecycle fence establish ordering, including tombstones. API-approved manual sync controls discovery requests without exposing the job runtime to clients.

The worker warms the model before receiving Service Bus messages. It receives and renews a Peek-Lock, then acquires a unique claim token and scope from the authoritative job record. It checks the active source generation before I/O. Each final state transition uses the current claim token and live lease so a same-generation retry cannot overwrite a replacement claim. Mutating image and location state additionally requires the current source fence and asset generation. It reads the source outside the main write transaction, validates the image and dimensions, hashes SHA-256, extracts allowed metadata, applies EXIF orientation, generates safe thumbnails and produces the CLIP embedding. Image and visual derivatives key by tenant/user and content hash, with derivative format version. Model versions scope vectors separately. The transaction upserts image, location and embedding state and advances the durable work record under these conditions. Only then is the message completed. A retry that loses its claim performs no writes to final state and leaves the message for a current claim or redelivery.

An isolated bounded maintenance claim operation may enumerate eligible internal job or outbox metadata. It exposes only the minimum opaque identifiers needed to establish a fenced strict-owner transaction for actual user records. API roles have no cross-owner claim permissions. A worker must validate authoritative operation, state, scope and lease before relying on any queue payload. Blob puts happen before database commit and are resumable. An active write claim guards staging through commit. Reconciliation takes a cleanup claim, checks aged objects for live references and write claims, and deletes conditionally by the current blob version or ETag. Last-location removal schedules derived-data deletion without removing source originals. Failed or poison messages enter explicit terminal states and dead-letter handling. A bounded operator-authorised replay must validate current source and work generation.

## Cost and scale

Start with CPU CLIP in both workloads. Model artefacts are pinned, verified and staged outside Git. Measure warm search at a 100,000-photo reference library and cold boot separately. Measure filtered recall and latency before adopting HNSW. Connection budgets constrain scale-out because each API or worker replica consumes PostgreSQL connections and inference memory. The one-million-photo target needs a separate benchmark. PostgreSQL, Service Bus and other platform services can generate idle charges even when app replicas stop. Track monthly idle and active budgets before provisioning. Additional paid services require an ADR.

## Architecture views

| View | Focus |
|---|---|
| [System context](diagrams/system-context.md) | Users, original photo sources and identity |
| [Container diagram](diagrams/containers.md) | Clients, API, worker modes and Azure data plane |
| [API components](diagrams/api-components.md) | Authentication, search and read orchestration |
| [Worker components](diagrams/worker-components.md) | Discovery, index and recovery responsibilities |
| [Deployment diagram](diagrams/deployment.md) | Runtime boundaries and supporting infrastructure |
| [Data flows](diagrams/data-flows.md) | Original bytes, derived media and user control |
| [Search sequence](diagrams/search-sequence.md) | Token, inference, query and preview |
| [Indexing sequence](diagrams/indexing-sequence.md) | Source generations, queue completion and recovery |
| [Entity relationship view](diagrams/data-model.md) | Ownership, source links, model versions and future entities |

The CALM model covers the target MVP Azure runtime and its external relationships. Job modes are model nodes deployed in the same Container Apps environment and share the worker image. Component diagrams expand these runtime nodes. Development-only paths and future entities are labelled in their relevant views.

See [architecture decisions](decisions/README.md) and the [validation record](validation.md).
