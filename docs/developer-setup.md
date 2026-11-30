# Developer setup

## Kickoff

Read the [architecture](../architecture/architecture-overview.md) and [backlog](development-backlog.md).

## Run the API foundation

Install the .NET SDK selected by [global.json](../global.json). The API and contract tests can run locally without Docker, Azure, PostgreSQL, or model artifacts at this stage. From the repository root:

```sh
dotnet restore Clicks.sln --locked-mode
dotnet build Clicks.sln --no-restore
dotnet test Clicks.sln --no-build
dotnet run --project src/Services/Clicks.Api --no-build -- --urls http://127.0.0.1:5080
```

Open [liveness](http://127.0.0.1:5080/health/live) to check that the process responds. [Readiness](http://127.0.0.1:5080/health/ready) returns HTTP 503 until the required data and model checks are implemented. The contract tests cover both responses.

## Local search vertical slice

1. Install the approved .NET 10 SDK, Git and access to PostgreSQL with pgvector. On Windows install the compatible MAUI workload and WebView2 Runtime. Use Linux or Windows for backend and web development. Record versions from `dotnet --info` and `dotnet workload list` before pinning.
2. Configure a dedicated disposable PostgreSQL database. A native PostgreSQL installation with pgvector or an approved remote test database works. Bootstrap `vector` with a migration principal and grant separate application runtime roles. Put connection details in user-secrets or injected environment variables. Use the fixture DB only for test data and prove the app runtime identity cannot bypass RLS.
3. Fetch the model only after qualification. Store model graphs, tokenizer and preprocessing manifest in a developer-local directory outside Git. Verify both model and tokenizer SHA-256 digests during provisioning and on startup. Keep model inference replaceable by deterministic test adapters for fast suites.
4. Populate a read-only local source root with synthetic fixtures. Register that root in backend configuration. Bind a development identity only for explicitly isolated local runs and use real OIDC test identities for authorization acceptance. Azure Files testing requires an approved disposable share and scoped identity.
5. Run `dotnet restore`, `dotnet build` and `dotnet test` from the project root after solution setup. Start API, worker and Web projects with `dotnet run --project <project-path>` using the documented launch profiles added by the slice. Build the Windows client on a Windows host. Optional Aspire orchestration may use existing dependencies.

## Release toolchain

Build and test on Linux and Windows GitHub Actions runners. Use OCI export or a hosted build to produce Linux image digests without Docker Desktop. Validate the base image against ONNX and any media decoder native libraries. Scan packages and images, publish signed or attestable artifacts, and review Terraform plans before an approved apply. Stage migrations as backward-compatible expand/contract steps with a distinct migration role. Switch traffic back to a compatible revision on failure and verify queued message compatibility. Test clean install, upgrade, uninstall and launch before publishing the Chocolatey package. Consider MSIX separately.

## PostgreSQL search schema smoke test

From the repository root, point at a fresh disposable PostgreSQL cluster with
the pgvector extension files installed. Use the cluster administrator for the
smoke test. It applies the migration, creates runtime roles, and exercises the
same parameterised search SQL that the API integration will use.

```sh
psql -X --dbname "$CLICKS_QUALIFICATION_DATABASE" -f tests/Postgres/search_index.sql
```

Use a fresh cluster each time because the migration creates cluster-level runtime
roles. Production migration credentials and runtime logins are separate. The
API runtime group has read access and the worker runtime group can write
scoped index rows. The caller must resolve verified request identity and set the
internal owner scope transaction-locally before querying.
