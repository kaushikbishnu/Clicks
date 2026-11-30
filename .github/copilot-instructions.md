# Clicks Copilot instructions

Work against the approved specifications and architecture decisions. The kickoff approval gate applies before implementation. Read `README.md`, the relevant requirement and acceptance IDs, and the decision records before changing code. Keep changes to one agreed feature. Write or update tests for the approved acceptance behavior, run them, update traceability, and report executed checks and deviations.

Keep search, inference, provider access and persistence in the backend. Reuse the typed API client and shared Razor UI for web and Windows. Keep the domain free of framework and infrastructure dependencies. Use minimal APIs, nullable reference types, async I/O, cancellation and centrally pinned packages.

Require owner authorization and tenant/user isolation for all photo, source, job and conversation access. Use parameterised queries, PostgreSQL RLS and validated public-client PKCE tokens. Read originals from approved sources with read-only access. Validate all external input and treat image data, metadata and generated text as untrusted. Keep secrets, private imagery and sensitive EXIF out of logs, tests and Git.

Keep the local workflow Docker Desktop independent. Use synthetic or appropriately licensed fixtures. Use real PostgreSQL for pgvector and RLS integration checks. Record benchmark workload and actual results. Keep cloud provisioning, cost-incurring actions, large model downloads and production resources outside automatic agent actions. Obtain explicit authorization first.

Prefer independent workstreams when the Copilot host supports subagents. Assign unique file ownership and merge outputs in dependency order. Where delegation is unavailable, run the same checks sequentially and state the limitation. Ask for approval before changes to accepted architecture or specification.
