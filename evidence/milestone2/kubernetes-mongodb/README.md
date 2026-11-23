# Milestone 2 — Kubernetes / MongoDB / Grafana evidence

**Owner:** Uwimbabazi Keza · [Reviewed, merged PR #16](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/16)

| Evidence | Captured result |
| --- | --- |
| [storageclass-pvc.png](storageclass-pvc.png) | StorageClass and three PVCs |
| [mongodb-pods-nodes.png](mongodb-pods-nodes.png) | Three MongoDB pods on the three Kubernetes nodes |
| [replicaset-healthy.png](replicaset-healthy.png) | Healthy `rs0`: one PRIMARY and two SECONDARY; replicated write/read test |
| [mongodb-failover.png](mongodb-failover.png) | Primary pod deleted, election/recovery and persisted storage |
| [app-deployment.png](app-deployment.png) | Two available app pods |
| [app-self-healing.png](app-self-healing.png) | App pod recreated |
| [grafana-deployment.png](grafana-deployment.png) | Grafana deployed with PVC and Service |

**Migrated counts are verified in the separate actual production Phase 3 record**, not in a nonexistent `migrated-counts.png` file here. Source 8 MySQL products + 3 retained destination products = 11 total in MongoDB; all three Team 3 items confirmed.

- [Reconciliation screenshot](../application-migration/screenshots/06_production_migration_reconciliation.png)
- [Reconciliation report](../application-migration/PRODUCTION_MIGRATION_EVIDENCE_2026-11-23.md)
- [Original post-recovery product output](../application-migration/screenshots/08b_postrecovery_products_excerpt.png)

**Operational limitation:** Database image `mongo:4.4.30` is end-of-life, selected due to lack of AVX in the guest CPU. This remains a risk requiring a planned Phase 5/future remediation; do not upgrade live data without a tested backup and compatibility plan.
