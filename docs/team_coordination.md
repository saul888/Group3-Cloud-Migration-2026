# Group 3 — Milestone 1 Team Coordination & Handoffs

**Due:** Monday, 16 November 2026 · **Scope:** Phase 1 (planning and IaC) + Phase 2 (Kubernetes)

| Member | Owns | Completion evidence | Current status |
|---|---|---|---|
| **Aroma** | DevStack, Terraform/Heat, networks/subnets/router, least-privilege security groups, 3 member-named VMs, Floating IP | Version-controlled template; successful single-run provisioning; OpenStack resource listings; VM reachability | DevStack baseline observed, IaC result **not verified** |
| **Keza** | kubeadm control plane + 2 worker nodes, Calico/Cilium, kubectl validation | Installation and join procedure; 3 Ready nodes; pod CIDR comparison; CNI/policy evidence | Kubernetes completion **not verified** |
| **Denzel** | Migration strategy, exactly 5 risks, practical rollback, documentation and evidence integration | Reviewed planning pull request, rubric traceability, organized verified screenshots/results | Draft complete; **team review pending** |

## Mandatory handoffs before submission
1. **Aroma → Keza:** provide three running VM names/IPs, approved SSH access, network/subnet CIDRs, firewall rules and the Terraform/Heat commit/outputs.
2. **Keza → Denzel:** provide `kubectl get nodes -o wide`, `kubectl get pods -A`, CNI name/version, pod CIDR and installation/join instructions (sanitize any join credentials).
3. **Aroma → Denzel:** provide source IaC template, resource inventory including the Floating IP, and evidence the deployment succeeded **using code**, not manual Horizon creation.
4. **Denzel → team:** cross-check all evidence against [Milestone 1 rubric traceability](rubric_traceability.md); request teammate review for the planning pull request; reconcile filenames and runtime findings in the final Milestone 1 package.

## Collaboration rules
- Each person works in their own branch: Aroma `feature/openstack-iac`, Keza `feature/kubernetes-cluster`, Denzel `docs/milestone1-planning`.
- Use your **own GitHub account** for commits. Submit separate pull requests. Have another person review before merging. Merge only tested work.
- Never commit cloud admin passwords, private SSH keys, tokens, actual Kubernetes Secrets, filled `.tfvars` or Terraform state.
- Screenshots/command outputs must be **real, dated and sanitized**. Do not claim that a resource exists until observed.

## Actions/decisions to confirm
- [ ] Keza and Aroma accepted private GitHub repo invitations and can access the correct branches
- [ ] Aroma confirmed IaC tool, VM names and actual network/subnet CIDRs
- [ ] Keza selected NetworkPolicy-capable CNI and a nonoverlapping pod CIDR
- [ ] The team agreed on target app and NoSQL database for later migration
- [ ] Everyone knows the TA-confirmed team number used for `teamN` hostnames
- [ ] Azure public IP static status confirmed and sent to TA by **18 November**
- [ ] Instructor/Canvas checkpoint submission method and required upload files confirmed

## Contribution record (to complete from actual work)
| Member | Contribution to describe | Evidence link |
|---|---|---|
| Aroma | Exact infrastructure resources, configuration and fixes implemented | *Add own commits/PR and screenshots* |
| Keza | Exact Kubernetes setup, networking, validation and fixes performed | *Add own commits/PR and screenshots* |
| Denzel | Migration strategy, risk analysis, rollback, verification matrix and integration | [Planning PR #1](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/1) |

**Observed baseline, 15 November:** Denzel accessed Ubuntu and Horizon; 20 `devstack@` services appeared running; no instances were listed under Project or Admin and project overview showed zero routers/Floating IPs. This observation is historical and must be refreshed after new deployment work.

**Note:** For the final report and presentation, the assignment requires concrete work descriptions for **every** team member and contribution consistency with repository history. All members must present and understand the entire project.
