# ADR-007 · Bound image decoding and persist versioned derivatives

**Status** Proposed. Decoder acceptance is pending.

**Context.** Provider content can damage uptime or expose private EXIF. Derived media and embeddings can outlive original access unless explicitly retired.

**Decision.** Start the vertical slice with JPEG and PNG, measured limits for byte size, decoded pixels, frame count, EXIF length and concurrent processing. Implement a streaming or bounded-spool inspection path, isolated processing limits, orientation correction and metadata-stripped thumbnails. Accept HEIC only after a native decoder, transitive dependencies, license and security behavior are validated on the Linux worker image. Use private deterministic derivative keys based on owner scope, content hash and output version. Only remove unreferenced derived data using reference, lease and generation checks.

**Alternatives considered.** Eager support for unvalidated codecs increases native attack surface and memory variability.

**Consequences.** Every accepted format needs synthetic fixtures and resource-limit tests. Implement eventual cleanup and revocation-aware read checks. Treat HEIC as a separate MVP release decision if its validation misses the initial slice.
