# ADR-003 · Enforce ownership in the API, worker and database

**Status** Proposed.

**Context.** Photos, metadata, search queries and derived vectors are private. Entra identity is distinct from Clicks ownership.

**Decision.** Public clients use OAuth authorization code with PKCE. The API verifies JWTs and resolves the verified issuer and subject to an internal tenant and user. Use composite ownership keys, transaction-scoped identity, forced RLS and non-owner runtime roles without BYPASSRLS. Missing scope fails closed. Derive worker scope from the authoritative job lease, never a tenant supplied in a queue message. Isolate a constrained maintenance claim operation from user-record access. Use authenticated streaming for MVP thumbnails and previews and check current source access and live references before serving. Source disconnect blocks new authorisations, while an in-flight response may finish. Original retrieval is planned after MVP. Avoid public blob access, resource enumeration and user information in caches, URLs or telemetry.

**Alternatives considered.** App-only ownership cannot contain an omitted filter. Browser-accessible shared URLs complicate revocation and are deferred.

**Consequences.** Streaming shares API throughput and needs cancellation, byte limits and verification. RLS and pooled connections require tests covering missing and mismatched context, concurrent requests and migration/runtime role separation. Record the Entra account type, authority, registrations and exact desktop redirect before the auth slice.
