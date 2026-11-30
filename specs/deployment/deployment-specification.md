# Deployment specification

Status: proposed. Provisioning requires explicit approval.

| ID | Requirement |
|---|---|
| DP-01 | Run one HTTP Container App and worker Container Apps Jobs on Linux using two versioned images. Deploy the standalone WASM assets to Static Web Apps and distribute the Windows build independently. |
| DP-02 | Plan modular Terraform, workload identity federation, signed artifacts, security scans, staged migrations and deployment gates. |
| DP-03 | Measure cost and cold starts, document rollback and exercise smoke and recovery tests before production. |

| Workload | Runtime and trigger |
|---|---|
| photos-api | Public HTTPS Container App with JWT authorisation, HTTP autoscaling, and selectable minimum 0 or 1 based on measured cold latency. |
| photos-worker discovery | Scheduled Container Apps Job. Claims pending sync requests and periodic scans. Flushes due outbox work before and after scans. |
| photos-worker indexing | Event-driven Container Apps Job using Service Bus queue and scaler managed identity. Warm ONNX before receiving a queue message. Process a bounded batch under separate execution, Service Bus lock/renewal and database claim budgets, then exit. |
| photos-worker reconciliation | Scheduled Container Apps Job for cleanup, outbox repairs, stale claims and optional validated redrive. |
| Browser | Standalone Blazor WASM static deployment with navigation fallback. Obtain Entra access tokens and call ACA directly under exact-origin CORS. |
| Windows | MAUI Blazor Hybrid app built and smoke-tested on Windows. Distribute signed Chocolatey package, considering MSIX if needed. |
| Data | PostgreSQL Flexible Server with allow-listed vector extension, private Blob derivatives, dedicated Azure Files read-only source scopes, and Service Bus. |


## Azure dev deployment increment

The initial Clicks API CI/CD uses GitHub Actions, Azure CLI and ARM JSON templates. See [Azure dev deployment](../../deploy/azure/README.md) for OIDC bootstrap, image promotion by digest and rollback. The broader environment, workload and release gates below still apply to subsequent increments.

## Platform and release plan

Terraform module plan covers resource groups, ACA jobs and environment, ACR, PostgreSQL, Service Bus, storage, Key Vault, identities and role assignments, Azure Monitor, and Static Web Apps. Use isolated development/production state, managed access, reviewed per-environment plans and GitHub Actions OIDC federation with deployment gates. Bootstrap federation and state storage under a separate approval. Validate the Static Web Apps publishing path separately. The documented identity-token deployment flow includes a deployment token, so prove a nonpersistent supported credential path or request approval for a narrowly scoped, rotated SWA deployment-token exception before enabling publishing. CI uses Linux and Windows runners, real pgvector integration, static analysis, dependency scans, image and Terraform scans, and pinned actions. OCI builds run on CI or approved registries. Use SDK publish to OCI archive where appropriate. Model and decoder native dependencies may justify multi-stage Dockerfiles in CI. Developers can run app processes and a configured PostgreSQL server without an OCI runtime.

Plan expand/contract migrations as independent gated jobs with a dedicated database role. Deploy backwards-compatible API/worker revisions using immutable image digests. Ensure queue schema support across version overlap. Roll back API traffic and job templates together when contract changes affect both. Preserve previous model manifests for validated rollback. Verify rollback restores both data plane and RLS before completing a deployment. Smoke tests use only synthetic fixtures and verify API readiness, sign-in, source scan, embedding search, image preview and denied cross-user access. A successful health probe is insufficient on its own.

Estimate production idle cost for PostgreSQL, Service Bus, container registry, logging, Key Vault requests, storage, networking and any minimum API replicas. ACA may idle at zero and still incur costs through other services. Cap execution, connections, retention and redrive before launch. Choose deployment region, tiers and private networking only after validating identity and provider paths and reviewing a cost estimate.

Primary references: [Container Apps jobs](https://learn.microsoft.com/azure/container-apps/jobs), [Azure PostgreSQL extensions](https://learn.microsoft.com/en-us/azure/postgresql/extensions/how-to-allow-extensions), [SDK container publishing](https://learn.microsoft.com/dotnet/core/containers/sdk-publish), [Azure Terraform OIDC deployment](https://learn.microsoft.com/en-us/samples/azure-samples/github-terraform-oidc-ci-cd/github-terraform-oidc-ci-cd/).
