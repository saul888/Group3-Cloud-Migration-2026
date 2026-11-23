# Team 3 — Production MySQL → MongoDB migration evidence
**Contributor:** Denzel Ogero Mboya (dmboya) · **Milestone 2 / Phase 3** · **23 Nov 2026**

> Evidence captured from the operator's terminal during the team's live OpenStack/Kubernetes migration. The companion JSON is a **transcription** of the terminal reconciliation output, not the locally saved original JSON. Private credentials and database dumps must **not** be committed.

## Requirements and observed results

| Rubric area | Evidence | Result |
|---|---|---|
| Legacy SQL baseline | Flash Tans MySQL UI with 3 Team 3 items; SQL rows read | **8 products**, 0 customers, 0 orders, 0 order_items |
| Migration script | `application/flashtans-mongo/migration/mysql-to-mongo.js` | MySQL → JSON/BSON MongoDB document transformation |
| Target cluster | `flashtans-db` StatefulSet | 3 MongoDB pods on nodes `denzel`, `john`, `keza`; replica set `rs0` primary verified |
| Pre-migration backup | `mongodump` compressed archive created on operator PC (not committed) | **3 existing products backed up**, 0 customers, 0 orders |
| Destination safety | Read-only comparison, no source-ID collision | **3 existing MongoDB products** retained |
| Production data transfer | `npm run migrate:write -- --allow-existing` | **RECONCILIATION SUCCESS** |
| Reconciliation | Output below and `production_reconciliation_transcribed.json` | 8 MySQL products written/updated; **11 products** total |
| Required 3 team items | Script per-ID reconciliation + live API | All 3 present with original prices and stock |
| Application refactor/image | `renzel001/team3-flashtans-mongo:v2.0.3` | `flashtans` Deployment **2/2 ready** |
| Live application read | Kubernetes service `GET /api/products` | **11** products, including 3 Team 3 items |
| Live application write | `POST`, `GET`, `DELETE` temporary product | Count **11 → 12 → 11**, passed |
| Pod failure and recovery | Deleted one app pod, inspected replacement | New pod ready, Deployment restored to **2/2** |
| Post-recovery data/readiness | `GET /ready`, `GET /api/products` | `{"status":"ready"}`; still 11 products and 3 team items |

### Exact three migrated Team 3 items
- **Team 3 Kigali Coffee Mug** — price 15, stock 40, MySQL ID `5ee78bb8-03ff-4903-9e4f-fb6619a9bc2e`
- **Team 3 Cloud Engineer Hoodie** — price 45, stock 30, MySQL ID `aa912180-3f52-46c8-86cb-3f41827cfb2c`
- **Team 3 Cloud Computing T-Shirt** — price 25, stock 50, MySQL ID `c3050bd0-a70d-4a41-b6dd-967039839957`

### Production migration reconciliation (operator terminal)
```text
===== SAFETY CHECK PASSED =====
Replica set: rs0
Existing MongoDB products: 3
MySQL source products: 8
Product ID collisions: 0
Customers: 0
Orders: 0
===== STARTING MYSQL-TO-MONGODB MIGRATION =====
> flash-tans-ecommerce-mongodb@2.0.0 migrate:write
> node migration/mysql-to-mongo.js --write --allow-existing

SOURCE ROW COUNTS: {"products":8,"customers":0,"orders":0,"order_items":0}
PLANNED MONGO DOCUMENTS: {"products":8,"customers":0,"orders":0}
EMBEDDED order_items: 0
RECONCILIATION SUCCESS: {
 "timestamp": "2026-11-23T15:54:59.656Z",
 "mysql_rows_read": {"products":8,"customers":0,"orders":0,"order_items":0},
 "mongodb_documents_written_or_updated": {"products":8,"customers":0,"orders":0},
 "mongodb_total_documents": {"products":11,"customers":0,"orders":0},
 "order_items_embedded_in_orders": 0,
 "team3_products_verified": 3,
 "matching_migrated_ids": true,
 "destination_preexisting_counts": {"products":3,"customers":0,"orders":0}
}
```

**Important:** An additional one-off Windows/Node *verification wrapper* raised a `ReferenceError` **after** the migration script had printed `RECONCILIATION SUCCESS`; it did not undo the completed write. The subsequently executed, separate live-cluster API read/write and post-recovery checks confirmed 11 products. **Do not rerun the migration write.**

### Live application read/write verification (operator terminal)
```text
===== LIVE APPLICATION VERIFICATION =====
Total products: 11
Team 3 products: 3
Team 3 Cloud Engineer Hoodie | Price: 45 | Stock: 30
Team 3 Kigali Coffee Mug | Price: 15 | Stock: 40
Team 3 Cloud Computing T-Shirt | Price: 25 | Stock: 50
LIVE APPLICATION VERIFICATION PASSED

CREATE PRODUCT: PASSED
READ NEW PRODUCT: PASSED
Products during test: 12
TEMPORARY PRODUCT REMOVED: True
Products after cleanup: 11
LIVE APPLICATION READ/WRITE TEST PASSED
```

### Pod recovery and post-recovery check (operator terminal)
```text
pod "flashtans-app-764f5dc64f-chqc8" deleted from flashtans namespace
pod/flashtans-app-764f5dc64f-kv2sv condition met

flashtans-app-764f5dc64f-kv2sv   1/1 Running
flashtans-app-764f5dc64f-pnjzh   1/1 Running

NAME            READY UP-TO-DATE AVAILABLE
flashtans-app   2/2   2          2

===== APPLICATION READINESS =====
{"status":"ready"}
===== PRODUCTS AFTER POD RECOVERY =====
Total products: 11
Team 3 products: 3
- Team 3 Cloud Engineer Hoodie
- Team 3 Kigali Coffee Mug
- Team 3 Cloud Computing T-Shirt
POST-RECOVERY VERIFICATION PASSED
```

### Final evidence and team review status (23 November 2026)

- [PR #15](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/15) was **reviewed and approved by Keza, then merged** into `main` (merge `c181047`). Keza's PR #16 and John's PR #17 are also merged with peer reviews.
- Legacy/local baseline screenshots are `01` through `04`. The **live production** screenshots `06_production_migration_reconciliation.png`, `07_live_application_write_read_delete.png`, `08_kubernetes_pod_recovery_and_postrecovery.png` and excerpts `07a`, `08a`, `08b` are all committed.
- The original machine-generated reconciliation file `mongodb-reconciliation-20261123-175058.json` and pre-migration compressed database dump remain on the operator's private machine, **not in Git**. The checked-in JSON is accurately labeled a terminal transcription.
- John's [Phase 4 public access evidence](../public-access/README.md) now includes an **original terminal screenshot** of DevStack-to-Floating-IP HTTPS `172.24.4.107:30443` returning HTTP 200, and verified public app/Grafana hostnames.
- PR #18 was closed without merging. Raw application NodePort 30300 has **not** been opened or directly verified; the already-working secure Floating IP ingress path uses 30443.
- Credentials displayed in earlier troubleshooting should be rotated. Do not publish backups, dumps, passwords, private keys, or live kubeconfigs. Do not rerun the successful migration write.
