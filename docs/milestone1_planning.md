# Milestone 1 — Migration Strategy, Risk Assessment & Rollback Plan

**Group 3 · 04-646A Cloud Computing Systems · 16 November 2026**  
**Owner:** Denzel Mboya (planning and integration) · **Infrastructure:** John Akech · **Kubernetes:** Uwimbabazi Keza  
**Checkpoint scope:** Phase 1 and Phase 2 only. Database migration, public HTTPS and monitoring are planned for later checkpoints, **not claimed as completed here**.

## 1. Migration strategy: platform and database

### 1.1 Baseline and target

**Starting point (assignment scenario):** a legacy monolithic web application with a replicated MySQL database. This is a conceptual baseline; the assignment requires the team to demonstrate the actual MySQL application and create three team-numbered items through its user interface before the later data migration.

**Target architecture:** a three-node Kubernetes cluster running on private OpenStack networking, with a NoSQL database and refactored application deployed in later phases.

| Layer | Planned/observed design | Why it was selected |
|---|---|---|
| Infrastructure (Phase 1, implemented) | Azure VM → DevStack/OpenStack → Terraform-managed network, subnet, router, security group, three Ubuntu VMs, Floating IP | Repeatable, version-controlled IaaS provisioning and separation of network, compute and cluster responsibilities |
| Orchestration (Phase 2, implemented per Uwimbabazi Keza's repository evidence) | kubeadm: **john** control plane, **denzel** and **keza** workers | Allows container scheduling, health checks, deployments and later self-healing without tying the app to one VM |
| Container networking (Phase 2) | Calico VXLAN with NetworkPolicy capability; pod CIDR **10.244.0.0/16** | Provides inter-pod connectivity and a basis for later least-privilege database access policies; CIDR does not overlap OpenStack **10.30.0.0/24** |
| Database (Phase 3, planned only) | **MongoDB proposed as the working NoSQL target**, with three replica members on Kubernetes | Its JSON/BSON document structure is a suitable target for refactoring web application records, while replica-set members support database availability |
| Public access (Phase 4, planned only) | DevStack host forwarding → ingress/Gateway on Kubernetes → HTTPS application and Grafana hostnames | External access with TLS while preserving a private Horizon dashboard |

**Decision to confirm:** The rubric permits MongoDB **or** Cassandra. This plan recommends MongoDB, but there is **no recorded team confirmation or deployed NoSQL database** yet. The team should agree on the choice before implementing Phase 3; if Cassandra is chosen instead, update the migration design and validation steps before submission of that phase.

### 1.2 Platform migration approach — replatform and refactor

1. Prepare the Azure VM and OpenStack DevStack services, existing public Neutron network, approved image and flavor.
2. Provision the OpenStack private network, subnet, virtual router, restricted security group, three member-named VMs and associated Floating IP **using Terraform**, not manual Horizon creation. Keep Terraform state secured on the authorized operator's host.
3. Validate Terraform syntax, review the approved plan and inspect the actual OpenStack resources. The team recorded successful validation, a no-change plan and resource screenshots. **A no-change plan confirms existing state consistency, not a fresh one-run deployment demonstration.**
4. Install containerd/kubeadm/kubelet/kubectl on the three guests, initialize **john** and join **denzel** and **keza** as workers.
5. Install Calico, using pod CIDR **10.244.0.0/16**, and validate three `Ready` nodes, healthy CNI pods and stable private-node connectivity.
6. In later phases, deploy versioned application images, the NoSQL StatefulSet, ingress, certificates, monitoring, backups and autoscaling.

**Why this approach:** Replacing the whole infrastructure with a managed service would not demonstrate the required self-managed IaaS/Kubernetes skills. Terraform and kubeadm give the team control and evidence of reproducible configuration, but create operational responsibilities: patching, network security, backups, outage response, and a single shared Azure host as a failure domain.

### 1.3 Database migration approach — data-model refactoring, not a direct copy

**Planned for Phase 3; no migration has been executed as part of this milestone.**

1. Retain the working legacy MySQL application and record a pre-migration baseline, including table counts.
2. Through the **legacy UI**, create the three products/items required by the assignment, each labeled with **Team 3** and including price, description and stock. Save UI and SQL query screenshots plus table row counts.
3. Create a consistent MySQL backup and verify it can be accessed before altering any application data.
4. Design MongoDB collections/documents for the required entities. Convert relational rows and foreign-key relationships into appropriately nested/referenced documents while preserving original IDs where needed for reconciliation. Explicitly assess application queries rather than assuming SQL joins translate directly.
5. Deploy a three-member MongoDB replica set on Kubernetes using a StatefulSet, a headless Service and persistent volumes. Confirm replica-set health and storage before loading data.
6. Implement an idempotent extract–transform–load script that logs **rows read per source table**, **documents written per target collection**, rejected records and a reconciliation summary.
7. Compare counts and required Team 3 item values and run application read/write acceptance tests against NoSQL. Only then switch the deployed application from its prior MySQL-compatible version to a **version-tagged** NoSQL-compatible image.
8. Maintain a clearly defined rollback window and preserve the MySQL source and backup until the target has passed acceptance tests.

**Why refactor instead of lift-and-shift:** The assignment requires the new application to use a NoSQL database, not merely run MySQL inside containers. Explicit model/query transformation and count reconciliation reduce the risk of silently losing records. A three-member replica set improves tolerance of an individual database-pod failure but does not protect against loss of the shared Azure host; backup/restore remains necessary.

## 2. Risk assessment — five specific risks

| # | Migration risk | Concrete impact | Early warning / mitigation |
|---|---|---|---|
| 1 | **Nested virtualization and OpenStack capacity on one Azure host** | A resource shortage or lost host can stop all three OpenStack VMs and the Kubernetes cluster together | Check guest vCPU/RAM/disk capacity and Nova state before cluster actions; avoid resizing or deallocating the host during active installation; save Terraform code/state securely and plan host recovery |
| 2 | **Calico VXLAN, security groups, MTU or overlapping address ranges** | Workers become `NotReady`, API becomes inaccessible, pods cannot communicate | Use nonoverlapping CIDRs (`10.30.0.0/24` OpenStack vs `10.244.0.0/16` pods); coordinate required TCP 6443/10250 and UDP 4789 before hardening; verify `kubectl get nodes`, Calico status, and cross-node traffic after rule changes |
| 3 | **MySQL-to-NoSQL transformation loses or duplicates records** | Missing products/orders/users, broken relationships or inaccurate stock after cutover | Capture the three Team 3 UI items, pre-migration counts and MySQL backup; make ETL repeatable, reconcile counts/IDs, and block cutover if discrepancies remain |
| 4 | **Public DNS, traffic forwarding or Let's Encrypt certificate issuance fails** | Application and monitoring hostnames fail or serve insecure traffic; repeated production issuance may hit rate limits | Confirm Azure host IP and both DNS names; test HTTP routing and TCP 443 passthrough; test staging issuer before production, save working proxy configs and TLS material, and preserve private Horizon access |
| 5 | **Shared Terraform state, credentials or simultaneous configuration changes** | Drift, unintended VM replacement, loss of access, or credential exposure | Restrict state files and credentials to authorized users; use one designated Terraform operator, review plans and GitHub PRs, coordinate with Uwimbabazi Keza before changes, and never commit `terraform.tfstate`, kubeconfigs or real secrets |

## 3. Rollback and recovery procedures

**General control:** Denzel Mboya coordinates checkpoint decisions. John Akech owns OpenStack/Terraform; Uwimbabazi Keza owns Kubernetes. Stop unsafe changes, preserve current logs/screenshots, and record the last known good Git commit and deployment state before attempting remediation. **Do not run `terraform destroy`, `kubeadm reset`, restart hosts, or overwrite state as an automatic recovery step.**

### 3.1 OpenStack / Terraform failure

**Trigger:** a VM fails to create/start, routing/SSH fails after a change, or `terraform plan` proposes an unexpected replacement of a live resource.

1. **Freeze changes.** Inform both teammates and note the last working Git commit; do not apply another speculative plan.
2. From an **authorized authenticated** OpenStack session, inspect `openstack server list`, network/subnet/router/port/Floating IP state and security group rules. Use Horizon read-only if CLI authentication is unavailable.
3. Check Nova/Neutron errors and guest reachability. Distinguish VM creation, security group, DNS, SSH key and network faults before selecting a fix.
4. Restore the prior **version-controlled Terraform configuration** in a reviewed branch/commit; use the existing matching Terraform state, **not a fresh workspace without state**. Have John Akech run `terraform validate` and `terraform plan` and explicitly review all proposed changes/replacements.
5. Only after Uwimbabazi Keza confirms it will not disrupt the cluster, let the authorized Terraform operator apply the approved corrective plan. Never destroy shared VMs/network simply to obtain a clean screenshot.
6. **Recovery gate:** all three member VMs are `ACTIVE`, router/subnet/Floating IP are present, SSH works, and Uwimbabazi Keza confirms `kubectl get nodes -o wide` shows three `Ready` nodes. Save sanitized proof.

**Fallback if the Azure host itself fails:** Recover the host/DevStack prerequisite services under John Akech's control, restore valid Terraform state from its protected backup if necessary, and recheck infrastructure before rejoining or rebuilding nodes. A single-host setup cannot guarantee zero downtime.

### 3.2 Kubernetes cluster / Calico failure

**Trigger:** a worker is `NotReady`, Calico degrades, or post-hardening communication breaks.

1. Uwimbabazi Keza collects read-only output: `kubectl get nodes -o wide`, `kubectl get pods -A`, `kubectl get tigerastatus` and relevant pod events/logs, without publishing credentials.
2. Compare effective pod CIDR with the OpenStack network, verify the correct VXLAN configuration/MTU, and have John Akech check required network/security rules.
3. Restore the last verified Calico/security settings **only after** reviewing Terraform and Calico changes with the owners. Fix/rejoin the affected worker only if indicated by diagnosis; do not reset the working control plane.
4. **Recovery gate:** all three nodes return to `Ready`, Calico is Available, and cross-node communication succeeds. Save evidence.

### 3.3 Database migration failure (future Phase 3)

**Trigger:** row/document counts differ; any of the three Team 3 items are missing/altered; replica-set health fails; the refactored app cannot read/write.

1. **Before cutover:** do not switch traffic. Keep legacy MySQL live; stop/review the ETL and transformation mapping. Preserve the original backup and source records.
2. **If cutover already happened:** pause new writes to prevent further divergence. Record any writes made after cutover, and determine how to reconcile/replay them to MySQL; do **not** silently discard post-cutover writes.
3. Revert the application configuration/image to the **previous tested MySQL-compatible version** and connection settings, following a reviewed deployment change. If source data was damaged, restore from a verified MySQL backup to an isolated instance and validate its counts before selecting it.
4. Verify application UI operations, source table counts, the three Team 3 items, and order/stock consistency. Route users back only after those checks pass.
5. **Recovery gate:** MySQL-backed application functions normally and data counts are reconciled. Record what failed before attempting another ETL run.

### 3.4 Public access, routing or TLS failure (future Phase 4)

**Trigger:** either assigned hostname fails DNS/HTTPS, redirects loop, production certificate is invalid, or Horizon becomes publicly reachable.

1. Preserve the last working Apache/HAProxy config, DNS values and secure TLS backup **before** any production change; use the staging Let's Encrypt issuer for initial validation.
2. Check both DNS names against the **Azure VM public IP** (not the private OpenStack Floating IP); inspect the configured HTTP name-based routing, TCP 443 passthrough and the cluster's ingress NodePort reachability.
3. Validate new proxy configurations with `apachectl configtest` and `haproxy -c -f /etc/haproxy/haproxy.cfg` before reloading; on failure restore the last working configs and validate again. Do not expose Horizon to make routing work.
4. If a certificate issuance attempt fails, inspect DNS/challenge errors and stop repeating production requests. Fix the cause using staging before retrying production.
5. **Recovery gate:** the application and monitoring hostnames route as expected over HTTPS with valid certificates/redirects, while Horizon remains accessible only by the authorized SSH tunnel. Preserve sanitized test output.

## 4. Implementation ownership, evidence, and acceptance gates

| Area | Owner | Version-controlled material | Gate for Milestone 1 |
|---|---|---|---|
| Planning | Denzel Mboya | This document, rubric checklist and submission audit | Platform + proposed database approach, five specific risks and explicit rollback cases documented |
| OpenStack IaC | John Akech | `infrastructure/terraform/`; `evidence/milestone1/infrastructure/` | Terraform resources and plan evidenced; security changes applied only with an approved review |
| Kubernetes | Uwimbabazi Keza | `kubernetes/README.md`, `kubernetes/calico-installation.yaml`, `kubernetes/evidence/` | `kubectl get nodes -o wide` shows john, denzel and keza `Ready`; Calico/CNI healthy; pod CIDR nonoverlapping |

**Important evidence limits:** Contributor screenshots and documentation are in the repository. The GitHub audit can verify those files are committed but cannot substitute for a fresh live-cluster test, inspect all screenshot pixels through the connector, or prove Terraform was rebuilt from scratch in one run. Do not report those tests as independently performed.

**Next dated obligations:** Milestone 1 covers **Phases 1–2 on 16 Nov**; submit the **static Azure host public IP** to the TA by **18 Nov**; Milestone 2 (Phases 3–4) is **23 Nov**; final submission is **6 Dec**.

**Source:** *Fall26_04-646A_Final_Exam_Project-1.pdf* (project phases/checkpoints) and *Final Exam Project 2026.pdf* (detailed grading criteria).
