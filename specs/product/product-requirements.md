# Product requirements

Status: proposed, pending architecture and specification approval.

| ID | Requirement | Release |
|---|---|---|
| PR-01 | Let people find photographs across connected sources by describing visible content, then view an authorised preview. Keep originals in place where provider capabilities allow. Obtain explicit consent before importing a copy and use read-only connections to existing originals. | MVP and future providers |
| PR-02 | Deliver a browser and Windows desktop client using shared Razor components. Keep inference, indexing, persistence and search decisions in the backend. | MVP |
| PR-03 | Validate a narrow release with a development folder, Azure Files, PostgreSQL and pgvector, CLIP text-to-image search, basic sign-in and owner isolation, ingestion progress, and authenticated images. | MVP |

A user connects an approved photo folder or Azure Files path, sees indexing progress, and types a phrase such as “waterfalls in Iceland.” The result list presents candidate photographs with source indicators. The phrase describes desired content and does not certify geography. An explicitly selected date or source will be a filter in a later release.

First operational milestone: sign in and search a synthetic local JPEG/PNG fixture from the browser after one successful index run. Release milestone: verify the same flow from the Windows client and Azure Files, including previews, duplicate delivery, source removal, and attempts to cross ownership boundaries. See the [acceptance criteria](../acceptance/acceptance-criteria.md).

Post-MVP scope includes Blob Storage as an original source, Google Takeout, Google Photos Picker subject to policy, iCloud for Windows and local production synchronisation, image-to-image queries, original download, explicit metadata filters, conversations, vision enrichment, advanced ranking, dedicated inference, GPU, mobile, PWA, MCP, and Windows Explorer integration. HEIC is a compatibility spike. Promote it after decoder, licence, safety, and platform portability tests. Thumbnails in Azure Blob Storage and the deployment substrate remain MVP infrastructure.
