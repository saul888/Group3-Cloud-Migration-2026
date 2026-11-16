# Milestone 1 Rubric Traceability — Group 3

**Based on the detailed rubric in** `Final Exam Project 2026.pdf` **and Phase 1–2 instructions in** `Fall26_04-646A_Final_Exam_Project-1.pdf`.

This page maps the exact requirements to responsible team members and evidence. **Scores below are rubric maxima, not awarded scores.** Planning documentation and contributed infrastructure/Kubernetes screenshot files are now merged; read the [final submission audit](milestone1_submission_audit.md) for unverified details and remaining checks.

| Criterion | Max points | What earns full credit | Owner | Evidence / status |
|---|---:|---|---|---|
| **Planning: Migration Strategy** | **3** | Approach clearly **defined and justified for both Kubernetes/platform and database** | Denzel | [Strategy](milestone1_planning.md) present in main; final NoSQL selection/justification can be sharpened |
| **Planning: Risk Assessment** | **3** | **3–5 migration-specific risks**, each with impact and concrete mitigation | Denzel | [Five-risk table](milestone1_planning.md) present in main |
| **Planning: Rollback Plan** | **3** | Concrete actions for **OpenStack, database and public access failures** | Denzel | [Recovery procedures](milestone1_planning.md) present in main; consider more command-level detail |
| **IaC: Template Deploys Cleanly** | **4** | Heat/Terraform deploys entire infrastructure in **one reproducible run** with no manual Horizon steps | Aroma | Terraform source, validation and zero-change plan screenshots in `evidence/milestone1/infrastructure/`; fresh single-run recreation not independently witnessed |
| **IaC: Networks, Subnets & Router** | **2** | All networks, subnets and router created by the template and working | Aroma | Terraform-created network/subnet/router evidence in `evidence/milestone1/infrastructure/` |
| **IaC: VMs & Floating IP** | **2** | All 3 member-named VMs **and** Floating IP created by template | Aroma | Three named VM/Floating IP screenshots in `evidence/milestone1/infrastructure/` |
| **IaC: Security Groups** | **2** | Only required ports open; NodePorts restricted to DevStack host | Aroma | Updated `security.tf`, evidence 16–18; check SSH scope, Typha and future NodePort restrictions |
| **K8s: Cluster Installation** | **4** | kubeadm/equivalent; 3 nodes all **Ready** with configured kubectl | Keza | Keza's `kubernetes/evidence/three-nodes-read.png` uploaded; live output not independently checked |
| **K8s: CNI & Pod Network** | **2** | Working NetworkPolicy-enforcing CNI; no pod CIDR overlap | Keza | Calico config and Kubernetes evidence uploaded; CIDR 10.244.0.0/16 vs 10.30.0.0/24; independent policy-effect test optional but valuable |

**Target evidence covered here:** 25 detailed rubric points (9 planning + 10 IaC + 6 cluster/CNI). This is a traceability aid for the Phase 1–2 portion of the detailed final rubric, **not** a statement that Milestone 1 is separately graded out of 25 or already complete.

## Rubric alignment notes
- Planning 3/3 is **possible on paper** only after platform **and** database method are confirmed and justified in the final reviewed document; a draft is not an instructor score.
- Planning 3/3 for risks requires each risk to be specifically tied to **this** migration, with impact and a specific mitigation; a generic hazard list is insufficient.
- Planning 3/3 for rollback requires **OpenStack, database, and public access** cases. Covering only two loses rubric credit even if public access is implemented in a later phase.
- The IaC rubric explicitly requires resources created via **Heat/Terraform**, not manual Horizon screenshots alone.
- The 3 VMs must be **named after group members**, not merely named `master` / `worker1` / `worker2`.
- For the CNI criterion, use Calico/Cilium or another NetworkPolicy-capable option, not only a functional overlay like Flannel.
- The detailed rubric includes **additional criteria for future phases** (NoSQL, data migration, HTTPS, monitoring, HPA, Docker Scout, contribution evidence, final report/presentation). Those should not be mistaken for Milestone 1 deliverables.

## Evidence to request before marking Milestone 1 complete
1. **Aroma:** IaC template with successful creation log; full OpenStack resource listings, instance names, Floating IP and security group rules, and practical reachability tests.
2. **Keza:** sanitized installation steps and exact `kubectl get nodes -o wide`, `kubectl get pods -A`, CNI details and non-overlapping CIDRs.
3. **Denzel:** planning PR reviewed and merged, links to real screenshots/logs, confirmed team decisions and submission package required by the instructor.

**Current status (16 Nov):** Planning, Terraform security updates, and Kubernetes files/screenshots merged in main. An independent end-to-end recreation and screenshot-content inspection are outstanding. See [final submission audit](milestone1_submission_audit.md).
