# Group 3 — Enterprise Cloud Migration

CMU Africa · 04-646A Cloud Computing Systems · Fall 2026

Flash Tans was migrated from MySQL to a three-member MongoDB replica set on Kubernetes running on OpenStack/DevStack inside an Azure VM. Public HTTPS terminates at Traefik; monitoring, daily backups, restore verification and HPA are implemented.

- App: https://app.team3.group9.xyz
- Grafana: https://monitor.team3.group9.xyz (authenticated)
- [Full deployment sequence](docs/deployment-guide.md)
- [Final repository and rubric audit](docs/final-repository-audit.md)
- [Migration strategy and rollback](docs/milestone1_planning.md)
- [Milestone 2 evidence and report](docs/milestone2_submission_index.md)
- [Phase 5 final recorded results](docs/milestone3/final-recorded-results.md)
- [Security, SLA, TCO and PUE](docs/milestone3/security-tco-pue.md)

## Architecture

Internet → Azure NSG → Apache TCP 80 (hostname forwarding) or HAProxy TCP 443 (TLS passthrough) → OpenStack Floating IP 172.24.4.107:30080/30443 → Traefik → app Service:80 → app pod:3000 → MongoDB rs0:27017. The monitor hostname routes to Grafana instead. TLS terminates in Kubernetes. Three nested nodes share a single Azure host failure domain.

## Deploy from scratch

Use the [ordered deployment guide](docs/deployment-guide.md) for host prerequisites, Terraform, kubeadm/Calico, MongoDB/storage/secrets, legacy migration, application, ingress/TLS, secure Metrics Server/HPA, monitoring, backups and hardening. The guide links the actual component instructions and manifests and distinguishes historical results from fresh-install validation. Do not execute the entire sequence against the existing deployment; the combined fresh rebuild has not been tested.

## Evidence and contributions

| Member | Specific contributions |
|---|---|
| John Akech | Terraform/OpenStack, routing, TLS, security groups, database NetworkPolicy, original security/TCO/PUE analysis |
| Uwimbabazi Keza | Kubernetes/Calico, MongoDB replica set and storage, application/Grafana deployment, monitoring, alerting, backup and corrected restore tests |
| Denzel Ogero Mboya (dmboya) | Strategy, legacy MySQL baseline, refactor and ETL/reconciliation, Docker Scout, secure Metrics Server/HPA, load/self-healing tests, shared hardening and evidence integration |

[Infrastructure](infrastructure/) · [Kubernetes](kubernetes/) · [Application code](application/) · [Evidence](evidence/)

Recorded results: 8 legacy products migrated into a destination with 3 preexisting products (11 total); all three Team 3 items verified. Scout reported 31→0 CVEs at scan time; HPA 2→4→2; 14,494 HTTPS requests, zero reported failures, p95 75 ms. Backup/restore normal and deliberate failure tests verified. Blackbox availability 99.5612% of available samples, not a complete 24-hour SLA. Final December 6 effective-pod audit verified both probes and CPU/memory requests and limits for 28/28 regular workload container types and 47/47 active instances (including the new CSI health sidecar). The operator-generated CSI DaemonSet template itself is unchanged; admission injects the configuration at pod creation. Static control-plane pods, init containers and Jobs were excluded. [Latest verification evidence](evidence/final-verification/2026-12-06/).

Never commit populated Secrets, private keys, kubeconfig, Terraform state or database backup archives. Preserve original evidence and use teammate-reviewed PRs. GitHub integration is not Canvas submission.

## Dates

Milestone 1: 16 Nov; Milestone 2: 23 Nov; Milestone 3: 30 Nov; final submission: 6 Dec before 11:59 PM; final presentation: 7 Dec 2026. Final PDF, slides and live demonstration are separate deliverables.
