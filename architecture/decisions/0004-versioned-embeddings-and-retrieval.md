# ADR-004 · Start with a versioned CLIP pair and exact cosine search

**Status** Proposed. ONNX artefact acceptance is pending.

**Context.** Text and image embeddings share a space only with a matching model and preprocessing. Approximate indexes can affect result recall when access or metadata filters are selective.

**Decision.** Use matching CLIP ViT-B/32 CPU ONNX encoders or a parity-validated equivalent. Tie each vector to a configured model version including tokeniser, image preprocessing, normalisation, dimensions and checksums. Use exact pgvector cosine ordering within the active model, ownership and filter scope. Keep deterministic results ordering. Benchmark with a golden corpus and a large, synthetic reference library before choosing HNSW. Reindex next-version vectors alongside current ones and switch active versions after readiness criteria pass. Roll back by switching to the previous index while retained.

**Alternatives considered.** HNSW is useful after measuring exact retrieval limitations and filtered recall. Dedicated inference and GPU acceleration remain later decisions.

**Consequences.** Model acquisition and licensing, tokenizer parity, Windows/Linux reproducibility and native CPU compatibility must be demonstrated before promotion. Future lexical ranking fuses result ranks rather than incompatible raw scores. A future planner returns an allowlisted structured plan validated server-side, with deterministic text search available during an outage.
