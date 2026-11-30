# ADR-006 · Use serverless workload compute and federated deployment

**Status** Proposed. Azure deployment and charges require separate approval.

**Context.** The design targets low idle costs, independent scaling and a non-Docker Desktop developer path.

**Decision.** Use Azure Container Apps HTTP and Job execution, Azure Static Web Apps for the WASM client, ACR for images, PostgreSQL Flexible Server with pgvector, Service Bus, Blob Storage, Key Vault, Entra and Azure Monitor. Use least-privilege managed identities, modular Terraform and GitHub Actions workload identity federation. Build SDK OCI archives or use hosted Linux and Windows runners. Use preconfigured PostgreSQL with pgvector or a separately authorised dev environment for integration testing. Keep Aspire optional.

**Alternatives considered.** AKS adds platform administration and baseline cost. Development can use native .NET processes rather than requiring a local container runtime.

**Consequences.** Persistent PostgreSQL, Service Bus, registry, storage and telemetry have charges independent of app replica count. Verify consumption profile memory, queue polling, execution time, connection budget, quota and metric retention. Record expected idle and active usage before deployment. Apply backwards-compatible migrations before switching the API and worker versions, preserve prior images, and isolate any breaking migration behind a tested recovery plan.
