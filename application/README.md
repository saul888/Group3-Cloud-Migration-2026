# Flash Tans applications — Milestone 2

The mandatory Phase 3 application and database migration is **implemented**, not a future-phase placeholder.

- [`flashtans-mysql/`](flashtans-mysql/) — the legacy Flash Tans MySQL application and its original Dockerfile. The three Team 3 items were created using the **legacy UI** before the migration.
- [`flashtans-mongo/`](flashtans-mongo/) — MongoDB-refactored application, non-root versioned Dockerfile, tests and the actual [Node.js MySQL-to-MongoDB migration script](flashtans-mongo/migration/mysql-to-mongo.js).

**Verified production result (23 Nov 2026):** MySQL source 8 products, including the three Team 3 products; 8 migrated into three-member Kubernetes MongoDB replica set `rs0`; 3 existing MongoDB products preserved; **11 products total**. Live product read/write/delete and pod recovery passed. Do not rerun the migration write to obtain evidence.

See the [production reconciliation](../evidence/milestone2/application-migration/PRODUCTION_MIGRATION_EVIDENCE_2026-11-23.md), [Milestone 2 index](../docs/milestone2_submission_index.md) and [public HTTPS chronology](../evidence/milestone2/public-access/README.md). The app reaches the Floating IP through the proven Traefik HTTPS port `30443`; optional raw NodePort `30300` was not separately tested.
