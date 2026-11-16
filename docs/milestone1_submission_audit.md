# Group 3 — Milestone 1 Final Submission Audit

**Checkpoint:** Monday 16 November 2026 — Phase 1 (Planning and OpenStack IaC) + Phase 2 (3-node Kubernetes).  
**Evidence basis:** the instructor's `Fall26_04-646A_Final_Exam_Project-1.pdf` and `Final Exam Project 2026.pdf` rubrics, version-controlled code and named screenshot files in GitHub as of 16 November. **This audit is not a grading decision or an independent live-server audit.** On 16 November the team provided the seven screenshot images directly in conversation, and their visible command output was inspected. This verifies the captured outputs, not a continuously monitored live server.

## Rubric traceability

| Detailed rubric criterion | Maximum | Evidence in main | Assessment / limitation |
|---|---:|---|---|
| Planning: migration strategy | 3 | `docs/milestone1_planning.md` and `docs/team_coordination.md` | Expanded platform and MySQL-to-NoSQL strategy includes rationale, mapping and reconciliation; MongoDB proposed, team decision still pending |
| Planning: 3–5 specific risks | 3 | `docs/milestone1_planning.md` five-risk table | Five risks revised to cover Azure/DevStack capacity, Calico, ETL consistency, public TLS and shared credentials/state, with impact and mitigation |
| Planning: actionable rollback | 3 | `docs/milestone1_planning.md` | OpenStack, Kubernetes, database and public access rollback procedures strengthened with triggers, owner controls, checks and recovery gates |
| IaC: reproducible Terraform deployment | 4 | `infrastructure/terraform/*.tf`, `evidence/milestone1/infrastructure/01-terraform-validation.png`, `02-terraform-plan.png`, `13-terraform-plan-reverification.png` | The supplied screenshot shows a successful zero-change plan, but its listed old `internal_tcp` and `internal_udp` resources show the plan was captured **before** the security hardening; not proof of a new zero-change plan after hardening or a clean single-run recreation |
| IaC: network/subnet/router | 2 | `network.tf`, infrastructure evidence 04a/04b/05 | Created in Terraform and recorded in screenshots |
| IaC: 3 named VMs and Floating IP | 2 | `compute.tf`, `floating-ip.tf`, infrastructure evidence 03/07/08–11 | Named john/denzel/keza, Floating IP associated with john; prior Horizon evidence also exists |
| IaC: least-privilege security | 2 | Updated `security.tf`, infrastructure evidence 16–18 | The supplied live `openstack security group rule list` screenshot confirms no broad internal TCP/UDP ingress; TCP 22/6443/10250/5473 and UDP 4789 scoped as documented. External SSH source `172.24.4.0/24` remains broad; Typha is actually running in the screenshot. Future application NodePorts must be limited to the DevStack host |
| Kubernetes: 3 Ready nodes + kubectl | 4 | `kubernetes/README.md`, `kubernetes/evidence/three-nodes-read.png` | Directly inspected `kubectl get nodes -o wide` screenshot showing john, denzel, keza all `Ready`; second post-hardening screenshot confirms all three still `Ready` |
| Kubernetes: NetworkPolicy-capable CNI + nonoverlapping CIDR | 2 | `kubernetes/calico-installation.yaml`, `kubernetes/evidence/cluster-pods.png`, `calico-pod-cidr-confirmation.png` | Direct screenshot shows `10.244.0.0/16` effective pod CIDR and all displayed Calico/kube-system pods Running; distinct from OpenStack `10.30.0.0/24`. A **deny/allow NetworkPolicy enforcement demonstration** is not included |

**Total of these detailed rubric maxima: 25 points.** These are not the actual checkpoint marks; other scoring categories are for later phases.

## Material evidence locations

- Planning: `docs/milestone1_planning.md`, `docs/rubric_traceability.md`.
- Terraform: `infrastructure/terraform/`.
- IaC operational screenshots: `evidence/milestone1/infrastructure/` (01–13, 16–18).
- Independent Horizon and terminal verification: `evidence/2026-11-16-horizon/` (01–09).
- Kubernetes instructions/CNI: `kubernetes/README.md`, `kubernetes/calico-installation.yaml`, `kubernetes/scripts/`.
- Kubernetes screenshots: `kubernetes/evidence/`.

## Items that cannot be fixed by documentation edits alone

1. **Uwimbabazi Keza:** screenshots have now been visually inspected: three nodes Ready, running system/Calico pods and effective CIDR confirmed; a fresh `kubectl get tigerastatus` showing Available/not degraded, and an isolated deny/allow NetworkPolicy enforcement test would provide additional strength but must be done by the authorized operator.
2. **John Akech:** supplied screenshots confirm live hardened rules, three Ready nodes and successful `kubectl exec nettest-keza -- wget` with `cross-node-ok`. The test demonstrates pod reachability but pod placement is not shown, so inter-node routing is not independently confirmed from that image. **Verified on 16 November:** John Akech supplied `19-terraform-post-hardening-plan.png`, visually inspected; authenticated `terraform plan -no-color` refreshed the new restricted security rules (kubernetes_api, kubelet, calico_vxlan, calico_typha, internal_ssh) and concluded `No changes. Your infrastructure matches the configuration.` This resolves the post-hardening zero-change plan gap. The older screenshot 13 tracked the old rules and should not be used as the final plan. Preserve real screenshots, do not share state/credentials or open NodePorts publicly, and narrow SSH access when feasible.
3. **Denzel Mboya:** the seven provided screenshots were directly inspected and show readable terminal outputs without visible passwords, tokens or private keys. Additional repository screenshots not directly supplied still need inspection. Updated strategy, recovery steps and project checklists are in `docs/`. The course expects **peer-reviewed PRs**; recent PRs were merged without recorded GitHub review submissions. Ask another team member to inspect changes and record review comments/acknowledgment.
4. **Submission:** inspect the **Canvas Milestone 1 submission instructions**, because the project PDF states phase and date but does not specify a dedicated checkpoint attachment type. Submit through the prescribed channel; merging GitHub is not submission.

## Submission aid

See [Milestone 1 submission guide](milestone1_submission_guide.md) for a compact file manifest, evidence links, Canvas submission checks and a sample truthful cover note. This audit cannot prove a Canvas upload has occurred.

## Next deadline

Confirm the public **Azure host** IP remains static and send it to the TA by **18 November 2026**. Do not confuse this public host IP with OpenStack's internal Floating IP `172.24.4.107`.

## Important distinction

The repository documents successful deployment; supplied screenshots visibly show node readiness, healthy system pods, hardened firewall rules and pod connectivity. However a fresh Terraform creation from scratch, a demonstrated NetworkPolicy deny/allow test and an independent live Kubernetes query were **not** performed during this audit. Do not present this audit as evidence of those actions.
