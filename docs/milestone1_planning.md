# Milestone 1 — Phase 1 Planning: Migration Strategy, Risk Assessment & Rollback

**Course:** 04-646A Cloud Computing Systems (Fall 2026)  
**Project:** Enterprise Cloud Migration — Group 3  
**Milestone 1:** Monday, 16 November 2026 — **Phases 1 and 2**  
**Planning/integration:** Denzel · **OpenStack/IaC:** Aroma · **Kubernetes:** Keza

> **Document status:** Planning proposal for team review. It is not proof that infrastructure, the cluster, database migration or public access have been deployed. Choices labelled **proposed** need team confirmation; operational acceptance requires actual command output and screenshots.

## 1. Migration strategy

### 1.1 Source and target environments

**Source (coursework scenario):** a legacy monolithic web application backed by a replicated MySQL database. We propose to reuse the previously developed **Flash Tans** e-commerce application because the assignment recommends it, subject to team confirmation. Any alternative must initially use MySQL, allow the user to add items through the web interface, and be suitable for load testing.

**Target:** a private OpenStack IaaS environment hosted inside the team's Azure Ubuntu VM. The application will eventually run as Kubernetes Deployments with a **three-member MongoDB replica set (proposed)** deployed as a StatefulSet with a headless Service and persistent storage. Cassandra is an allowed alternative if the team chooses it. Application, database and monitoring should have separate Kubernetes Services and appropriate security controls.

**Migration method:** **replatform / lift-and-reshape the hosting environment** from the conceptual legacy setup to a self-managed Kubernetes cluster on OpenStack, and **refactor the application data layer** from MySQL relational queries to a NoSQL document model. This is **not** a direct database lift-and-shift: SQL tables, relationships and queries must be transformed and verified.

**Why this approach:** IaC makes tenant infrastructure reproducible and auditable; Kubernetes provides a path to self-healing, scaling and later monitoring; refactoring to NoSQL meets the project requirement for a new persistence model. The trade-off is higher operational responsibility for the team (cluster maintenance, security, data consistency and recovery), which the risk and rollback plans address.

### 1.2 Phase 1 — provision private-cloud infrastructure

Aroma will use **Terraform or OpenStack Heat** (final tool choice pending) to define **all** required tenant resources in code, rather than manually creating them in Horizon:

- Networks and subnets with explicit, documented CIDRs.
- A working virtual router connecting the required tenant networks.
- Least-privilege security groups for SSH, Kubernetes control-plane/worker communication and application traffic. NodePorts must only be reachable from the DevStack host when configured in later phases; no blanket all-ports-open security group.
- Exactly three VM instances, each **named after a team member**. Proposed names (subject to the IaC design): `denzel-control-plane`, `keza-worker`, `aroma-worker`. These names do not dictate who operates which node.
- A Floating IP provisioned **through IaC**, with the intended association documented.

**Verification gate:** one reproducible template deployment, a saved plan/apply or Heat deployment result, plus OpenStack listings demonstrating all required resources and security rules. Do not count manually created Horizon resources toward IaC completion.

### 1.3 Phase 2 — install and validate Kubernetes

Once all three VMs are reachable, Keza will use `kubeadm` (or another standard equivalent) to initialize a **single control plane** and join **two workers**. She will configure `kubectl`, select **Calico or Cilium** because the CNI must support *enforcement* of Kubernetes NetworkPolicy, and document a **pod CIDR that does not overlap** the OpenStack tenant subnets. Flannel alone does not satisfy the assignment's NetworkPolicy criterion.

**Verification gate:** `kubectl get nodes -o wide` shows all three named nodes `Ready`; `kubectl get pods -A` confirms working system/CNI pods; a recorded comparison of pod CIDR and OpenStack subnet CIDRs; CNI/NetworkPolicy enforcement demonstrated or otherwise supported by actual runtime evidence.

### 1.4 Later migration phases — anticipated design, not Milestone 1 implementation

**Phase 3 — legacy baseline and SQL-to-NoSQL migration.** Before migrating, run the legacy MySQL application. Add **three products through its UI, not SQL**, each including the team's assigned number in its name and a price, description and stock quantity. Capture a UI screenshot and a MySQL query screenshot, and save the row count of every table that will migrate. Preserve a tested MySQL backup. Only then run an extract–transform–load (ETL) script that connects to MySQL, converts records into JSON/BSON documents, writes to the new NoSQL replica set and prints a per-table/per-collection reconciliation summary. Make the ETL repeatable or safe to rerun, verify the three products and row/document counts, and refactor the application to use the new database. Build a **version-tagged** Docker image rather than `latest`, and validate reads, writes and pod recovery.

**Phase 4 — public HTTPS.** The TA assigns `app.teamN.group9.xyz` and `monitor.teamN.group9.xyz`, where `N` is the **TA-confirmed team number**. Confirm the Azure VM has a static public IP and send it to the TA by **18 November 2026**. Verify DNS resolves before certificate requests. An ingress/Gateway implementation (e.g. Traefik or Envoy Gateway) will expose HTTP/HTTPS through NodePorts; **do not use retired community ingress-nginx**. Apache name-based routing on Azure VM port 80 and TCP pass-through on port 443 will forward to the OpenStack Floating IP while Horizon remains accessible only through an SSH tunnel. Use cert-manager with **Let's Encrypt staging first**, then production only after successful validation; both hostnames must redirect HTTP to HTTPS.

**Phase 5 — operations.** Add secrets management, effective NetworkPolicy, Docker Scout remediation, Prometheus/Grafana/Blackbox monitoring, backup/restore testing, autoscaling evidence and the measured SLA/PUE/TCO analysis. These are **not claimed as finished in Milestone 1**.

### 1.5 Request path (target)

`Internet → Azure VM public IP → host-level HTTP routing / HTTPS TCP passthrough → OpenStack Floating IP → Kubernetes ingress/Gateway → app Service → app pods → MongoDB Service/StatefulSet + persistent storage`

Monitoring uses the separate `monitor.teamN.group9.xyz` hostname. The diagram is **proposed topology** until validated by deployment.

## 2. Risk assessment — five migration-specific risks

| Risk | Potential impact | Concrete mitigation / verification | Responsible area |
|---|---|---|---|
| **R1. Azure-hosted DevStack capacity, nested virtualization, image or Nova quota failure** | Three VMs may fail to boot; Kubernetes deployment blocked and milestone delayed | Confirm free CPU/RAM/storage, hypervisor support, image, flavors and quotas before IaC; run a saved plan and deploy once; diagnose instance error states instead of repeatedly rebuilding | Aroma |
| **R2. Kubernetes CNI/CIDR conflict or control-plane/security-group misconfiguration** | Nodes remain `NotReady`; cross-node pods cannot communicate; security exposure | Compare actual OpenStack subnet CIDRs with proposed pod CIDR; install Calico/Cilium; permit only required node/control-plane flows; verify three `Ready` nodes, healthy CNI pods and NetworkPolicy effect | Aroma + Keza |
| **R3. MySQL-to-NoSQL schema/data transformation error** | Missing or incorrect records, especially three required products; failed application reads/writes or cutover | Back up MySQL; insert three team-labelled items through UI; record SQL rows; use a repeatable ETL script with per-table and per-collection counts, sample record tests and an explicit **no-cutover** decision on mismatch | Database/application owner (to assign for Phase 3) |
| **R4. Static-IP/DNS, host routing or Let's Encrypt certificate-validation failure** | Application and monitoring inaccessible; CA rate limits may delay recovery | Confirm IP with TA; test both DNS records; retain working Apache/HAProxy configs; check HTTP-01 through port 80; test staging issuer and certificate readiness **before** production; avoid repeated production requests | Public access owner (to assign for Phase 4) |
| **R5. Self-managed cloud changes, credential exposure or poor team coordination** | Accidental downtime, unauthorized access, lost configs or untraceable changes | Separate Linux/GitHub accounts; least-privilege access and SSH tunnel for Horizon; store credentials outside Git; rotate previously shared admin credentials; require team review of disruptive steps, version-controlled scripts, attributable commits and a restore plan | Entire team |

## 3. Rollback and recovery plan

**General rule:** Preserve the working legacy application, backups, shared DevStack services and externally managed networks. Capture failure evidence and identify the **last known-good state** before changing the environment. The commands below are examples requiring the appropriate credentials and the team's confirmed resource names; do not run destructive cleanup automatically.

### A. OpenStack / IaC stack failure — Aroma
1. **Detect and isolate:** stop repeated applies, save Terraform/Heat logs; inspect `openstack server list`, `openstack server show <name>`, `openstack network list`, `openstack router list`, `openstack floating ip list`, and DevStack health to identify the failed stack.
2. **Preserve shared resources:** identify stack-owned objects in Terraform state / Heat stack records. Never remove the Azure VM, DevStack, public external network or other users' resources. If a stateful cluster already exists, first back up data.
3. **Revert configuration safely:** restore the last reviewed IaC commit or correct the failed resource definition. Review `terraform plan` before applying, or review the Heat stack update. A team-approved removal of **only partial, stack-owned** resources is a last resort; do not blindly run `terraform destroy`.
4. **Redeploy and revalidate:** provision from the corrected reviewed template; verify tenant networks, subnets, router, security groups, 3 member-named `ACTIVE` VMs and Floating IP. Record the root cause and successful rerun evidence.

### B. Kubernetes cluster failure — Keza
1. Collect `kubectl get nodes -o wide`, `kubectl get pods -A`, node events, `kubelet` logs and CNI pod logs, where the control plane is reachable.
2. Check network CIDRs, node-to-node routing, container runtime, required ports and join-token validity. Repair the misconfigured node or CNI first, rather than rebuilding all three VMs.
3. If a worker must be rejoined, follow the documented worker rejoin procedure with a fresh join command; if the control plane fails irrecoverably, obtain team approval and backups before any `kubeadm reset` or cluster rebuild.
4. Recheck all three nodes as `Ready`, CNI health and workload connectivity; attach evidence.

### C. Database migration failure — database/application owner (Phase 3)
1. **Pre-cutover:** retain the original MySQL service and a restorable consistent backup; export baseline table counts, SQL query results and screenshots of the three UI-added products.
2. **Mismatch during ETL:** stop migration and **do not redirect application traffic**. Inspect failed records, fix mapping rules and rerun safely into a clean/reconciled target. Compare all source rows to target documents and verify the three products.
3. **Failure after traffic moves:** temporarily stop writes or put the new app in maintenance mode. Identify writes accepted by NoSQL after cutover. **Do not silently discard those changes**; reconcile or export them back to a recovery store before switching traffic.
4. Restore the legacy MySQL application/database from a **verified backup only if necessary**, or return to the still-running original environment when consistent. Validate login, product reads/writes, record counts and required items; document any unrecovered updates and only then reopen traffic.

### D. Public HTTPS, DNS, certificate or traffic-forwarding failure — public-access owner (Phase 4)
1. Record and back up the last working Apache/HAProxy configuration and Kubernetes TLS/cert-manager resources **before** modifications. Preserve SSH-tunnel-only access to Horizon.
2. Diagnose with `dig +short app.teamN.group9.xyz`, `dig +short monitor.teamN.group9.xyz`, `kubectl get certificate -A`, ingress/controller status and external checks of ports 80/443.
3. Roll back the host proxy config to its last known-good revision; test `apachectl configtest` and `haproxy -c -f /etc/haproxy/haproxy.cfg` before reloading affected services. If no known-good public endpoint exists, show a controlled maintenance response rather than exposing Horizon.
4. Restore saved TLS assets/secrets where valid and authorized; resolve DNS/HTTP-01 routing, test with **staging**, then request production certificates cautiously (avoid Let's Encrypt rate limits). Verify both hostnames over HTTPS and HTTP-to-HTTPS redirects.

## 4. Milestone 1 acceptance gates and ownership

| Gate | Requirement | Owner | Evidence required |
|---|---|---|---|
| P1 | Platform **and** database migration method defined and justified | Denzel | This strategy |
| P2 | 3–5 specific risks with impact and mitigation | Denzel | Five-row risk register |
| P3 | Concrete rollback for OpenStack, database and public access | Denzel | Sections A, C and D above |
| I1 | Heat/Terraform deploys all required IaaS resources reproducibly | Aroma | Source templates + one successful apply/stack result |
| I2 | Networks, subnets, router, least-privilege security groups, 3 named VMs and Floating IP | Aroma | OpenStack CLI listings and sanitized screenshots |
| K1 | kubeadm/equivalent cluster, control plane and two workers `Ready` with kubectl | Keza | `kubectl get nodes -o wide`, installation notes |
| K2 | NetworkPolicy-capable CNI works, pod CIDR does not overlap tenant networks | Keza | CNI status / policy test and CIDR comparison |

A passing **planning** review is not a passing **Milestone 1** until I1–K2 have been demonstrated.

## 5. Decisions and evidence still outstanding

- [ ] Confirm Flash Tans versus alternative app and MongoDB versus Cassandra.
- [ ] Confirm Terraform versus Heat and the real VM, subnet and Floating IP configuration.
- [ ] Confirm Keza's Kubernetes version, selected CNI and non-overlapping pod CIDR.
- [ ] Confirm exact team number **N** used in the TA-provided hostnames.
- [ ] Confirm the Azure VM public IP is **static** and notify TA by **Wednesday, 18 November**.
- [ ] Upload sanitized deployment evidence and contributor-specific commits/PRs.

### Known observations from the team's 15 November check
SSH login, Horizon access and 20 running `devstack@` systemd units were observed. Project and Admin instance listings contained no VMs at that time; the project overview showed zero routers and Floating IPs. These are **time-bounded observations**, not a claim about the current deployment. Recheck after Aroma and Keza's work.

### Source documents
1. `Fall26_04-646A_Final_Exam_Project-1.pdf`: pp. 2–4 (milestones, requirements, Phases 1–3), pp. 5–9 (later phases, deliverables and evaluation).
2. `Final Exam Project 2026.pdf`: detailed rubric, especially the 3-point **Planning: Migration Strategy**, 3-point **Planning: Risk Assessment**, 3-point **Planning: Rollback Plan**, and Phase 1/2 IaC and Kubernetes criteria.
