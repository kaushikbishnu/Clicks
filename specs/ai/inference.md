# AI inference specification

Status: proposed. Model artifacts and runtime compatibility are approval-gated engineering spikes.

| ID | Requirement |
|---|---|
| AI-01 | Use CLIP ViT-B/32 or a validated equivalent with paired ONNX encoders and versioned, reproducible provenance. |
| AI-02 | Produce finite normalised vectors from matching encoders and model-specific preprocessing. Persist version, dimensions and metric metadata with results. |
| AI-03 | Validate quality and latency before release and keep optional AI integrations behind explicit capability flags. |

Prefer a reproducible, pinned export from verified weights or auditable distribution with an explicitly reviewed licence. Record original weights source and hash, code and weights licence, export commit, opset, input/output tensor conventions, tokenizer hash, encoder hashes, .NET ONNX Runtime version, processor architecture, expected dimensions, and fixture tolerances. Validate Linux CPU containers, target native libraries and decoder support. Retrieve models only after authorization for the next stage. Keep model binaries out of Git and verify hashes on load. Startup fails readiness on missing, wrong or mismatched artifacts.

For the ViT-B/32 candidate, check the export against reference CLIP text behaviour (BPE, special tokens, 77-token context) and image behaviour (RGB orientation, resize shortest edge, bicubic interpolation, centre crop, normalization, 224×224 candidate input). Verify image/text transforms and 512-dimensional output from the approved artifact. Set a deterministic long-text policy, expose truncation, reject non-finite, zero-norm or wrong-size vectors, and unit-normalise only once. Compare fixtures against the original reference and set measured precision tolerances. Infer on API and worker with reusable process-scoped model sessions, bounded parallelism, explicit ONNX thread counts and cancellation/timeout strategy. Separate search and indexing concurrency. Change artifact or preprocessing by adding a new version and backfilling before switching active versions.

Keep Microsoft.Extensions.AI as an integration abstraction for optional planners or enrichment. LLamaSharp and managed LLM bridges remain future spikes requiring compatibility, cost and privacy evaluation. Quality checks use synthetic or appropriately licensed images, known image/query pairs and saved fixture IDs. Document semantic ambiguity, confidence and unknown inferred values. Do not send original images, private metadata, or conversation history to a third party without a reviewed product decision and explicit consent.

Primary references: [OpenAI CLIP source](https://github.com/openai/CLIP), [ONNX Runtime C#](https://onnxruntime.ai/docs/get-started/with-csharp.html).
