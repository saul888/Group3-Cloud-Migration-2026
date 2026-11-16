# Group 3 — Milestone 1 Final Submission Audit

**Checkpoint:** Monday 16 November 2026 — Phase 1 (Planning and OpenStack IaC) + Phase 2 (3-node Kubernetes).  
**Evidence basis:** the instructor's `Fall26_04-646A_Final_Exam_Project-1.pdf` and `Final Exam Project 2026.pdf` rubrics, version-controlled code and named screenshot files in GitHub as of 16 November. **This audit is not a grading decision or an independent live-server audit.** Runtime screenshots exist as binary files in the repository; their full visual content was not independently inspected during this audit.

## Rubric traceability

| Detailed rubric criterion | Maximum | Evidence in main | Assessment / limitation |
|---|---:|---|---|
| Planning: migration strategy | 3 | `docs/milestone1_planning.md` and `docs/team_coordination.md` | Expanded platform and MySQL-to-NoSQL strategy includes rationale, mapping and reconciliation; MongoDB proposed, team decision still pending |
| Planning: 3–5 specific risks | 3 | `docs/milestone1_planning.md` five-risk table | Five risks revised to cover Azure/DevStack capacity, Calico, ETL consistency, public TLS and shared credentials/state, with impact and mitigation |
| Planning: actionable rollback | 3 | `docs/milestone1_planning.md` | OpenStack, Kubernetes, database and public access rollback procedures strengthened with triggers, owner controls, checks and recovery gates |
| IaC: reproducible Terraform deployment | 4 | `infrastructure/terraform/*.tf`, `evidence/milestone1/infrastructure/01-terraform-validation.png`, `02-terraform-plan.png`, `13-terraform-plan-reverification.png` | Valid Terraform and zero-change plan reported; **not independently proof of a clean single-run creation from scratch** |
| IaC: network/subnet/router | 2 | `network.tf`, infrastructure evidence 04a/04b/05 | Created in Terraform and recorded in screenshots |
| IaC: 3 named VMs and Floating IP | 2 | `compute.tf`, `floating-ip.tf`, infrastructure evidence 03/07/08–11 | Named john/denzel/keza, Floating IP associated with john; prior Horizon evidence also exists |
| IaC: least-privilege security | 2 | Updated `security.tf`, infrastructure evidence 16–18 | Broad all-TCP/all-UDP rules removed; Kubernetes/Calico ports scoped to private subnet. Review broad SSH source `172.24.4.0/24`, confirm Typha 5473 is actually needed, and restrict any *future* NodePort rules to the DevStack host |
| Kubernetes: 3 Ready nodes + kubectl | 4 | `kubernetes/README.md`, `kubernetes/evidence/three-nodes-read.png` | Keza documents three Ready nodes; verify latest displayed output directly before submission |
| Kubernetes: NetworkPolicy-capable CNI + nonoverlapping CIDR | 2 | `kubernetes/calico-installation.yaml`, `kubernetes/evidence/cluster-pods.png`, `calico-pod-cidr-confirmation.png` | Calico configured for VXLAN, pod CIDR `10.244.0.0/16` distinct from OpenStack `10.30.0.0/24`. Verify Calico availability and actual NetworkPolicy enforcement separately if possible |

**Total of these detailed rubric maxima: 25 points.** These are not the actual checkpoint marks; other scoring categories are for later phases.

## Material evidence locations

- Planning: `docs/milestone1_planning.md`, `docs/rubric_traceability.md`.
- Terraform: `infrastructure/terraform/`.
- IaC operational screenshots: `evidence/milestone1/infrastructure/` (01–13, 16–18).
- Independent Horizon and terminal verification: `evidence/2026-11-16-horizon/` (01–09).
- Kubernetes instructions/CNI: `kubernetes/README.md`, `kubernetes/calico-installation.yaml`, `kubernetes/scripts/`.
- Kubernetes screenshots: `kubernetes/evidence/`.

## Items that cannot be fixed by documentation edits alone

1. **Keza:** inspect screenshot content and show `kubectl get nodes -o wide` with john, denzel and keza all Ready; `kubectl get pods -A` with healthy system/Calico pods; `kubectl get tigerastatus` reporting Calico Available, no degradation. Confirm effective pod CIDR and, if feasible, NetworkPolicy enforcement.
2. **Aroma:** confirm post-hardening `terraform plan` shows no further changes, and API/SSH and cross-node networking still work. Preserve real screenshots; avoid sharing Terraform state/credentials. Recheck least-privilege SSH and whether Typha needs its port; do not open NodePorts to the public internet.
3. **Denzel:** check team members' screenshots are legible and sanitized; make sure each teammate has attributable commits. Updated strategy, recovery steps and project checklists are in `docs/`. The course expects **peer-reviewed PRs**; recent PRs were merged without recorded GitHub review submissions. Ask another team member to inspect changes and record review comments/acknowledgment.
4. **Submission:** inspect the **Canvas Milestone 1 submission instructions**, because the project PDF states phase and date but does not specify a dedicated checkpoint attachment type. Submit through the prescribed channel; merging GitHub is not submission.

## Submission aid

See [Milestone 1 submission guide](milestone1_submission_guide.md) for a compact file manifest, evidence links, Canvas submission checks and a sample truthful cover note. This audit cannot prove a Canvas upload has occurred.

## Next deadline

Confirm the public **Azure host** IP remains static and send it to the TA by **18 November 2026**. Do not confuse this public host IP with OpenStack's internal Floating IP `172.24.4.107`.

## Important distinction

The repository documents successful deployment and checks, but an independent rerun of Terraform on a fresh cloud and an independent live Kubernetes query were **not** performed during this GitHub audit. Do not present this audit as evidence of those actions.
