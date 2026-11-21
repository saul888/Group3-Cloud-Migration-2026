# Group 3 — Milestone 2 implementation and evidence checklist

**Course:** CMU Africa 04-646A (Fall 2026)  
**Due:** Monday, **23 November 2026** — Phases 3 and 4.  
**Agreed team ownership (John Akech's allocation, 21 Nov):** **Denzel Mboya** owns the legacy MySQL application, application refactoring, MySQL-to-NoSQL migration, and reconciliation evidence. **Uwimbabazi Keza** owns the MongoDB/Cassandra Kubernetes replica set, persistent storage, and Kubernetes deployment. **John Akech** owns public access, Azure/OpenStack networking, maintained ingress, DNS, cert-manager, and HTTPS certificates. All three coordinate integration points, perform end-to-end tests, and review one another's PRs before merging.  
**Status at kickoff (21 November):** Milestone 1 Kubernetes/Terraform assets are in `main`. The `application/` directory has only a placeholder README. Nothing in this document implies Phase 3–4 services are currently installed or working.

## Blocking checks before changing the live cluster

- [ ] **Agree on the legacy application**: the instructor recommends Flash Tans. Locate its existing source, known-good MySQL image, database credentials and user-facing interface. If building a replacement, it must first genuinely run against MySQL and support creating items in its UI. Do not fabricate a baseline.
- [ ] **Agree on target NoSQL engine**: MongoDB is proposed (not yet formally agreed). This final-exam database must run as a **new three-member replica set in Kubernetes**, not reuse the separate MongoDB lab VM/sharded cluster.
- [ ] **John: confirm Azure public IP is static and TA has its address**; the official handoff deadline was **18 November**. The previous observed public IP `102.133.163.20` is *not* independently confirmed static. Verify the current value in Azure, do not send an unverified one.
- [ ] **DNS preflight**: `dig +short app.team3.group9.xyz A` and `dig +short monitor.team3.group9.xyz A` must both return the current **Azure public IP**, not the inner OpenStack Floating IP. DNS was not resolvable in one external lookup on 21 November; confirm from another resolver and with the TA.
- [ ] **Keza: cluster and capacity preflight (read-only)**: on `john`, save output of:
  ```bash
  kubectl get nodes -o wide
  kubectl get pods -A
  kubectl get tigerastatus
  kubectl get storageclass,pv,pvc -A
  kubectl top nodes  # if metrics API already installed; nonfatal otherwise
  ```
  Three healthy MongoDB pods need reliable persistent storage. The 4 GiB-guest nodes may require capacity planning. Do not overwrite or delete Milestone 1 resources.

## Phase 3 — Application and database migration

**Handoff contract:** Denzel gives Keza an image name:version, required environment variable names, startup/readiness path, app container port and an expected MongoDB connection URI format (without secret values). Keza gives Denzel verified MongoDB service DNS, replica-set name, permitted secret key names, namespace, storage/PVC status and an authorized test connection. Both sign off on a read/write test before declaring the phase complete.

### A. Genuine legacy MySQL baseline — Denzel (first)

- [ ] Start the original working **MySQL** version of Flash Tans (or the approved replacement).
- [ ] In its actual UI, add **three distinct products** with `Team 3` in the names. Each requires a price, description and stock quantity. Write down the three values; don't create them with SQL.
- [ ] Capture **screenshot A**: all three products in the legacy application's UI.
- [ ] Capture **screenshot B**: MySQL SELECT query showing the same three product rows.
- [ ] Capture source-table row counts for every table migrated (users/products/orders as applicable). Save the read-only SQL and its output, without secrets.
- [ ] **Do not execute ETL until A/B/counts are captured.**

### B. Three-member MongoDB replica set — Keza (Denzel verifies application integration after handoff)

- [ ] Identify and test a working Kubernetes **StorageClass** and per-replica PVC provisioning on OpenStack.
- [ ] Deploy MongoDB as a 3-replica **StatefulSet**, headless Service and persistent volumes. Avoid one standalone `mongod` Pod.
- [ ] Configure auth via a Kubernetes Secret, never commit populated secrets or passwords to GitHub.
- [ ] Initialize `rs0` with stable StatefulSet DNS identities, verify PRIMARY + two SECONDARY members and healthy majority. Document real output.
- [ ] Perform a controlled read/write from an authorized client. Preserve logs and sanitized screenshots.
- [ ] Be careful about CPU/memory quotas, anti-affinity, data-directory permissions, and OpenStack volume lifecycle. Do not claim node failure tolerance without test evidence.

### C. App refactor and ETL — Denzel (Keza owns Kubernetes deployment)

- [ ] Change the application data access layer to MongoDB documents (models, queries, env vars). Pin the new container image to a versioned tag, **never `:latest`**.
- [ ] Build and push the image to an authorized Docker Hub account, documenting the exact image/tag and digest.
- [ ] Write an **idempotent** migration script reading MySQL, including the three Team 3 items, transforming to JSON/BSON, and writing to MongoDB.
- [ ] Print a clear reconciliation report: rows read vs MongoDB documents written **per table/collection**, plus errors, duplicates and unmatched IDs.
- [ ] Verify three Team 3 items appear and retain their values; demonstrate app read/write against MongoDB.
- [ ] **Denzel:** commit the versioned app image reference and deployment environment-variable/Secret *interface*; **Keza:** apply and validate the app's Kubernetes Deployment, Service, and real Secrets without committing credentials.
- [ ] **Keza + Denzel:** demonstrate self-healing by safely deleting an application Pod under a Deployment and seeing it recreated (never delete MongoDB PVCs). Denzel captures evidence for the report.

## Phase 4 — Ingress, public HTTPS and Grafana hostname

### A. Ingress setup — John (Keza provides Kubernetes routing/deployment handoff)

- [ ] Install a **maintained** ingress controller or Gateway API implementation, e.g. **Traefik**, using a compatible pinned release. The assignment explicitly prohibits retired community `ingress-nginx`.
- [ ] Expose the HTTP and HTTPS data paths via NodePorts such as `30080` and `30443`, after capacity and security review.
- [ ] Create routes for `app.team3.group9.xyz` and `monitor.team3.group9.xyz`. Grafana content requires a deployment in Phase 5; coordinate so the hostname can be validated once service is present.

### B. Outer Azure/DevStack forwarding — John

- [ ] Confirm the Azure public address, TA DNS mapping and Azure firewall/NSG inbound TCP 80/443. Keep SSH tightly restricted.
- [ ] Preserve existing DevStack Apache/Horizon: use hostname-based **port 80** routing for public hostnames, do not accidentally expose `/dashboard`.
- [ ] Implement **TCP 443 passthrough** (e.g. HAProxy) to the ingress HTTPS NodePort; do not terminate TLS at the Azure edge. Back up configuration before any edits and validate configurations before reload.
- [ ] Use Terraform to restrict OpenStack ingress NodePorts to **DevStack host source only**; inspect `terraform plan` before any authorized apply, coordinate with Keza so the cluster remains Ready. Distinguish Azure IP from OpenStack internal Floating IP `172.24.4.107`.

### C. Certificates and validation — John (Keza provides cluster access; Denzel validates application HTTPS)

- [ ] **John:** install compatible pinned cert-manager and define `letsencrypt-staging` and `letsencrypt-prod` ClusterIssuers using HTTP-01, coordinating Kubernetes access with Keza.
- [ ] Test public port 80 and both DNS records **before** asking Let's Encrypt for certificates. The ACME challenge must reach the correct ingress route from the internet.
- [ ] Request and validate **staging** certificates first. Only then request production certificates, minimizing ACME rate-limit risk.
- [ ] Show `kubectl get certificate -A` with `READY=True` for app and monitor, correct certificate issuer, and real browser evidence of valid HTTPS for both.
- [ ] Redirect HTTP to HTTPS; verify hostnames, correct routes, and Horizon protection.
- [ ] **Note:** Grafana installation is specified in Phase 5 but the monitor hostname and TLS are required here. Record any sequencing gap rather than claiming monitor HTTPS works without a backend.

## Completion accountability (not assuming work is done)

| Owner | Must supply for integration signoff |
| --- | --- |
| **Denzel Mboya — legacy app + ETL** | Actual MySQL UI and SQL screenshots showing the three Team 3 items, source row counts, runnable migration script, per-table/collection reconciliation, documented application refactor and versioned Docker Hub image, live migrated item values |
| **Uwimbabazi Keza — K8s database + deployment** | Three-member running MongoDB replica set with PVCs and member status, DNS+Secret interface, app Deployment/Service connected to DB, application read/write and safe self-healing demonstration, sanitized command/screenshots |
| **John Akech — ingress + HTTPS** | Verified static Azure IP/TA DNS mappings, hardened NodePort sources, public routing and TLS passthrough, staging then production Let's Encrypt certificate proof for app and monitor, browser HTTPS+HTTP redirect results, no public Horizon |
| **All three — final integration** | A complete end-to-end tested path UI -> ingress HTTPS -> K8s app -> MongoDB; three migrated items; mutually reviewed PRs; Canvas milestone receipt |

## Evidence, code review, and submission

- [ ] Save only sanitized commands/results and screenshots under `evidence/milestone2/` with captions. No secret tokens, passwords or private keys.
- [ ] All additions through feature branches and **genuinely reviewed PRs by a different team member before merge**.
- [ ] Phase 3 report evidence: baseline UI + SQL query + counts, 3-member MongoDB health/PVCs, ETL reconciliation, app version tag, app reads/writes, self-healing.
- [ ] Phase 4 report evidence: DNS->Azure public IP, DevStack port 80 routing, TCP 443 passthrough, restricted NodePorts, staging and production certificate readiness, browser HTTPS and redirect screenshots.
- [ ] Check the **Canvas Milestone 2 submission instructions** for exact upload artifact format and ensure Canvas confirms submission before 23 November deadline.

**Authoritative source:** `Fall26_04-646A_Final_Exam_Project-1.pdf`, pp. 2–5, and `Final Exam Project 2026.pdf` grading criteria. This checklist records a plan, not a claim of deployed functionality.
