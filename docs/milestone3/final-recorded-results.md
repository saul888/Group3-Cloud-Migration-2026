# Group 3 — Milestone 3 final recorded results and report handoff

Prepared 30 November 2026 from the team's recorded experiments; not a new live test. Use these values consistently. PRs #21, #22, #23 and #24 must still be reviewed and integrated.

| Measure | Recorded result | Source |
|---|---|---|
| Docker Scout baseline / production | 31 / 0 CVEs; 1 critical and 15 high reduced to zero | [PR #21](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/21), docker-scout logs |
| HTTPS autoscaling, 29 Nov | 14,494 completed requests; ApacheBench reported 0 failures; 161.04 requests/s; p95 75 ms | [PR #21](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/21), final-autoscaling |
| HPA | CPU target 60%, peak 240% of requested CPU, 2 to 4 to 2 replicas | PR #21 |
| Pod self-healing, 29 Nov | 120/120 successful HTTP probes (100% during this test); 2/2 application replicas recovered, 11 products and 3 Team 3 products | PR #21, self-healing logs |
| Blackbox availability | 1,815/1,823 available samples; 8 failed; 99.5612% | [SLA measurements](../../evidence/milestone3/monitoring-backup/sla-measurements.txt) |
| MongoDB monitoring | mongodb_up = 1; approximately 0.07166 query operations/s and 29 current connections at the recorded checks | [Monitoring evidence](../../evidence/milestone3/monitoring-backup/README.md) |
| Restore drill, 28 Nov | 11 products, 0 customers, 0 orders, 3 Team 3 products; 0 failed documents; restore command elapsed 1 second | [Restore log](../../evidence/milestone3/monitoring-backup/restore-drill.txt) |
| Resource hardening | 27/27 audited regular workload container templates with CPU/memory requests and limits; 22/27 with both probes per recorded summary; five documented exceptions | [PR #23](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/23) |
| Monthly priced-component subtotal | $420.80 self-managed vs $576.70 managed; $155.90 difference, not complete TCO | [John's analysis](security-tco-pue.md) |

## SLA analysis and limitations

The Blackbox query evaluated a 24-hour lookback at 2026-11-29 14:01:57 UTC (16:01:57 Rwanda time), returning a single exporter series. Observed availability = 100 × 1815 / 1823 = 99.5612%. The actual coverage and first/last unique sample times have not been established. Missing scrapes, monitoring restarts and other gaps must not be interpreted as successful requests; the figure describes available samples only, not full 24-hour uptime or a provider guarantee. Eight unsuccessful samples are not an independently measured downtime duration. The previous 99.5551% snapshot is historical. The 100% self-healing result is from a different bounded test and must not replace the Blackbox figure.

Self-managed OpenStack/Kubernetes/MongoDB: Group 3 owns platform installation, control-plane and database operation, upgrades, security, backups, recovery, monitoring and application availability. Azure provides underlying VM infrastructure; all three nested VMs share a single Azure host failure domain. In a managed AKS/Atlas alternative, providers assume specified control-plane and database operations under their service terms; the customer still owns application code, workload configuration, data and access, network/security policy, monitoring, and end-to-end reliability. Provider commitments are service-specific, not directly comparable with this measured application ratio. No managed deployment was tested.

PUE is facility energy / IT energy; no site energy measurement was made. John's model compares priced components under stated assumptions, not equal service levels or actual invoices. Preserve the analysis caveats. See [security and TCO/PUE analysis](security-tco-pue.md).

The historical restore matched the tested dataset. The old script did not signal failed count/item validation through a nonzero exit; Keza is correcting this in PR #24. A corrected drill has not been independently executed here. The 1-second result describes the restore command for 11 documents, not end-to-end disaster recovery. The operation metric covers database-wide activity, not solely customer transactions. No fresh-cluster rebuild is claimed.
