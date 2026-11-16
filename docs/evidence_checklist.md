# Milestone 1 — Final Evidence and Submission Checklist

**Group 3 · Due Monday 16 November 2026 · Scope: Phase 1 and Phase 2**  
**Status basis:** Code/files were verified in GitHub, and seven contributor PNG screenshots were subsequently uploaded and visually inspected in conversation. These show captured command results, not a freshly executed independent live test. Unchecked items must not be represented as complete.

## Denzel Mboya — Planning (rubric 3 + 3 + 3 points)

- [x] Platform migration strategy: Terraform-provisioned OpenStack → kubeadm 3-node Kubernetes with Calico, with justification
- [x] Database migration strategy: legacy MySQL → **proposed MongoDB** document refactoring, 3-member StatefulSet replica set, ETL and reconciliation (Phase 3 plan only)
- [x] **Five** migration-specific risks, each with impact and concrete mitigation
- [x] OpenStack/Terraform failure response with trigger, owners, plan review and success gate
- [x] Database migration rollback including backup, write reconciliation and previous application release
- [x] Public routing/DNS/TLS rollback including validated proxy configuration and Horizon isolation
- [x] Kubernetes/Calico recovery guidance
- [x] All planning source files present in `docs/`
- [ ] **Team decision still needed:** formally agree on MongoDB versus Cassandra before Phase 3; update docs if the decision differs
- [ ] **Peer review still needed:** another teammate's review of Denzel Mboya's changes. No GitHub review submissions were recorded before the previous merges.

## John Akech — OpenStack / Terraform (rubric 4 + 2 + 2 + 2 points)

- [x] Terraform source available in `infrastructure/terraform/`
- [x] Terraform validation and a zero-change plan screenshot present; the uploaded `13-terraform-plan-reverification.png` was visually inspected and shows `No changes` **while still refreshing older all-ports `internal_tcp` and `internal_udp` resources**
- [x] Network `group3-k8s-network`, subnet `10.30.0.0/24`, router defined in Terraform with supporting screenshots
- [x] Member-named VMs `john`, `denzel`, `keza` and Floating IP `172.24.4.107` documented and evidenced
- [x] Terraform `security.tf` changed from all-ports ingress to restricted Kubernetes/Calico ports
- [x] Screenshots 16–18 uploaded and **visually inspected**: live security rule listing has explicit internal ports, post-hardening nodes remain Ready and Calico pods Running; pod test returns `cross-node-ok`
- [x] SSH/cloud-init and node connectivity screenshots uploaded
- [x] Confirm provided PNGs clearly display successful security listing, cluster health, and a pod connectivity test. Pod source/destination **placement was not shown**, so actual different-node route remains to verify separately if needed
- [x] Typha pods appear Running in the Calico screenshots, supporting the presence of its designated TCP 5473 rule
- [ ] Confirm whether SSH source `172.24.4.0/24` can be narrowed; coordinate any live change with Uwimbabazi Keza
- [x] **Post-hardening Terraform plan independently inspected** in the supplied `19-terraform-post-hardening-plan.png`: authenticated `stack` session, `terraform plan -no-color`, refreshed hardened ingress resources (kubernetes_api, kubelet, calico_vxlan, calico_typha, internal_ssh), no old internal_tcp/internal_udp resources; output: `No changes. Your infrastructure matches the configuration.`
- [ ] **Single-run-from-scratch recreation** is not independently demonstrated by Terraform validation/state/no-change plan; obtain safe original apply logs if available; do **not** destroy or recreate live resources to collect a screenshot
- [ ] **Application NodePorts** are not yet configured (later phases); when added, ingress must be limited to the DevStack host and tested

## Uwimbabazi Keza — Kubernetes / Calico (rubric 4 + 2 points)

- [x] Uwimbabazi Keza's own GitHub commit and merged PR #5 contain kubeadm preparation script, rebuild instructions, Calico configuration and evidence folder
- [x] Documentation records `john` as control-plane, `denzel` and `keza` as worker nodes
- [x] Screenshot file `kubernetes/evidence/three-nodes-read.png` committed and described as three `Ready` nodes
- [x] Screenshot file `kubernetes/evidence/cluster-pods.png` committed
- [x] Screenshot file `kubernetes/evidence/calico-pod-cidr-confirmation.png` committed
- [x] Calico VXLAN manifest defines pod network `10.244.0.0/16`; no overlap with OpenStack `10.30.0.0/24`
- [x] Sanitized installation/join procedure (token/hash placeholders only) and read-only evidence script available
- [x] Directly inspected all three uploaded Kubernetes PNGs: all nodes Ready, all displayed system/Calico pods Running (zero restarts), effective pod CIDR `10.244.0.0/16`
- [ ] Optional additional status proof: Uwimbabazi Keza runs `kubectl get tigerastatus` on john and confirms `AVAILABLE=True`, `DEGRADED=False`
- [x] The uploaded post-hardening screenshot confirms all three nodes remained `Ready` and listed Calico pods Running
- [ ] Exact `kubectl get tigerastatus` Available/Degraded flags were not shown
- [ ] A successful **NetworkPolicy enforcement test** would strengthen full-credit evidence; Calico's capability/installation alone does not show policy enforcement was exercised
- [ ] The rebuild script is documented as **not tested end-to-end**; don't represent it as a tested one-command fresh deployment

## Integration — Denzel Mboya

- [x] Each member has attributable commits: Denzel Mboya/strategy, `jakech-sys`/Terraform, `MwizaKeza`/Kubernetes
- [x] PRs #1 through #7, including the Kubernetes and security PRs, were merged to `main`
- [x] Source and screenshots are organized in `docs/`, `infrastructure/`, `kubernetes/`, and `evidence/`
- [x] Final audit links the nine Phase 1–2 detailed-rubric criteria to actual source/evidence
- [x] Current documentation distinguishes present files, contributor-reported results and unverified live checks
- [ ] **Course requires cross-member reviewed pull requests.** No formal GitHub reviews were recorded for PR #5 and #6 before merging. Obtain genuine teammate review/feedback; do not create an approval on another person's behalf
- [x] Seven supplied PNGs directly inspected: legible terminal outputs and no visible password/token/private-key material. Screenshots in other repository directories still require the same pre-submission inspection
- [ ] **Confirm checkpoint submission mechanism in Canvas** (the assignment PDF specifies Phase 1+2 and the date but does not supply a separate Milestone 1 file format); upload/submit there; GitHub merge alone is not a Canvas submission
- [ ] Verify Canvas shows the submission/receipt after upload

## After this checkpoint

- [ ] **By Wednesday 18 Nov 2026:** confirm that Azure public IP `102.133.163.20` is static and submit it to the TA. Do not send internal OpenStack Floating IP `172.24.4.107` instead.
- [ ] Confirm TA-assigned team number and hostnames for next week's public DNS/TLS phase.
- [ ] Phase 3–4 (application/DB migration and TLS): due 23 Nov; **not a Milestone 1 requirement**.

**Source:** `Fall26_04-646A_Final_Exam_Project-1.pdf` and `Final Exam Project 2026.pdf`. Related: [strategy/rollback](milestone1_planning.md), [rubric traceability](rubric_traceability.md), [submission audit](milestone1_submission_audit.md), [submission guide](milestone1_submission_guide.md).
