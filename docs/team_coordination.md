# Team Coordination — Group 3

**Milestone 1: 16 November 2026** · Phases 1–2

| Workstream | Owner | Current verification | Next deliverable |
|---|---|---|---|
| DevStack baseline | Aroma | SSH and Horizon accessible; 20 `devstack@` units observed running | Record exact environment versions and sanitized health evidence |
| OpenStack IaC | Aroma | Neither admin nor project Instances listed VMs on 15 Nov; no router/FIP in project overview | IaC template, plan/apply or Heat evidence, working networks, 3 VMs, router, security groups, FIP |
| Kubernetes | Keza | No `kubectl` cluster evidence supplied | Installation procedure, CNI/CIDR plan, 3 Ready nodes |
| Strategy and integration | Denzel | Draft prepared for review | Review PR, evidence index, integration report |

## Handoffs
1. Aroma uploads configuration and evidence, then confirms three VM private addresses, access method and firewall design with Keza.
2. Keza confirms chosen pod CIDR does not overlap tenant network, installs Kubernetes and records three `Ready` nodes.
3. Denzel cross-checks actual outputs against the assignment and links them in the evidence checklist.
4. Each member contributes commits under their own GitHub identity, opens a PR, gets another member's review and merges only validated work. Do not stage fabricated screenshots or claim that untested resources work.

## Decisions to confirm
- [ ] Team members' GitHub usernames and repo collaboration access
- [ ] Terraform or Heat
- [ ] Exact member-based VM names and IPs
- [ ] Pod CIDR / OpenStack network CIDRs
- [ ] NoSQL database and app choice
- [ ] Static Azure public IP confirmation and TA notification by 18 Nov
- [ ] Canvas-specific Milestone 1 file format and upload method

## Contribution evidence
Write what each member **actually did**, with commit and PR links. Avoid generic percentages. For the final presentation all members must understand the system, not just their section.

**Working branches:** Aroma `feature/openstack-iac`; Keza `feature/kubernetes-cluster`; Denzel `docs/milestone1-planning`.
