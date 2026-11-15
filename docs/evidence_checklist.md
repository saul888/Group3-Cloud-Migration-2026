# Milestone 1 Evidence Checklist

Use dated screenshots and command-output files in `evidence/`. Review screenshots for passwords, tokens, private key material, admin credentials and secret environment variables **before** committing.

## Phase 1 — Aroma
- [ ] IaC template and its versioned Git commit
- [ ] Successful Terraform plan/apply or Heat deployment log
- [ ] OpenStack networks and subnets listing
- [ ] Virtual router listing
- [ ] Security groups and least-privilege rules
- [ ] Three team-member-named VMs `ACTIVE` and accessible
- [ ] Floating IP allocated/provisioned through IaC
- [ ] Reproducibility notes without relying on manual Horizon resource creation

## Phase 2 — Keza
- [ ] `kubectl get nodes -o wide` shows control plane + two workers `Ready`
- [ ] `kubectl get pods -A` shows healthy system/CNI pods
- [ ] Calico or Cilium NetworkPolicy capable CNI
- [ ] CIDR comparison to show pod network does not overlap OpenStack
- [ ] Documented control-plane initialization and worker join process

## Planning and integration — Denzel
- [ ] Migration approach explicitly covers platform **and** database
- [ ] Five risks, each with impact and concrete mitigation
- [ ] Rollback for OpenStack infrastructure, database migration and public access
- [ ] Recorded team responsibilities, individual commits, PR reviews
- [ ] Rubric check plus milestone upload requirements confirmed

## Known baseline 15 November 2026
Login and Horizon verified; no instances in Project or Admin listings; no router/FIP shown in project overview. This is **not** evidence of IaC or Kubernetes completion.

**Milestone 1 due: Monday 16 November 2026.** Separate DNS dependency: confirm static public IP with TA by Wednesday 18 November.
