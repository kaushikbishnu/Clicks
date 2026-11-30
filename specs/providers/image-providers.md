# Image provider specification

Status: proposed.

| ID | Requirement |
|---|---|
| PV-01 | Expose provider capabilities, scoped paging and version-aware reads under cancellation. Make deletions explicit only with an authoritative deletion feed, a qualified snapshot, or a completed scan followed by point confirmation of absence. |
| PV-02 | Provide a development-only local backend folder and a cloud Azure Files adapter using approved read-only roots and managed identity. |
| PV-03 | Add independent Blob, import, Google Picker and desktop synchronisation adapters after provider feasibility and privacy gates. |

Discovery accepts an authoritative source binding, a bounded page count, an opaque continuation and cancellation. It returns assets with scoped external identity, observed revision, kind, declared length, and optional continuation. Describe capabilities including hierarchical listing, authoritative delta/removals, immutable revisions, checked reads, and configured import. A read accepts the source scope, external key and expected revision and returns a stream and response metadata. The orchestrator owns retry budgets and persistence, while each adapter classifies transient errors, respects Retry-After, throttles concurrency and limits per-call retries. A live paginated scan can identify unseen locations, but it cannot prove absence. Point-verify each candidate before tombstoning. Treat permission denied, throttled, transient and inconclusive outcomes as deferred.

## MVP adapters

**Local development.** The backend receives an owner-bound preconfigured root alias; the thin UI sends the alias only. Enforce canonical root confinement and reject symlink/reparse-point traversal, including replacements during reads. Use size and modified timestamps as weak observations and content hashes as canonical dedupe. Periodic reconciliation revisits observations that may miss in-place edits.

**Azure Files.** Use Azure.Storage.Files.Shares and Azure.Identity with classic Microsoft.Storage SMB Azure Files shares, FileREST OAuth and ShareTokenIntent.Backup. Assign Storage File Data Privileged Reader at the dedicated share scope (or an equivalent verified custom role). Backup semantics bypass file ACLs, so provision a dedicated share for the allowed collection and enforce server-side path scoping. The binding registry maps aliases to explicitly entitled owners and root subpaths before the provider runs. Entry listing recursively tracks per-directory continuation and uses a sufficiently current REST service version; read authoritative properties as needed for ETag. Validate returned Get File ETag against the discovered version before exposing or consuming bytes. Recheck needed version/identity on completion and use source epoch fencing at commit. Pin compatible SDK/service versions and verify the actual list/get/stream calls against an approved isolated share. ETag-driven discovery records weak observations when listing omits ETags. [Azure Files OAuth REST](https://learn.microsoft.com/en-us/azure/storage/files/authorize-oauth-rest)

## Later adapters

| Provider | Approach and gate |
|---|---|
| Azure Blob | Use managed identity scoped to allowed containers and enforce configured prefix. Prefer version identifiers when enabled and ETag verification otherwise. |
| Google Takeout | Ingest a user-supplied archive after file count, archive expansion and root confinement checks. Establish import permissions and retention independently of Google Photos API access. |
| Google Photos Picker | Explicit selection and timely download only if documented policy allows this product and usage. Google forbids gallery substitutes and competing products. Treat policy approval as an unresolved go/no-go gate for the adapter and independently review permission to store copies, thumbnails, embeddings and other derivatives. Do not use general Library API enumeration for existing photos. |
| iCloud Photos | Optional Windows sync agent reads a user-approved iCloud for Windows folder, distinguishes placeholders from available files, handles hydration only with user approval, and uploads authorised copies. Deleting an application copy must never delete or unpin Apple originals. Test iCloud client versions, placeholder states, reparse and watch behaviour before release. |
| Local sync | Optional desktop agent uploads explicitly selected local files with checkpoints and read-only access. The backend performs all decoding, inference and indexing. |

Primary references: [Google API updates](https://developers.google.com/photos/support/updates), [Google API policy](https://developers.google.com/photos/support/api-policy), [Apple iCloud for Windows guide](https://support.apple.com/en-gb/guide/icloud-windows/-icw524278130/icloud).
