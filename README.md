# Group 3 — Enterprise Cloud Migration (04-646A, Fall 2026)

**Carnegie Mellon University Africa • Flash Tans • Group 3**

## Current checkpoint status — 23 November 2026

| Checkpoint | Status | Evidence |
| --- | --- | --- |
| Milestone 1 (Phases 1–2; Nov 16) | Completed with recorded OpenStack/Calico/Kubernetes proof | [M1 audit](docs/milestone1_submission_audit.md), [infrastructure](evidence/milestone1/infrastructure/) |
| **Milestone 2 (Phases 3–4; Nov 23)** | **Application+MongoDB migration and public HTTPS implemented and verified** | [M2 submission index](docs/milestone2_submission_index.md) |
| Milestone 3 (Phase 5; Nov 30) | Pending separate monitoring, security, backup and autoscaling work | Final project specification |
| Final report/presentation (Dec 6–7) | Separate later work | Final project specification |

### Milestone 2 — measured results

- **Legacy baseline:** 8 MySQL products (including 3 named Team 3 items created through the legacy UI); 0 customer, order or order-item rows.
- **MongoDB:** three-member `rs0` StatefulSet with headless Service, persistent volumes and recorded failover tests.
- **Migration:** [real Node.js script](application/flashtans-mongo/migration/mysql-to-mongo.js) imported 8 MySQL products while preserving 3 pre-existing MongoDB products: **11 in total**. Reconciliation confirmed all three Team 3 products.
- **Application:** versioned `renzel001/team3-flashtans-mongo:v2.0.3`; Kubernetes app 2/2, live product create/read/delete 11 → 12 → 11, pod deleted and replaced with all 11 products retained.
- **Public access:** app `https://app.team3.group9.xyz` HTTP 200, Grafana `https://monitor.team3.group9.xyz` HTTP 302 login redirect; certificates trusted and Ready, both HTTP endpoints redirect to HTTPS.
- **Direct Floating IP proof:** from Azure DevStack host, `curl --connect-to app.team3.group9.xyz:443:172.24.4.107:30443` returned HTTP 200 with normal TLS validation. [Original screenshot](evidence/milestone2/public-access/19-floating-ip-30443-terminal.png). This confirms the existing secure Floating IP/Traefik route, **not** separate raw NodePort `30300`.
- **Private Horizon:** off-cluster public dashboard request returned HTTP 403; administrative access remains via authorized SSH tunnel.

### Architecture (request path)

```text
Internet → Azure public IP 102.133.163.20
  HTTP :80 → Apache (hostname routing) → OpenStack Floating IP 172.24.4.107:30080
  HTTPS :443 → HAProxy (TCP passthrough) → OpenStack Floating IP :30443
→ Traefik / cert-manager → Kubernetes Services
    app.team3.group9.xyz → Flash Tans Deployment (2 pods) → MongoDB rs0 StatefulSet (3 members)
    monitor.team3.group9.xyz → Grafana
```

OpenStack cluster nodes: **john** (control plane), **denzel**, **keza** (workers); Calico uses pod CIDR `10.244.0.0/16`, separate from the OpenStack private `10.30.0.0/24`.

### Team contributions and approved pull requests

1. **John Akech** (`jakech-sys`) — Terraform/OpenStack and HTTP/HTTPS forwarding, Traefik and Let's Encrypt. [Merged PR #17](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/17).
2. **Uwimbabazi Keza** (`MwizaKeza`) — Kubernetes/Calico, MongoDB replica set/PVCs, app deployment and Grafana. [Merged PR #16](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/16).
3. **Denzel Ogero Mboya** (`saul888`, `dmboya`) — app refactor, ETL, original baseline, reconciliation, live tests and evidence. [Merged PR #15](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/15).

PRs #15–17 have actual teammate reviews. Optional [PR #18](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/18) for raw `30300` was **closed without merging**; no new firewall rules were applied.

### Code and evidence

- **[Milestone 2 complete index](docs/milestone2_submission_index.md)**
- [Final Milestone 2 PDF report](docs/Group3_Milestone2_Report_Phases3_4.pdf) · [real migration script](application/flashtans-mongo/migration/mysql-to-mongo.js)
- [Phase 3 production evidence](evidence/milestone2/application-migration/), [MongoDB/Kubernetes evidence](evidence/milestone2/kubernetes-mongodb/), [Phase 4 HTTPS evidence](evidence/milestone2/public-access/)
- [Terraform](infrastructure/terraform/), [Kubernetes](kubernetes/), [applications (MySQL + MongoDB)](application/)

**Screenshot chronology:** the first public storefront screenshot, `16a-application-production-endpoint.png`, captured an **earlier empty-store state before final migration**. Later cluster/API tests show 11 products; see [Phase 4 evidence index](evidence/milestone2/public-access/README.md). Do not mislabel `16a` as postmigration.

### Deployment and security

Follow [OpenStack IaC instructions](infrastructure/README.md), [Kubernetes setup](kubernetes/README.md), [MongoDB/app setup](kubernetes/mongodb/README.md) and [public HTTPS setup](infrastructure/public-access/README.md). The full environment has **not** been recreated from scratch in a fresh one-shot build. Preserve live Terraform state and MongoDB data.

**Never commit:** passwords/tokens, private keys, kubeconfigs, populated Secrets, Terraform state or database dumps. Original migration backups stay private. Do not rerun the completed production write just to gather screenshots.
