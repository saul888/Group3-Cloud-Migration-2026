# Group 3 — Milestone 1 Submission Guide

**Deadline:** Monday, 16 November 2026 · **Required scope:** Phase 1 (Infrastructure Planning & Automation) + Phase 2 (Kubernetes Cluster Deployment).  
**Course:** CMU 04-646A Cloud Computing Systems, Fall 2026.

## What the team has committed

| Deliverable | GitHub location | Purpose |
|---|---|---|
| Migration strategy, risks and rollback | [docs/milestone1_planning.md](milestone1_planning.md) | Both platform and database planning, exactly five risks and actionable rollback cases |
| Terraform IaC | [infrastructure/terraform/](../infrastructure/terraform/) | Three VMs, network, subnet, router, security group, key pair and Floating IP |
| Terraform proof and after-hardening tests | [evidence/milestone1/infrastructure/](../evidence/milestone1/infrastructure/) | Validate/plan, resource listings, SSH/connectivity, security rules and post-hardening tests |
| Independent Horizon and Terraform terminal captures | [evidence/2026-11-16-horizon/](../evidence/2026-11-16-horizon/) | Network, subnet, router, instances, Floating IP and Terraform state tracking |
| Kubernetes rebuild instructions, CNI and scripts | [kubernetes/](../kubernetes/) | kubeadm, worker joining, Calico VXLAN `10.244.0.0/16` |
| Kubernetes screenshot evidence | [kubernetes/evidence/](../kubernetes/evidence/) | Three nodes Ready, system pods, Calico/pod CIDR evidence |
| Rubric-by-rubric evidence map | [docs/rubric_traceability.md](rubric_traceability.md) | Checklist of nine Phase 1–2 detailed-rubric criteria |
| Final gap assessment | [docs/milestone1_submission_audit.md](milestone1_submission_audit.md) | Distinguishes verified code from unverified visual/live results and remaining tasks |
| Individual contributions | [docs/team_coordination.md](team_coordination.md) | Actual team roles, GitHub identities, files and PRs |

## Five-minute submission sequence (Denzel Mboya)

1. **Confirm the Canvas Milestone 1 checkpoint.** The supplied assignment documents give the required phases/date but **do not specify a separate checkpoint file format or upload form**. Read the actual Canvas instructions, including whether a PDF, ZIP, GitHub URL or combined deliverable is required.
2. Open [the repository main branch](https://github.com/saul888/Group3-Cloud-Migration-2026/tree/main) and the screenshots. **Seven requested PNGs have now been directly inspected**: three Ready nodes, healthy system/Calico pods, effective `10.244.0.0/16` CIDR, hardened rules and pod connectivity are visibly supported. Check any other uploaded screenshots for readability and personal credentials, access tokens or secret-bearing configs.
3. Request the latest actual read-only cluster results from Uwimbabazi Keza: `kubectl get nodes -o wide` (john/denzel/keza all `Ready`), `kubectl get pods -A`, and `kubectl get tigerastatus` (Calico `AVAILABLE=True`, not degraded).
4. The screenshot of **live hardened security rules** and the screenshot of three Ready nodes **after hardening** have been inspected. However, the uploaded `13-terraform-plan-reverification.png` still lists the old `internal_tcp`/`internal_udp` rules, so **Verified:** John Akech's committed `19-terraform-post-hardening-plan.png` has been directly inspected: authenticated post-hardening `terraform plan -no-color` reports `No changes` and refreshes the new restricted security rules without the old internal_tcp/internal_udp entries. Never run apply/destroy to collect this evidence.
5. If Canvas asks for source files, download the repository **Code → Download ZIP**, inspect the archive to ensure it contains `docs/`, `infrastructure/`, `kubernetes/` and `evidence/` but **no Terraform state, private keys or kubeconfig secrets**. If a PDF is required, prepare it according to the instructor's instructions; don't assume a ZIP is the prescribed file.
6. **Submit via the Canvas assignment/checkpoint** and verify the confirmation/receipt is present. Merely merging changes to GitHub does **not** submit to Canvas.

## Recommended concise submission note

> Group 3 — Milestone 1 (Phases 1 and 2). We have committed our migration strategy, five project-specific risks, rollback procedures, Terraform-managed OpenStack infrastructure, security-group configuration, three-node Kubernetes setup, Calico configuration, and verification evidence in the shared GitHub repository. The evidence and current limitations are cross-referenced in `docs/milestone1_submission_audit.md`. The initial infrastructure and Kubernetes implementation are documented separately from future database, TLS and monitoring phases.

Do **not** claim a fresh one-command OpenStack deployment, a live NetworkPolicy enforcement test, or successful Canvas submission unless those steps have actually happened.

## Remaining marks and limitations to disclose faithfully

- `terraform validate` + a no-change plan are evidence of valid code and state consistency, **not** a witnessed fresh one-run apply.
- The seven uploaded screenshots were directly inspected. Three `Ready` nodes, running Calico/system pods, a non-overlapping CIDR and post-hardening readiness are supported. Still missing: a separate `kubectl get tigerastatus` availability output and an actual NetworkPolicy deny/allow enforcement test.
- Typha port `5473` and the SSH `172.24.4.0/24` source should be justified/narrowed where appropriate. Application NodePorts will be installed later and must be restricted to the DevStack host.
- The assignment says PRs should be peer-reviewed; formal review records for the already merged PRs were absent at the time of this audit. Don't fabricate reviews.
- The `cross-node-ok` screenshot shows pod connectivity from `nettest-keza` to a pod IP but does not itself show target and source pods' node placement; do not claim different-node placement was independently established from that screenshot.
- MongoDB is a **proposed** future database choice, not an implemented component.

## Next deadline (not Milestone 1 deliverable)

By **Wednesday 18 November 2026**, confirm the Azure host public IP `102.133.163.20` is static and submit it to the TA for `app.teamN.group9.xyz` and `monitor.teamN.group9.xyz`. The OpenStack Floating IP `172.24.4.107` is internal and must not be substituted.

**Source documents:** `Fall26_04-646A_Final_Exam_Project-1.pdf` (Phase 1–2 milestone and later deadlines); `Final Exam Project 2026.pdf` (detailed scoring criteria).
