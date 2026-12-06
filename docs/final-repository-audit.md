# Final repository audit — 30 November 2026

Basis: merged main at c03c1172e0b58215267cba015f8ef6a9271c4c75; official Fall26_04-646A_Final_Exam_Project-1.pdf and Canvas Final Exam Project 2026.pdf detailed rubric. Repository/evidence inspection, not an independent live rerun or awarded marks.

| Rubric area | Weight | Evidence and remaining work |
|---|---:|---|
| Planning & analysis | 15 | [Strategy/risk/rollback](milestone1_planning.md); [SLA/TCO/PUE](milestone3/security-tco-pue.md). 99.5612% of available samples; no measured facility PUE or actual full TCO. |
| OpenStack automation | 10 | [Terraform](../infrastructure/terraform/), [Milestone 1 evidence](../evidence/milestone1/infrastructure/); current security.tf limits SSH and ingress NodePorts to host source. Existing deployment validated historically; clean apply not rerun. |
| Kubernetes | 15 | [Cluster](../kubernetes/README.md), [HPA and self-healing](../evidence/milestone3/autoscaling/), [hardening](../kubernetes/hardening/README.md). Final effective-pod audit: 28/28 regular workload types and 47/47 active instances have both probes and all four resource fields. CSI probes injected at admission, operator template unchanged. Static pods, init containers and Jobs excluded; rubric score not guaranteed. Live demonstration pending. |
| App and database migration | 15 | [Milestone 2 index](milestone2_submission_index.md): 3-member rs0 and PVCs, both app sources and Dockerfiles, ETL with reconciliation, legacy UI/SQL evidence, 8 imported/11 total, 3 Team 3 items; live demonstration pending. |
| Public access/TLS | 10 | [Public access](../infrastructure/public-access/README.md): both domains, staging then production, redirects, FIP HTTPS 30443, Horizon restricted. External populated storefront screenshot and live demo still required/useful; raw 30300 not separately tested and not an explicit requirement. |
| Security & supply chain | 10 | [Scout](../evidence/milestone3/autoscaling/docker-scout/README.md), [NetworkPolicy](../infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml), [Grafana/secret scan](../evidence/milestone3/cluster-hardening/). Zero fixable critical/high detected in scanned v2.0.3 at scan time, two residual Scout policy categories; historical secret scan coverage limited. MongoDB 4.4 EOL/AVX constraint disclosed. |
| Teamwork | 5 | Three named contributors and merged PRs. #19/#21 peer approval on current revisions; #22 reviewed with requested doc follow-up; #23 earlier peer review plus later documentation update and author verification; #24 John's peer comments and authorized AI-assisted review approval. Do not claim independent peer approval of every latest revision. Contribution appendix in final PDF and slides still required. |
| Report/presentation/code/README | 20 | Code and manifests present; [deployment guide](deployment-guide.md) improves integration instructions. Clean rebuild and exact DevStack/secure Metrics Server bootstrap remain unverified. Final PDF 10–20 pages, diagram internet→pod, 1–2 page runbook, slides, all-member 10-minute live demo and Q&A pending. |

## Phase 5 implementation evidence

[Final results](milestone3/final-recorded-results.md) and [monitoring/backup](../evidence/milestone3/monitoring-backup/) cover required security, Docker Scout, dashboard/alert firing, daily PVC backups and timed restore, HPA load/Grafana and final analysis. Corrected normal/failure [restore verification](../kubernetes/evidence/milestone3/restore-verification-20261130.md) is now on main. All recent implementation PRs #19/#21/#22/#23/#24 merged. Historical #13 kickoff plan superseded by #15–17 and #19; closed without merge.

## Before final submission

- Confirm Canvas milestone 3 submission; GitHub is not Canvas. Final deadline Dec 6 before 11:59 PM; presentation Dec 7.
- Obtain teammate review of final documentation PR. CSI probe gaps addressed through a narrow admission policy; verify policy files and audit scope. Do not claim full marks before grading.
- Verify actual final live health, public storefront with three products, Grafana, database status, and TLS externally. Check full README for fresh install, including missing host bootstrap details and untested secret/metrics setup. Do not risk existing deployment for an unnecessary rebuild.
- Reconcile final report with rubric and evidence; add architecture, runbook and detailed individual contributions. Prepare slides, rehearse all demo items and Q&A.
- Preserve original test evidence; distinguish measured results, historical observations, estimates and limitations.

No grade prediction or claim of full compliance. This audit has not changed the running environment.

## December 6 live verification addendum

The existing cluster recovered after the Azure restart. See [December 6 evidence](../evidence/final-verification/2026-12-06/README.md) for the current cluster, database, monitoring, backup and independent Windows HTTPS/API checks. All three Team 3 products remain present. Resource coverage is still 27/27; both probes 22/27. All three original storefront screenshots are now uploaded and their Git blob hashes match the supplied files. Historical sample availability remains distinct from the 10/10 samples after restart. No fresh rebuild or full production restore is claimed.

December 6 follow-up: the cert-manager controller readiness patch passed the rollout and health checks; the [follow-up log](../evidence/final-verification/2026-12-06/controller-probe-followup.txt) records 23/27 fully configured regular workload templates (supersedes 22/27 for the current deployment). Four exceptions remain. The patch uses the existing liveness handler as a limited process-health readiness gate.

December 6 second follow-up: cainjector metrics responded, both HTTP metrics probes were configured and rollout succeeded, all certificates/nodes Ready and application ready. Audit now 24/27 regular templates. These are process-response probes, not dedicated certificate injection health endpoints. The pod was 22 seconds old at capture; liveness starts at 30 seconds, so sustained liveness remains to be checked. See [recorded output](../evidence/final-verification/2026-12-06/cainjector-probe-followup.txt).

Third December 6 follow-up: Tigera metrics enabled on loopback and rollout succeeded; Calico, nodes, certificates, app healthy. Audit: 25/27 regular workload templates (supersedes earlier counts). Both remaining exceptions are operator-managed CSI containers; see the hardening README for pinned upstream limitations. The operator's 60-second liveness initial delay had not yet elapsed at capture. [Recorded output](../evidence/final-verification/2026-12-06/tigera-probe-followup.txt).

December 6 CSI follow-up: Tigera remained Ready with zero restarts after 10 minutes. All three CSI DaemonSet pods were Ready, csi.tigera.io registered on all three nodes, registrar startup logs showed successful GetPluginInfo and plugin_registered:true. Cluster and application remained healthy. [Evidence](../evidence/final-verification/2026-12-06/csi-stability-followup.txt). No CSI probes added; last explicit audit 25/27 regular workload templates. The literal rubric requires both probes and resources on every container; two vendor-managed exceptions remain and TA acceptance is not established.

## Deployment guide follow-up — December 6

Updated the ordered guide with fresh-lab SSH key preparation, Terraform saved plan, isolated legacy MySQL container example, private migration tunnel, staging/production issuer sequence, explicit kubelet-serving CSR inspection and Metrics Server install, and the December 6 hardening instructions. Corrected the historical Terraform README host and security information and obsolete monitoring merge-order note. These are source-based instructions, not new successful experiments. The original DevStack bootstrap/local.conf and initial Terraform apply transcript have not been recovered; a complete clean rebuild is still untested. Do not claim the rubric's one-run infrastructure recreation or from-scratch end-to-end installation was independently demonstrated. Original state workspace read-only audit and John review remain pending.

The original state workspace read-only verification has now passed on December 6 (superseding the pending audit above). See [Terraform live verification](../evidence/final-verification/2026-12-06/terraform-live-verification.txt). The original apply transcript remains outstanding; no fresh deployment performed and no grading guarantee.

## Final CSI probe rollout — December 6

Supersedes earlier probe counts and exceptions. After the first policy dry run failed due to CEL typing, the corrected typed-object policy and binding were accepted; a subsequent dry-run Pod showed all three containers with probes and resources. Denzel's node was tested first, then Keza and John sequentially. Both HTTP endpoints returned ok on each node; all nine CSI containers Ready, zero restarts, all three CSINode registrations present, Calico Available/not degraded, three nodes and three certificates Ready, application readiness passed. Final effective-Pod configuration audit 28/28 regular workload types and 47/47 active instances. The operator-generated DaemonSet remains 25/27 across regular workload templates before injection; that earlier template audit is not the effective live configuration count. The policy is version/name/label/namespace scoped and CREATE-only; fail-open Ignore avoids blocking Pod creation but requires monitoring for missed mutation. No claim about static pods, init containers, finite Jobs, all future pods, or full rubric score. [Canary evidence](../evidence/final-verification/2026-12-06/csi-canary-verification.txt) and [final rollout](../evidence/final-verification/2026-12-06/csi-final-rollout.txt). Policy JSON was reconstructed from the actual successful submitted commands; compare normalized live specs with Git before closing review.
