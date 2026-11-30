# ADR-005 · Use read-only provider capabilities and explicit import boundaries

**Status** Proposed.

**Context.** Providers differ in permissions, stable identifiers, incremental listing, deletion and authorisation. Some offer user-selected import only.

**Decision.** Model source capabilities and use read interfaces which require authorised source scope, provider asset identity, observed version and cancellation. MVP uses a development-only allowlisted local root and classic Microsoft.Storage SMB Azure Files through FileREST. The server-configured provider registry binds all selectable aliases to approved owners. Workers read only the authorised dedicated share using managed identity, a share-scoped privileged reader role and backup request intent. That intent bypasses SMB ACLs, so subfolder or per-user SMB ACLs cannot be treated as the isolation boundary. Validate OAuth support independently for list/properties/stream and ETag availability before deploying.

Use separate future provider implementations for Azure Blob original sources, user-initiated Takeout import, and Windows agent upload from explicitly allowed folders. Validate Google Photos Picker product eligibility and retention policy before committing to it. The Windows agent confirms authorisation and safe cloud-only placeholder hydration before transfer. No source-provider port can delete originals.

**Alternatives considered.** Account keys, broad storage-role assignments and undocumented access mechanisms would weaken permissions or violate provider assumptions.

**Consequences.** Give an unshared dedicated share to each authorised source boundary where required. A local client cannot point an Azure API at an arbitrary path. Portable source contracts need tests with partial scans, renamed files, opaque version changes and revocation.
