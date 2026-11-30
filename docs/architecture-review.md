# Independent architecture review

**Disposition — ready for owner approval.** The proposed local vertical slice covers one authorised source, one ingestion path, CLIP text-to-image retrieval and a shared preview. Confirm the staged scope and the dependency qualification gates before implementation. Release and cloud provisioning approvals are separate.

The review compared the architecture, ADRs, diagrams, threat model, OpenAPI contract, requirements, backlog and Copilot configuration with the kickoff brief. It reconciled the MVP boundaries around protected previews, future original downloads and future structured filters. It also checked that the design and acceptance criteria agree on invalidating a stale search cursor, accepting an already authorised in-flight preview, and fencing a worker that finishes after its lease was replaced.

## Engineering gates

| Finding | Impact and evidence required |
| --- | --- |
| Azure Files authorisation | Release blocker for Azure Files. Backup intent bypasses file and directory ACLs. Scope the privileged reader to approved dedicated classic SMB shares and bind source aliases to their owners. Verify denial of unregistered roots, other shares and writes. Verify list and read ETags and concurrent file changes. A completed live enumeration can move under a concurrent rename. Confirm provider absence before tombstoning an unseen location. See AC-05 and AC-07. [Azure Files OAuth over REST](https://learn.microsoft.com/en-us/azure/storage/files/authorize-oauth-rest) |
| Ingestion races | Release blocker. Test duplicate delivery, old attempts finishing after a replacement lease claims the same work, and crashes around publish, upload, commit and acknowledgement. Confirm the current claim token, source epoch and event generation at publication. Protect live references and replacement objects from stale cleanup. See AC-04, AC-05 and AC-11. |
| Ownership and revocation | Release blocker. Test forced RLS with real pooled PostgreSQL connections, non-owner runtime roles and missing scope. Verify maintenance claims cannot expose other owners' user records. Reject new reads immediately after application disconnect. Exercise the proposed behavior that a bounded preview authorised before disconnect may finish. See AC-05 through AC-07. [PostgreSQL row security](https://www.postgresql.org/docs/current/ddl-rowsecurity.html) |
| Paired model and image decoder | Qualification gate. Pin an auditable encoder, tokenizer and preprocessing bundle, verify provenance and licences, and measure Linux CPU model warmup before jobs acquire broker locks. HEIC requires its own Linux decoder, licence, orientation and bounded-resource tests. See AC-08, AC-09 and AC-11. |
| Search and hosting cost | Release gate. Measure exact cosine at 100,000 visible images under the specified workload and report cold runs separately. Add filtered HNSW only after testing recall against exact results. Record queue lag, concurrent ingestion, scaling limits and baseline Azure charges. See AC-10, AC-11 and AC-13. |
| Identity and delivery | Qualification gate. Verify the same test account resolves to one owner from both clients and exercise the native redirect. Prove the deployment credentials and rollback path. Microsoft’s example for Static Web Apps accepts a GitHub OIDC token and also supplies an app deployment token. Validate the selected publication flow separately from Terraform federation. An exception for an app deployment token requires approval. Track the separate MAUI support window. See AC-06, AC-12 and AC-16. [Static Web Apps deployment configuration](https://learn.microsoft.com/en-us/azure/static-web-apps/build-configuration?tabs=github-actions) |
| Later photo providers | Google Picker requires an affirmative product-policy decision, including review of thumbnails, embeddings and retention. User-provided Takeout is a separate import path. Qualify Windows iCloud placeholder hydration, explicit copy authorisation and deletion boundaries before enabling the agent. See AC-17. [Google Photos API policy](https://developers.google.com/photos/support/api-policy) |

## Executed checks

| Check | Outcome |
| --- | --- |
| FINOS CALM | The published CALM 1.2 metaschema and release vocabulary passed independent JSON Schema validation. References resolved across 17 nodes, 22 relationships, two flows and seven ADR paths. The [architecture validation record](../architecture/validation.md) gives the official CLI result. |
| Mermaid | Twelve diagram blocks across nine files parsed using Mermaid 12.4.0. |
| OpenAPI | The official OpenAPI 3.1 schema passed. Local references resolved, all 15 requested operations were present, and the two health endpoints were the only bearer-auth exceptions. Verified that the first release text route accepts the basic query and cursor, and that original retrieval and the SearchPlan are documented for future capabilities. |
| Requirements and navigation | All 38 distinct requirements mapped to existing acceptance and backlog IDs. The referenced project files and relative Markdown paths resolved. All 11 named agent profiles were present. |

The review checked document syntax, links and agreement between design artifacts. Builds, runtime tests, live provider permissions, PostgreSQL policies, model behavior and Azure deployment remain to be proven.
