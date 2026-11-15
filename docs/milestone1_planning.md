# Milestone 1 — Migration Strategy, Risks and Rollback Plan

**Course:** 04-646A Cloud Computing Systems · **Term:** Fall 2026  
**Project:** Enterprise Cloud Migration · **Checkpoint:** Monday, 16 November 2026 (Phases 1 and 2)  
**Planning coordinator:** Denzel (`dmboya`) · **OpenStack:** Aroma · **Kubernetes:** Keza

> **Status:** This is a proposed strategy for team review, not evidence of a successful infrastructure or Kubernetes deployment. Technology choices and rollback procedures must be validated against the team's actual configuration.

## 1. Migration strategy

### Platform — build and replatform onto self-managed Kubernetes

Provision a new private-cloud platform using **OpenStack DevStack on the team's Azure-hosted Ubuntu VM**. Aroma will use **Terraform or Heat** (decision to be confirmed) to provision all required tenant networking, subnet, router, least-privilege security groups, a three-VM cluster named for the team members, and a Floating IP. Required resources must be created reproducibly by infrastructure as code, not manually through Horizon.

Keza will install Kubernetes using kubeadm or an equivalent installation method: one control-plane and two workers. Deploy **Calico or Cilium** so Kubernetes NetworkPolicy can be enforced in later phases. Choose a pod CIDR that does not overlap with any OpenStack network; document both CIDRs. Configure `kubectl` and prove that all three nodes are `Ready`.

**Justification:** This separates infrastructure provisioning from the Kubernetes installation, makes environment creation auditable and reproducible, and provides checkpoints for isolating cloud-infrastructure problems from cluster problems.

### Application/database — refactor MySQL data access to NoSQL

The coursework permits the existing **Flash Tans** application (recommended) or another functional MySQL-backed web app. The team must confirm its final selection. The proposal is a **refactor** rather than a straight lift-and-shift of the database: retain the original MySQL-backed legacy application for a baseline, then rewrite the application's persistence/data access for a **three-member MongoDB replica set** (proposed; Cassandra is also allowed). Use a StatefulSet, headless Service and persistent volumes.

Before the eventual Phase 3 migration, add three products with the team number **through the legacy application's user interface**, capture screenshots and SQL query results, and record original per-table counts. Back up the source. Write a repeatable ETL script to extract MySQL records, transform them into JSON/BSON documents, load NoSQL, and print reconciliation counts. Rebuild the application as a versioned container image; validate core functions, data counts, three team items and failure recovery before cutover.

**Justification:** A relational-to-document change requires changing data models and application queries, not merely changing deployment infrastructure. Keeping the legacy source intact and reconciling counts reduces migration risk.

### Target design

`Internet → Azure VM public IP → host-level HTTP/HTTPS routing → OpenStack Floating IP → Kubernetes ingress/gateway → app Service → app pods → NoSQL replica set + persistent volumes`.

Grafana will use a second hostname. HTTPS, certificates, database deployment, monitoring and autoscaling are later milestones; include their dependencies in planning without claiming they are already deployed.

### Environment observations (15 November 2026)

- SSH login as `denzel` and Horizon login were successful.
- The Ubuntu host reported `group3-devstack`, Ubuntu 24.04.5, with private IP `172.16.0.4`.
- The `devstack@` service listing showed 20 active running units.
- Under both Project and Admin → Compute → Instances, no instances were listed. The project overview showed **0 routers** and **0 Floating IPs**.
- These findings do **not** independently establish a Terraform/Heat deployment or healthy Kubernetes nodes. Recheck after Aroma and Keza finish.

## 2. Migration risk register

| Risk | Impact | Specific mitigation / acceptance check | Primary owner |
|---|---|---|---|
| Nested virtualization or VM quota/capacity failure | VMs fail to boot, Kubernetes impossible | Verify host resources, hypervisor settings, flavors/quotas and image before IaC apply; choose resource-efficient flavors; inspect failed Nova instances before retrying | Aroma |
| CIDR conflict or overly broad firewall rules | Nodes remain NotReady, blocked pod traffic, exposed control plane | Record tenant/external CIDRs, select nonoverlapping pod CIDR; use Calico/Cilium; least-privilege security groups; test connectivity and NetworkPolicy support | Aroma + Keza |
| Data loss or bad transformation during SQL-to-NoSQL migration | Missing products/users/orders, incorrect data after cutover | Back up MySQL, keep legacy source; collect three UI-created team items and per-table counts; implement idempotent ETL, reconciliation and sample record verification | Database/application owner (TBD) |
| DNS, port routing or certificate-validation failures | Public app/Grafana unavailable; production certificate limits hit | Confirm static Azure public IP with TA; verify DNS; test staging certificate first; validate ports 80/443 and keep Horizon behind SSH tunnel; save known-good proxy configs | Public access owner (TBD) |
| Shared host changes or exposed credentials | Team blocks each other, system outages or compromised access | Restrict access, rotate passwords previously shared, never commit secrets/state; use member branches and reviewed PRs; coordinate disruptive changes | All |

## 3. Actionable rollback plan

### A. OpenStack/Terraform/Heat failure
1. Stop repeat deployments and save the failed apply/stack logs and last good version-controlled template.
2. Check DevStack service health, images, quotas, networks and server error states; identify which resources belong to the team's IaC stack.
3. Before any destructive action, review the removal plan **with Aroma**. If necessary, clean up only partial team-owned resources using the same IaC tool, preserving DevStack, external/shared networks and existing data.
4. Fix the template or environment issue, redeploy once, and validate networks, router, security groups, three VMs and Floating IP.

### B. Kubernetes bootstrap or networking failure
1. Preserve VM infrastructure; gather `kubectl describe node`, `kubelet` and CNI logs.
2. Inspect container runtime, swap settings, kubeadm version, control-plane API access, routes and nonoverlapping CIDRs.
3. Repair or rejoin **only** affected worker nodes where possible, generating fresh short-lived join credentials as needed.
4. If cluster bootstrap must be repeated, agree on node-scoped `kubeadm reset` and cleanup with Keza, then reinitialize from documented scripts; verify three `Ready` nodes.

### C. Database refactor/migration failure (Phase 3)
1. Before migration, capture a consistent MySQL backup and table counts; preserve the working legacy environment.
2. If ETL reconciliation fails, **do not cut over**. Correct mappings and rerun idempotent ETL into a clean target; compare all record counts plus the three team items.
3. If failure occurs after cutover, stop writes or enter maintenance mode; determine whether NoSQL contains new writes and reconcile/export them before routing back to MySQL. Do not assume zero data loss.
4. Validate restored data and app functionality, record impact and only then resume service.

### D. Public access or TLS failure (Phase 4)
1. Save last known-good Apache/HAProxy configuration and TLS assets, keeping Horizon inaccessible to the public internet.
2. If routing/certificates fail, restore last known-good routing and use a maintained legacy endpoint or maintenance page.
3. Test Apache/HAProxy configuration before reload; investigate DNS, firewall, NodePort and HTTP-01 challenges; test staging before requesting production certificates again.

## 4. Milestone 1 acceptance tests

- [ ] Strategy justifies both Kubernetes platform migration and NoSQL data refactoring.
- [ ] Five concrete risks include impacts and mitigations.
- [ ] OpenStack, Kubernetes, database and public-access rollback steps are actionable.
- [ ] IaC creates tenant networks/subnets, router, security groups, three member-named VMs and a Floating IP reproducibly.
- [ ] Security groups allow only required ports; NodePorts later restricted to DevStack host.
- [ ] Kubernetes control plane + two workers all report `Ready`.
- [ ] CNI supports NetworkPolicy and documented pod CIDR does not overlap OpenStack networks.
- [ ] Screenshots/logs, actual contributor commits and reviewed pull requests are retained.
- [ ] No credentials, SSH private keys, Terraform state or confidential configuration committed.

## 5. Open items
Confirm actual team number, choice of Terraform vs Heat, application and NoSQL database, OpenStack networks and flavor, names of the three VMs, and confirmed CNI/CIDR. The public IP reported by Aroma is `102.133.163.20`; confirm that its allocation is static before sending to TA by **18 November 2026**.

**Assignment source:** `Fall26_04-646A_Final_Exam_Project-1.pdf` pp. 2–3, 7–9; `Final Exam Project 2026.pdf` rubric. These are planning statements; runtime claims require fresh evidence.
