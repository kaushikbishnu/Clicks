# Risks and assumptions

| ID | Risk or decision | Proposed treatment and evidence needed |
| --- | --- | --- |
| R-01 | MAUI 10 support ends 11 May 2027 | Use approved .NET 10 and MAUI 10 for kickoff. Schedule desktop uplift before end of support or agree a new client version if launch crosses the deadline. [MAUI lifecycle](https://dotnet.microsoft.com/en-us/platform/support/policy/maui) |
| R-02 | Paired ONNX package, licensing, native compatibility and memory are unresolved | Compare image and text embeddings to a pinned reference using synthetic fixtures. Approve licence, provenance, manifests and digests before installing artifacts. |
| R-03 | Azure Files REST backup intent bypasses share child ACLs | Dedicated classic SMB shares, share-scoped read role, admin-registered roots, reject arbitrary hosts and assert read/deny behavior with managed identities. |
| R-04 | Files may change during paginated discovery, inference or download | Treat checkpoints and ETags as opaque, verify ETags, fence stale writes and deletes. Establish a safe strategy for incomplete/moving scan and last-location removal. |
| R-05 | Worker startup and locking can dominate large initial scans | Warm runtime before receiving; bound job drain, processing time, concurrency, renewals and DLQ replay. Benchmark batch vs per-execution costs and queue latency before scaling. |
| R-06 | Hosted p95 and Azure idle cost are unknown | Separate warm/cold reports. Measure exact search first. PostgreSQL, registry, Service Bus, storage and monitoring can cost money independently of API replicas. Price chosen tiers, guard ingestion and logs, and approve budget before provisioning. |
| R-07 | Google Photos Picker could be disallowed for this use case | Require an affirmative policy go decision for product category, derivatives and retention. Keep user-supplied Takeout separate. [Google Photos policy](https://developers.google.com/photos/support/api-policy) |
| R-08 | iCloud for Windows file hydration can cause downloads and disk use | Design explicit folder consent and hydration limits. Treat client removal as a change in location availability. Upload only explicitly authorized copies. |
| R-09 | HEIC and Windows auth behavior need qualification | JPEG/PNG first. Gate HEIC on Linux decode stability, licence and bounds. Test Entra tenant choice and Windows system browser redirects before release. |
| R-10 | Sources, derived data and previews contain personal information | Default to private mediated streams, strict tenant/owner scope, redacted traces, bounded retention and verified source unlink. Confirm jurisdiction and backup retention before production. |
| R-11 | Git and cloud setup were absent in kickoff workspace | A standalone starter folder is provided. Select a Git remote, .NET toolchain, Azure target region and test environments during implementation planning. |
| R-12 | App role and background job claim path need least privilege proof | Separate principal/bootstrap, migration, request and job responsibilities. Verify transaction-local context and negative cases for malformed queue messages, unauthorized direct reads and connection reuse. |
| R-13 | Static Web Apps deployment identity and private API connectivity differ by deployment design | Validate the chosen SKU, CORS, frontend release auth and private backend dependency networking before pinning Terraform. Record any deployment-auth exception for approval. |
| R-14 | Exact vectors at 100K and filtered HNSW at future scale differ | Use exact order with deterministic tiebreaker for MVP. Use a bounded cursor and compatibility version. Test HNSW recall and filter ordering before introducing ANN. |

## Review decisions

Approve the dedicated-share Azure Files scope, JPEG/PNG-first qualification sequence and split warm/cold latency measurement. Select a production region, identity tenant type, retention settings and monthly budget with the deployment plan. These details can stay configurable while implementing the approved local slice.
