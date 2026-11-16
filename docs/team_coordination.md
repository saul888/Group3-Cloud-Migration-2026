# Group 3 — Milestone 1 Coordination & Contribution Record

**Checkpoint:** Monday 16 November 2026, Phases 1–2 (planning, OpenStack IaC and Kubernetes).  
**Status:** Contributors' code and evidence files are merged to `main`. This document tracks committed work, not an independent live-server certification.

## Contributions verified through GitHub history

| Contributor | Evidence-based contribution | Source/PRs | Outstanding follow-up |
|---|---|---|---|
| **Denzel Mboya** (`saul888`) | Migration planning, five risks and rollback; Horizon/terminal evidence collection, rubric mapping and integration | `docs/milestone1_planning.md`, `docs/evidence_checklist.md`, `evidence/2026-11-16-horizon/`; PRs [#1](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/1), [#3](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/3), [#7](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/7) | Confirm screenshot legibility, actual Canvas submission method, and peer review |
| **John Akech** (`jakech-sys`) | DevStack/OpenStack configuration, Terraform network/subnet/router/security rules, SSH keypair, member-named VMs and Floating IP, hardened rules and validation | `infrastructure/terraform/`, `evidence/milestone1/infrastructure/`; PRs [#2](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/2), [#4](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/4), [#6](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/6) | Confirm latest applied security rules and post-hardening tests, avoid changing shared cluster without coordination |
| **Uwimbabazi Keza** (`MwizaKeza`) | kubeadm cluster preparation/join instructions, Calico VXLAN configuration, readiness and CNI evidence | `kubernetes/README.md`, `kubernetes/calico-installation.yaml`, `kubernetes/scripts/`, `kubernetes/evidence/`; [PR #5](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/5) | Verify actual three-Ready-node and healthy Calico outputs post-hardening, and policy enforcement if feasible |

The course asks for pull requests **reviewed by another team member**. Merges occurred without recorded formal GitHub review submissions. The team must make an actual peer review/acknowledgment; do not invent an approval or retroactively claim the original PRs were reviewed.

## Infrastructure and network values

| Item | Recorded value |
|---|---|
| DevStack Azure host | `group3-devstack` |
| Azure public address | `102.133.163.20` (verify allocation is static before TA notification) |
| OpenStack network/subnet | `group3-k8s-network` / `10.30.0.0/24` |
| Virtual router | `group3-k8s-router` |
| OpenStack Floating IP | `172.24.4.107` attached to `john`; **not** internet-routable Azure public IP |
| Control-plane VM | `john` — `10.30.0.137` |
| Worker VM 1 | `denzel` — `10.30.0.45` |
| Worker VM 2 | `keza` — `10.30.0.238` |
| Kubernetes and Calico | kubeadm-based K8s v1.36.6, Calico v3.33.0 VXLAN per Uwimbabazi Keza's committed README |
| Pod and service networks | `10.244.0.0/16` and `10.96.0.0/12`; distinct from `10.30.0.0/24` |
| Future NoSQL target | MongoDB is proposed in planning; **not formally confirmed or deployed** |

## Immediate handoffs before the checkpoint

1. **Uwimbabazi Keza:** show actual `kubectl get nodes -o wide`, `kubectl get pods -A`, and `kubectl get tigerastatus` on `john` after firewall changes; confirm all workers Ready and Calico Available. Ensure screenshots have no credentials.
2. **John Akech:** verify live security-group rules and latest Terraform plan (no unexpected changes); coordinate required API/Calico ports with Uwimbabazi Keza; retain sanitized post-hardening evidence.
3. **Denzel Mboya:** review all screenshot pixels for legibility/sanitization, check filenames against documentation, and confirm the Canvas upload channel; retain confirmation after submission.
4. **All:** genuinely inspect at least one teammate's change and record review comments/acknowledgment. Obtain team agreement on MongoDB before the later database migration.
5. **After this milestone:** the public Azure IP must be confirmed static and sent to the TA by **Wednesday 18 November 2026**.

## Repository and submission distinction

All currently authored milestone documents, Terraform files and Kubernetes files are in the shared [main repository](https://github.com/saul888/Group3-Cloud-Migration-2026/tree/main). That is **not automatically the same as a Canvas submission**. The supplied assignment PDF specifies the checkpoint scope and date but does not give a dedicated checkpoint attachment format. Verify the Canvas Milestone 1 instructions instead of assuming a GitHub URL alone is sufficient.

See [updated checklist](evidence_checklist.md), [strategy and rollback](milestone1_planning.md), [rubric mapping](rubric_traceability.md) and [submission audit](milestone1_submission_audit.md).
