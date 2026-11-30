# Architecture validation record

Date **30 November 2026**

## CALM

Validated the MVP Azure model using the official [FINOS CALM CLI](https://calm.finos.org/working-with-calm/cli/) 1.74.0 with the release 1.2 schema. The CLI returned zero errors, zero warnings and zero hints. The public release's `calm.json` and `core.json` matched the files in the immutable `@finos/calm-schema@1.2.0` npm release byte for byte.

```sh
npx --yes --package @finos/calm-cli@1.74.0 calm validate \
  --architecture architecture/architecture.calm.json --strict --format pretty
```

The reviewed model has 17 nodes, 22 relationships and two flows. Secondary JSON Schema validation used the official package's registered schemas, with the root `$schema` used as the schema selector before validating the remaining instance. Checked CALM node and relationship IDs for uniqueness, endpoint and interface references for resolution, flow transitions for ordered references, and ADR references for existing files.

## Diagrams

Mermaid 11.15.0 parsed all 12 diagram blocks in nine Markdown files. Views were checked against the CALM runtime scope. The deployment, container and search/indexing views use the same workloads, dependency direction and read/write boundaries. CALM captures application and Azure topology. Component and entity diagrams expand internal boundaries and mark relevant future paths separately.

This validation establishes the model and diagram syntax. Auth integration behaviour, provider permissions, codec and ONNX compatibility, runtime failure handling, performance, and cloud deployability remain implementation-stage checks.
