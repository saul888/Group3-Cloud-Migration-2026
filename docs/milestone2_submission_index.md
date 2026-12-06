# Group 3 — Milestone 2 (Phases 3–4) final submission index

**Course:** 04-646A Cloud Computing Systems · **Checkpoint:** 23 November 2026

## Deliverables

- **[Consolidated Milestone 2 group report (.pdf)](Group3_Milestone2_Report_Phases3_4.pdf)** — ten-page report with the team order John Akech, Uwimbabazi Keza, Denzel Ogero Mboya (`dmboya`), plus Floating IP HTTPS 200 screenshot.
- **[Actual Node.js migration script (.js)](../application/flashtans-mongo/migration/mysql-to-mongo.js)** — the tested MySQL-to-MongoDB script, not a hypothetical Python rewrite.
- [Legacy MySQL code and Dockerfile](../application/flashtans-mysql/) · [MongoDB refactor and Dockerfile](../application/flashtans-mongo/)
- **[Original Floating IP proof screenshot](../evidence/milestone2/public-access/19-floating-ip-30443-terminal.png)**

## Phase 3: application and database migration

| Requirement | Implementation | Recorded evidence |
| --- | --- | --- |
| 3-node NoSQL replica set | [MongoDB StatefulSet](../kubernetes/mongodb/30-statefulset.yaml), [headless Service](../kubernetes/mongodb/20-service-headless.yaml), PVCs | [3 pods](../evidence/milestone2/kubernetes-mongodb/mongodb-pods-nodes.png), [healthy rs0](../evidence/milestone2/kubernetes-mongodb/replicaset-healthy.png), [failover](../evidence/milestone2/kubernetes-mongodb/mongodb-failover.png) |
| Refactored application, versioned image | [App source](../application/flashtans-mongo/), [Dockerfile](../application/flashtans-mongo/Dockerfile), [Deployment](../kubernetes/app/20-deployment.yaml) | [App 2/2](../evidence/milestone2/kubernetes-mongodb/app-deployment.png) |
| Legacy baseline before ETL | [MySQL app](../application/flashtans-mysql/) | [Three Team 3 items in UI](../evidence/milestone2/application-migration/screenshots/01_legacy_mysql_products.png), [SQL and counts](../evidence/milestone2/application-migration/screenshots/02_mysql_sql_counts.png) |
| ETL and reconciliation | [`mysql-to-mongo.js`](../application/flashtans-mongo/migration/mysql-to-mongo.js) | [Production reconciliation](../evidence/milestone2/application-migration/screenshots/06_production_migration_reconciliation.png), [full source evidence note](../evidence/milestone2/application-migration/PRODUCTION_MIGRATION_EVIDENCE_2026-11-23.md) |
| App read/write and pod failure | [App Service](../kubernetes/app/30-service.yaml) | [Write/read/delete](../evidence/milestone2/application-migration/screenshots/07_live_application_write_read_delete.png), [pod recovery](../evidence/milestone2/application-migration/screenshots/08_kubernetes_pod_recovery_and_postrecovery.png) |

**Counts:** 8 legacy MySQL products, 0 customers/orders/order items; 3 products existed in MongoDB before migration; 8 imported/updated, **11 total** and all three Team 3 products present. Temporary app product created and deleted 11→12→11; app Deployment recovered to 2/2 after pod deletion.

## Phase 4: public HTTPS and ingress

| Requirement | Implementation and recorded evidence |
| --- | --- |
| Maintained ingress | [Traefik values](../infrastructure/kubernetes/traefik/traefik-values.yaml), [app Ingress](../infrastructure/kubernetes/ingress/flashtans-app.yaml), [Grafana Ingress](../infrastructure/kubernetes/ingress/grafana.yaml) |
| Port 80 and 443 forwarding | [Apache HTTP host](../infrastructure/reverse-proxy/apache/group3-public-http.conf), [HAProxy TLS passthrough](../infrastructure/reverse-proxy/haproxy/group3-https-tcp.cfg.snippet) |
| Least privilege NodePorts | [Terraform security group](../infrastructure/terraform/security.tf): `30080` and `30443` restricted to DevStack `172.24.4.1/32` |
| cert-manager | [Let's Encrypt staging/prod issuers](../infrastructure/kubernetes/cert-manager/), [staging screenshot](../evidence/milestone2/public-access/14-staging-certificate-ready.png) |
| Trusted TLS and redirects | [Both domain verification](../evidence/milestone2/public-access/18-both-domains-https-verification.txt): app HTTPS 200, monitor HTTPS 302, TLS trust 0, both HTTP 301 |
| Floating IP application access | [Original terminal screenshot](../evidence/milestone2/public-access/19-floating-ip-30443-terminal.png): DevStack `--connect-to` OpenStack IP `172.24.4.107:30443`, HTTP 200 |
| Horizon restricted | [Apache private dashboard policy](../infrastructure/reverse-proxy/apache/group3-horizon-private.conf), external `/dashboard` 403 |

**Chronology caution:** [Phase 4 screenshot `16a`](../evidence/milestone2/public-access/16a-application-production-endpoint.png) shows a **pre-migration empty product listing**; do not label it as the final populated store. Later app + MongoDB cluster tests prove 11 products; final December 6 [public storefront screenshots and API/HTTPS checks](../evidence/final-verification/2026-12-06/README.md) now document the populated store. The original screenshot remains historical. See [public evidence index](../evidence/milestone2/public-access/README.md).

## Contributions / cross-member approval

1. **John Akech** — Terraform/OpenStack, public HTTPS and TLS, [PR #17 merged](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/17).
2. **Uwimbabazi Keza** — cluster/Calico, MongoDB StatefulSet, app/Grafana deployment, [PR #16 merged](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/16).
3. **Denzel Ogero Mboya (`dmboya`)** — MySQL baseline, MongoDB refactor and ETL, migration/reconciliation, tests and evidence, [PR #15 merged](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/15).

Optional [PR #18](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/18) was closed without merging. The raw 30300 path remains unverified; the HTTPS ingress path at Floating IP 30443 is working.

**Scope:** This index covers **Milestone 2 only**. Phase 5 Prometheus/Blackbox, database-specific NetworkPolicy, daily backup/restore and HPA remain separate. Committed GitHub evidence is not the same as submitting files through Canvas. Never upload credentials, Terraform state, kubeconfig or private backups.
