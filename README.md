# Clicks

Clicks is a proposed private photograph search application. A Blazor WebAssembly client and a Windows MAUI Blazor Hybrid client share Razor components. A .NET 10 Linux API and worker index photographs where they already live, and use paired CLIP encoders and PostgreSQL with pgvector for search.

**Status** — Architecture approved on 30 November 2026. The first implementation increment adds a .NET 10 solution and the API health contract. See [developer setup](docs/developer-setup.md) to run it. The local search vertical slice follows dependency qualification.

See [Azure dev deployment](deploy/azure/README.md) for CI/CD, ARM bootstrap and rollback.

## Scope

The MVP covers local development folders and dedicated Azure Files shares, incremental indexing, thumbnails, text-to-image search, authenticated previews and per-user isolation. Authenticated original retrieval and structured metadata filters are designed for a later release. The initial format baseline is JPEG and PNG. HEIC is subject to a decoder qualification gate. The Azure design uses two images for the API and worker, with scheduled discovery and reconciliation and event-driven indexing.

## Review order

1. [Discovery and official documentation](docs/stack-validation.md)
2. [Architecture overview](architecture/architecture-overview.md), [CALM model](architecture/architecture.calm.json), [diagrams](architecture/diagrams/), [ADRs](architecture/decisions/) and [threat model](architecture/threat-model/threat-model.md)
3. [Product requirements](specs/product/product-requirements.md), [functional requirements](specs/functional/functional-requirements.md), [performance targets](specs/non-functional/non-functional-requirements.md), [API contract](specs/api/openapi.yaml), [data model](specs/data/data-model.md), [security](specs/security/security-requirements.md), [provider specification](specs/providers/image-providers.md), [AI inference](specs/ai/inference.md), [deployment](specs/deployment/deployment-specification.md) and [acceptance criteria](specs/acceptance/acceptance-criteria.md)
4. [Requirements traceability](specs/requirements-traceability.md), [roadmap](docs/implementation-roadmap.md), [backlog](docs/development-backlog.md), [developer setup](docs/developer-setup.md), [risks and assumptions](docs/risks-and-assumptions.md), [independent review](docs/architecture-review.md), and [file index](docs/file-index.md)
5. [Copilot instructions](.github/copilot-instructions.md), [custom agents](.github/agents/) and [reusable prompts](.github/prompts/)

## Planned solution layout

| Path | Projects / contents |
| --- | --- |
| `src/Clients/` | Clicks.Web, Clicks.Maui, Clicks.SharedUI, Clicks.ApiClient. Clicks.SyncAgent follows only after provider approval. |
| `src/Services/` | Clicks.Api, Clicks.Worker |
| `src/Core/` | Clicks.Domain, Clicks.Application, Clicks.Contracts. Add a separate project when a boundary has users. |
| `src/Infrastructure/` | Clicks.Persistence, Clicks.Embeddings, Clicks.Providers, Clicks.Messaging when the queue is introduced. Clicks.LLM follows only after planner approval. |
| `tests/` | UnitTests, IntegrationTests, ArchitectureTests, ContractTests, SecurityTests, SearchQualityTests as each suite becomes relevant |
| `deploy/` | `terraform/`, `containers/`, `chocolatey/` when corresponding release tasks begin |
| Root | Clicks.sln, Directory.Build.props, Directory.Packages.props, global.json during the first slice |

Domain is framework-independent. Application owns use cases and ports. Infrastructure implements ports. Hosts compose workloads. Clients depend on contracts and shared presentation only. Linux CI builds backend and web. Windows CI builds and exercises MAUI. Pin dependency and SDK versions after checking the selected tuple on both runners.

Approval covers the proposed scope and specifications. Live Azure testing or provisioning requires explicit approval for cost.
