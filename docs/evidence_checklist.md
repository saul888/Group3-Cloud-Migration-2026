# Milestone 1 — Evidence and Submission Checklist

**Milestone due:** Monday, 16 November 2026 · **Scope:** Phase 1 and Phase 2.  
**Rule:** Only check a box after the corresponding evidence has actually been inspected. Store sanitized files in `evidence/`; do not commit credentials, private keys, private tokens, state or populated secret configuration files.

## Denzel: Phase 1 planning (detailed rubric: 3 + 3 + 3 points)
- [ ] Clear **platform** migration strategy: why new OpenStack IaaS and 3-node Kubernetes architecture, with IaC and kubeadm
- [ ] Clear **database** migration/refactoring strategy: legacy MySQL → 3-member MongoDB/Cassandra NoSQL plus application/data model transformation
- [ ] Exactly **five migration-specific risks**, each with an **impact** and **specific mitigation**
- [ ] Concrete **OpenStack rollback** procedure
- [ ] Concrete **database migration rollback** procedure, including preserving source and reconciled counts
- [ ] Concrete **public access and TLS rollback** procedure, even though implementation is later
- [ ] Source document matches actual chosen IaC/CNI/app/database before submission
- [ ] Another team member reviewed planning [PR #1](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/1)

## Aroma: Phase 1 IaC (detailed rubric: 4 + 2 + 2 + 2 points)
- [ ] Terraform/Heat source committed to `feature/openstack-iac`, with clean reusable instructions
- [ ] **Single-run, reproducible** apply or Heat stack creation (no hand-made Horizon resources)
- [ ] `openstack network list` and `openstack subnet list` with correct tenant CIDRs
- [ ] `openstack router list` and supporting router interfaces
- [ ] `openstack server list` showing **three active VMs named after group members**
- [ ] `openstack floating ip list` and documented association
- [ ] `openstack security group list`, security group **rules**, least-privilege explanation
- [ ] NodePort rules restricted to DevStack host when ports are configured (rather than open to all)
- [ ] VM reachability and routing tested
- [ ] Screenshot(s) or sanitized command output attached with date and commit reference

## Keza: Phase 2 Kubernetes (detailed rubric: 4 + 2 points)
- [ ] Kubernetes installed via `kubeadm` or equivalent
- [ ] `kubectl` configured and functional
- [ ] `kubectl get nodes -o wide` shows **1 control plane + 2 workers**, all **Ready**
- [ ] `kubectl get pods -A` shows system/CNI pods healthy
- [ ] Calico or Cilium CNI documented (not Flannel alone)
- [ ] Pod CIDR and OpenStack subnet CIDRs recorded; **no overlap**
- [ ] CNI enforces NetworkPolicy, with an observed test or useful runtime evidence
- [ ] Installation, join and node networking steps written down; sanitized evidence uploaded

## Integration and submission
- [ ] Each teammate's files committed using **their own** GitHub account, with reviewed pull requests
- [ ] Documentation reflects actual deployed resource names and addresses
- [ ] Planning strategy and rollback remain in repo
- [ ] OpenStack/Kubernetes evidence cross-linked in [rubric traceability](../docs/rubric_traceability.md)
- [ ] A teammate verified 3 VMs and 3 Ready nodes from real output
- [ ] Official **Milestone 1 checkpoint upload instructions** checked in Canvas (the supplied PDF specifies phases/date but not a standalone Milestone 1 file format)
- [ ] Screenshots show no passwords, SSH private keys, tokens, kubeconfig credentials or populated state files

## Context and later deadlines
- [ ] Confirm public Azure VM IP is **static** and send it to TA **by Wednesday, 18 November 2026**
- [ ] Confirm TA-assigned team number for `app.teamN.group9.xyz` and `monitor.teamN.group9.xyz`

**Time-bounded observation (15 Nov):** Ubuntu SSH and Horizon worked and 20 DevStack services were reported active. Instances were absent from Project and Admin listings, and project overview reported zero routers/Floating IPs. **These results do not establish the status of subsequent deployments.**
