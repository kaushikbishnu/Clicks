# Architecture decisions

All decisions are proposed. Implementation starts after architecture and specification approval. Assign a new decision record to any accepted change and update affected specifications and views.

| ID | Decision |
|---|---|
| [ADR-001](0001-thin-clients-and-two-images.md) | Share client UI and start with two backend images |
| [ADR-002](0002-durable-ingestion.md) | Persist ingestion intent and fence source versions |
| [ADR-003](0003-ownership-and-image-access.md) | Combine application ownership, PostgreSQL RLS and authenticated media |
| [ADR-004](0004-versioned-embeddings-and-retrieval.md) | Use a versioned local CLIP pair and scoped exact cosine search |
| [ADR-005](0005-provider-boundaries.md) | Use read-only provider capabilities and explicit import boundaries |
| [ADR-006](0006-azure-cost-and-delivery.md) | Use Azure serverless workload compute and federated deployment |
| [ADR-007](0007-image-validation-and-derivatives.md) | Bound image decoding and persist versioned derivatives |
