# Group 3 — Phase 3 handoff (completed 23 Nov 2026)

**Denzel Ogero Mboya (`dmboya`)** · [PR #15 reviewed and merged](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/15) · merge commit `c181047`.

## Verified implementation

1. Legacy MySQL UI contained three distinct products named Team 3 Kigali Coffee Mug, Team 3 Cloud Engineer Hoodie and Team 3 Cloud Computing T-Shirt. Source SQL: 8 products, 0 customers, 0 orders, 0 order items.
2. The refactored MongoDB application was built and published as `renzel001/team3-flashtans-mongo:v2.0.3`.
3. Kubernetes MongoDB `rs0` had three members. A compressed `mongodump` of the three existing target products was made privately before writing. No source/target IDs collided.
4. The [real Node.js migration script](../../../application/flashtans-mongo/migration/mysql-to-mongo.js) reported `RECONCILIATION SUCCESS`: eight products written, three existing products retained, total MongoDB 11 and all three Team 3 products verified.
5. Live application `GET /api/products` returned 11; temporary product create/read/delete returned count from 11 to 12 to 11; a deleted app pod was replaced, restoring 2/2 healthy replicas with all 11 products still available.
6. Keza's Kubernetes/MongoDB [PR #16](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/16) and John's public HTTPS [PR #17](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/17) are also reviewed and merged.

## Evidence and cautions

- Legacy/local screenshots `01`–`04` should **not** be represented as post-migration Kubernetes proof.
- Original production screenshots: [`06` reconciliation](screenshots/06_production_migration_reconciliation.png), [`07` live read/write](screenshots/07_live_application_write_read_delete.png), [`08` pod recovery](screenshots/08_kubernetes_pod_recovery_and_postrecovery.png), plus excerpts `07a`, `08a` and `08b`.
- [Production evidence report](PRODUCTION_MIGRATION_EVIDENCE_2026-11-23.md) and [sanitized reconciliation JSON](production_reconciliation_transcribed.json) are committed. The JSON is a **transcription**, not the original output file.
- Original MongoDB dump and operator's reconciliation report remain private; **do not commit credentials, backups or DB dumps**.
- A separate one-off verification wrapper raised a `ReferenceError` after the real migration had already completed; subsequent live service checks passed. **Do not rerun the write**.
- John's [Phase 4 evidence index](../public-access/README.md) includes the original screenshot showing the app reachable via Floating IP `172.24.4.107:30443` over verified HTTPS, HTTP 200.
- Credentials exposed in earlier troubleshooting should be rotated, and MongoDB 4.4.30 is EOL due to missing AVX CPU support.
