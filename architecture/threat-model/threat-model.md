# Clicks threat model

Status **Proposed**. Controls and verification below are planned. See the [data flows](../diagrams/data-flows.md) and [security specification](../../specs/security/security-requirements.md).

## Assets and boundaries

| Boundary | Protected assets and access |
|---|---|
| Client to Entra and API | Tokens, identity mapping, natural-language queries, status and authenticated media |
| API/worker to PostgreSQL | Ownership, source configuration, job state, metadata, hashes, search results and embeddings |
| Discovery to Service Bus to worker | Outbox messages, bounded claims, retry and dead-letter state |
| Backend to original providers | Read-only source credentials or workload identity, asset bytes and allowed metadata |
| Backend to private derivative storage | Thumbnails, previews and imported objects where enabled |
| CI and control plane to workloads | Build provenance, Terraform state, registry images and deploy roles |
| Runtime to telemetry | Operational counters, traces and redacted errors |
| Future planner and import integrations | Consent, bounded planner data and revocable provider import authority |

Trust is verified again when crossing each boundary. Original photos, source paths, metadata, embeddings and user queries are private. An authenticated user, another account in the same Entra tenant, a user with stale access, a compromised integration, and a hostile image or metadata producer are all considered.

## STRIDE scenarios

| ID | Area | Scenario | Planned mitigations | Verification |
|---|---|---|---|---|
| TM-01 | Spoofing | A caller submits a token from a different issuer, audience or client scope | Verified issuer/signature/audience/expiry/scope, admin-approved tenant config, PKCE, exact redirects, browser token held in memory where practical. Windows uses system auth browser and OS-protected token cache | Reject expired and incorrect JWT claims, test redirects and account boundaries |
| TM-02 | Elevation and disclosure | A user guesses another image ID, result cursor, source, conversation, job or derived path | Service-side checks, composite owner keys, forced RLS, strict runtime grants, signed scope-bound cursors and uniform inaccessible-ID responses | Cross-user and tenant tests across API and derivative routes, plus future original routes and connection pool safety tests |
| TM-03 | Tampering | Duplicate, forged, reordered or stale work overwrites a newer source version or resurrects deleted media | Broker send/receive role separation, authoritative claim token, active lease and epoch fences, opaque source version recheck, idempotency and generation constraints | Replay and concurrent mutation tests with disconnect and source removal |
| TM-04 | Denial and code risk | Oversized, malicious or compressed files exhaust worker or trigger an unsafe decoder | Allowlisted decoder formats, caps on headers, compressed bytes, pixel/frames, EXIF and working set, isolate worker limits and quarantine permanent failures, patch native codecs | Synthetic malformed and resource-limit fixtures, cancellation and poison-file isolation |
| TM-05 | Disclosure and elevation | A provider path or source config reads arbitrary local or remote resources | Owner-bound server profile aliases, canonical path and resolved-root verification including links and reparse points, restrictive egress and dedicated Azure Files share scope, avoid logging paths | Provider allowlist, traversal and ACL-boundary tests |
| TM-06 | Disclosure | GPS EXIF, cached thumbnails or observability disclose private activity | Allowlisted sensitive metadata, no GPS export by default, stripped derivatives, authenticated streaming with private cache policy, redacted telemetry, short retention | Inspect media metadata, HTTP caching, logs and retention behavior |
| TM-07 | Repudiation | A privileged operator disconnects sources, replays jobs or changes provider settings without evidence | Audit operation, actor, decision and scoped correlation ID with bounded retention, restrict replay and staff roles | Audit acceptance tests and authorised replay runbook |
| TM-08 | Tampering and elevation | Model or package dependency is replaced or pipeline can publish from unreviewed work | Verify model artefact checksum and licence, pin tools and dependencies, scan images and packages, federate deploy identity with protected environments, record provenance | Tampered checksum unit test, approval rules and policy checks |
| TM-09 | Disclosure and elevation | Future planner accepts hostile content or attempts arbitrary side effects | Treat external text as data, constrained schema with allowlisted filters and caps, validate plan outside inference, no SQL or storage tools, scope owner in application, deterministic bypass | Injection corpus and invalid plans, planner outage and cross-user tests |
| TM-10 | Denial and disclosure | Search, preview or queue activity consumes downstream capacity or reveals other owners through side effects | Per-user and per-route limits, caps on query length, output, image sizes and model concurrency, bounded job batches, queue backoff, redacted metrics | Abusive volume tests, cost and scaling tests, deny cross-owner counter disclosure |
| TM-11 | Disclosure and data lifetime | Derived blobs remain reachable or retained after source access is removed | Revoke new authorisations and commits at source fence, require current authorised location when starting streams, schedule deletion, reconcile reference and leases, document backup expiry and restore-retombstone handling | Delete and replay tests, backup restoration runbook review |

## Residual risk and sign-off

- Azure Files backup intent bypasses SMB ACLs. Source deployment remains gated on verified share boundaries, least-privilege role and supported REST operations.
- Native image processors need dependency and runtime evaluation. HEIC release status remains tied to the decoder spike.
- Approve retention durations and data residency after user, environment and jurisdiction decisions. Preserve private-data redaction under both normal and degraded operation.
- PostgreSQL administrator and managed-cloud access are privileged paths. Separate runtime and migration identities, audit administrative access and scope recovery access.
- Document security and privacy test evidence before MVP release. Escalate findings about cross-user disclosure, unsafe image handling, or unauthorised source access as release blockers.
