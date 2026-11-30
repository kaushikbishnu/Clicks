# Implementation roadmap

Architecture and specifications require owner approval before Stage E. The milestones give dependency order. Each phase advances only when the backlog exits have evidence.

| Milestone | Deliverable | Exit condition |
| --- | --- | --- |
| E0 — Qualify dependencies | Linux/Windows compatibility, PostgreSQL vector and RLS, paired model qualification, media and cloud capability spikes | Reproducible SDK/package/native artifact matrix and accepted release gates. Any cloud spend requires explicit approval. |
| E1 — Local vertical slice | One local folder → worker → indexed thumbnail and CLIP vector → one authenticated search → shared Razor gallery and preview | Synthetic fixture indexes twice without duplication, cross-user routes fail closed, same query shows results in web and Windows. Development runs without Docker Desktop. |
| E2 — Harden ingestion and Azure Files | Incremental discovery, Service Bus jobs, safe replacement/unlink, scope-safe streaming, reconciliation | Fault-injection and Azure Files permission/ETag tests pass in a separately approved sandbox. |
| E3 — MVP release validation | Hosted web, Windows package, observability, measured retrieval/cost and recovery | Approved performance baseline, deploy-and-rollback rehearsal, secure delivery gates, and release readiness sign-off. |
| E4 — Product expansion | Hybrid ranking, explicit image similarity, validated conversation planning, new providers, native sync and mobile | Revisit architecture decisions and provider policies before each capability. |

## Test order

Begin with fixtures for normal images, duplicates and tricky orientation. Separate real PostgreSQL/pgvector checks from unit doubles. Add contract and auth regression coverage before cloud adapters. Inject failures around each durable edge before benchmarking outbox/pipeline throughput. Judge retrieval on a labelled, permitted dataset. Capture Precision@K, Recall@K, MRR, warm and cold latency, and indexing throughput. Add a Windows packaging smoke test and cross-client keyboard and screen-reader checks.

## Definition of done

For each story, link requirement and acceptance IDs, agree on the contract and failure cases, add and execute the relevant tests, implement one slice, review privacy/security, update the ADR/specification/CALM when the change warrants it, and record actual outcomes and deviations. For release stories, provide reproducible benchmark inputs, migration compatibility, rollback and smoke evidence. Escalate changes to approved decisions for owner sign-off.
