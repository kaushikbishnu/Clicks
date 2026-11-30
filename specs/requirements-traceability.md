# Requirements traceability

Acceptance references point to [acceptance criteria](acceptance/acceptance-criteria.md). Backlog references point to the [development backlog](../docs/development-backlog.md). Test names indicate planned evidence.

| Requirement | Acceptance | Backlog | Planned evidence |
| --- | --- | --- | --- |
| PR-01 | AC-01, AC-05, AC-06 | B05, B08 | Search acceptance and ownership regression |
| PR-02 | AC-02, AC-12 | B06 | Shared component and client smoke tests |
| PR-03 | AC-01, AC-02, AC-12 | B04–B06, B11 | MVP scope and feature contract review |
| FR-01 | AC-01, AC-10 | B05, B11 | API search and labelled search dataset |
| FR-02 | AC-02, AC-07 | B05, B06 | Shared component and asset authorization tests |
| FR-03 | AC-03, AC-05 | B07, B09 | Provider integration and settings acceptance |
| FR-04 | AC-03, AC-04, AC-05 | B04, B07, B08 | Provider paging, stale checkpoint and scan tests |
| FR-05 | AC-04, AC-08, AC-11 | B04, B08, B12 | Idempotency, preprocessing and failure injection |
| FR-06 | AC-04, AC-05 | B08, B09 | Version fencing and unlink recovery |
| FR-07 | AC-01, AC-14 | B05, B13 | Filter, FTS, exact recall and hybrid ranking tests |
| FR-08 | AC-14 | B13 | Similarity authorization and quality tests |
| FR-09 | AC-15 | B13 | Planner schema, conversation and fallback tests |
| FR-10 | AC-17 | B14 | Provider import capability and policy evidence |
| NF-01 | AC-10 | B11 | Reference workload latency and capacity benchmark |
| NF-02 | AC-10, AC-14 | B11, B13 | Golden set metrics |
| NF-03 | AC-08, AC-11 | B04, B08, B12 | Resource bounds and queue throughput |
| NF-04 | AC-11, AC-13 | B08, B10, B11 | Recovery, operations and cost evidence |
| NF-05 | AC-02, AC-12 | B06, B11 | Keyboard, screen-reader and cross-client smoke |
| SE-01 | AC-06, AC-07 | B03, B05 | OIDC and invalid token tests |
| SE-02 | AC-06, AC-07 | B03, B05, B07 | Real PostgreSQL RLS and HTTP isolation |
| SE-03 | AC-05, AC-07, AC-13 | B07–B10 | Provider denies, restricted assets and retention |
| SE-04 | AC-01, AC-07, AC-08 | B04, B05, B07, B12 | API validation and hostile input fixtures |
| SE-05 | AC-13, AC-16 | B10 | Secret scans and telemetry checks |
| SE-06 | AC-09, AC-16 | B02, B10 | Artefact integrity, attestations and scan checks |
| SE-07 | AC-15 | B13 | Planner injection, schema and fallback tests |
| DA-01 | AC-04, AC-06 | B03, B04 | Scoped uniqueness and referential integrity |
| DA-02 | AC-01, AC-09 | B02, B03, B05 | Model version and vector parity tests |
| DA-03 | AC-04, AC-05, AC-11 | B04, B08 | Commit edge and blob cleanup failure injection |
| DA-04 | AC-05, AC-13 | B08–B10 | Retention and unlink behavior |
| PV-01 | AC-03, AC-17 | B04, B07, B14 | Provider capability contract |
| PV-02 | AC-03, AC-07 | B04, B07 | Local and Azure Files permission and stream tests |
| PV-03 | AC-17 | B14 | Policy and provider verification |
| AI-01 | AC-09 | B02 | Reference parity and manifest review |
| AI-02 | AC-01, AC-09, AC-10 | B02, B05, B11 | Preprocessing and paired embeddings |
| AI-03 | AC-10, AC-14, AC-15 | B11, B13 | Golden tests, ranking and planner fallback |
| DP-01 | AC-11, AC-12 | B01, B08, B10 | [API health contract tests](../tests/Clicks.ContractTests/HealthContractTests.cs), plus planned runtime and separate scaling tests |
| DP-02 | AC-13, AC-16 | B10 | Terraform, migration, credential-free gates |
| DP-03 | AC-11, AC-13 | B10, B11 | Rollback, budget and runbook drill |
