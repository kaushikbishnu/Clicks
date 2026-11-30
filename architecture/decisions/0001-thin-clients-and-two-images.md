# ADR-001 · Share client UI and start with two backend images

**Status** Proposed.

**Context.** Browser and Windows are first-release platforms. The hosts require different authentication, secure storage, file and operating system integration. Search traffic and discovery/indexing have different scaling and failure profiles.

**Decision.** Keep search, AI, data and source orchestration in backend use cases. Share Razor components and a typed HTTP contract between Blazor WebAssembly and Windows MAUI Blazor Hybrid. Use one API image and one worker image supporting discovery, indexing and reconciliation jobs. Both use shared domain and application projects and compose independent infrastructure adapters.

**Alternatives considered.** Desktop-first indexing would fragment data access and create client-side inference dependencies. Dedicated AI and provider microservices would add deployment and network overhead before workload evidence exists.

**Consequences.** Windows build and package validation requires a compatible Windows runner, current MAUI workload and WebView2. The API and worker each hold one CLIP inference role. Reassess extraction when measured load, image size, native dependency conflicts or GPU economics justify the separate operational boundary.
