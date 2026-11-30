# Non-functional requirements

Status: proposed performance and release targets. No benchmarks were run in kickoff.

| ID | Requirement | Measurement |
|---|---|---|
| NF-01 | Support 100,000 indexed photographs per owner. Warm CLIP-only search API p95 at or below 2 seconds under the reference workload. Preserve a documented design path to 1 million photographs. | Report p50/p95/p99 and timeouts for a corpus of 100,000 records with active model embeddings and source memberships. Record total eligible versus page size. Measure indexing idle and concurrent ingestion separately. |
| NF-02 | Measure semantic quality on a non-personal labelled fixture corpus. | Report Precision@5 and @20, Recall@20 and Mean Reciprocal Rank by prompt category. Establish golden expected image IDs before tuning and propose release thresholds based on the first reproducible baseline. |
| NF-03 | Keep indexing responsive and bounded under large or malformed inputs and interrupted runs. | Report per-stage latency, CPU/memory, images per minute, failures, retries, queue lag and recovery time. Verify limits and dead-letter recovery with synthetic fixtures. |
| NF-04 | Scale API and indexing independently and control idle spend. | Record cold versus warm latency, replica minutes, DB baseline, log/storage/Service Bus volume, and projected operating cost for the chosen region and tiers. |
| NF-05 | Provide responsive and keyboard-accessible browser and Windows experiences. | Exercise the full flow with keyboard only, visible focus, announced job/search states, reduced motion and 200% zoom. Use WCAG 2.2 AA as the proposed web target. |

## Reference workload

Proposed starting benchmark: CPU-only Linux API with 2 vCPU and 4 GiB, real PostgreSQL and pgvector with 4 vCPU and 16 GiB, API and database in one Azure region or equivalent test network. Record exact SKUs, container builds, model hashes, client region, dataset seed, network path and CPU architecture. Use synthetic distractors for capacity measurements and separate licensed/synthetic labelled images for quality. Use 50 varied text queries and page size 30. Benchmark source/date filters separately after implementation. Use built model sessions and warm database caches, disable response caching, then run 1 and 5 concurrent clients over at least 500 requests per case. Measure from API receipt to final JSON page byte, including authentication, CLIP inference and result metadata. Track first cached thumbnail separately at the UI and use a distinct cold-run series that measures scale-up and model readiness. Local timing only demonstrates behaviour of the local configuration.

For 1 million images, revisit exact search, tenant-filtered HNSW recall, storage sizing, retention and scheduler partitioning. Compare filtered ANN against exact top-K and record recall and tail latency before enabling it. Measure indexing with and without API traffic, respecting job concurrency and connection ceilings. Proposed starter image bounds are 25 MiB compressed, 40 megapixels decoded, and one frame. Validate real device imagery and memory use before release. Bound download/spool, decode time, ONNX threads and inference queues independently.
