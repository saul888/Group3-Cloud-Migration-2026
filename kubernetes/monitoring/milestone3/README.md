# MongoDB exporter and monitoring integration — Milestone 3

This directory retains only the working MongoDB exporter manifest from Denzel's verification, in the same path referenced by Keza's PR #24. Keza's original monitoring and backup manifests are the canonical sources, not the normalized copies previously present here. The raw verification evidence remains at [evidence/milestone3/monitoring-backup](../../../evidence/milestone3/monitoring-backup/README.md).

## Integration and prerequisites

- PR #22: exporter Deployment, Service and ServiceMonitor, verification evidence and SLA handoff.
- PR #24: canonical baseline monitoring, dashboards, alerts and backup/restore: `kubernetes/monitoring/` and `kubernetes/backup/`. Merge #22 before #24, or coordinate the two; the #24 README references the exporter path here.
- PR #23: subsequent live hardening overlays under `kubernetes/hardening/`. After merging all three, use Keza's original Helm values with the PR #23 overlays (including the Blackbox CPU limit); do not replace the baseline Helm values with the overlay alone. See [PR #23](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/23).
- Working MongoDB rs0, namespace `flashtans-db`, Prometheus Operator CRDs, and John's merged MongoDB ingress NetworkPolicy must exist. Prometheus must discover ServiceMonitors in the database namespace. Securely provision `flashtans-db/mongodb-exporter-uri` with key `mongodb-uri`, referencing an authenticated monitoring user (clusterMonitor on admin and read on local, as documented by Keza). Verify the account and URI with an authorized DBA; never commit credentials. The backup user and Grafana admin Secret are separate prerequisites for Keza's stack.

On an authorized cluster, after the monitoring stack and Secret are ready, from repository root:

```sh
kubectl apply -f kubernetes/monitoring/milestone3/mongodb-exporter.yaml
kubectl -n flashtans-db rollout status deployment/mongodb-exporter --timeout=180s
kubectl -n flashtans-db get service mongodb-exporter
kubectl -n flashtans-db get servicemonitor mongodb-exporter
```

Check Prometheus for `mongodb_up = 1`, `sum by (type) (rate(mongodb_op_counters_total[2m]))`, and `sum(mongodb_connections{state="current"})`. Confirm that the Grafana DB operations and connections panels display data. TCP probes check the metrics port; successful scrapes and mongodb_up are needed to verify actual database access. The exporter was verified on the existing cluster; this handoff is not a fresh-install test. No live deployment is requested by this PR.

## Restore and reporting boundaries

Use only Keza's canonical corrected restore drill in PR #24, tested on 30 November and synchronized in commit 523bf13. Wait for a successful backup, verify its checksum, reserve the scratch database, and never target production with --drop. Historical evidence in this PR predates the correction; see [the later verification](https://github.com/saul888/Group3-Cloud-Migration-2026/blob/523bf13cf30fddfec1a0b7e23ffacbf14e9027fd/kubernetes/evidence/milestone3/restore-verification-20261130.md) and the evidence README for limitations. Do not apply the whole monitoring tree recursively or run a restore automatically. The final recorded availability and cross-team metrics are in [final-recorded-results](../../../docs/milestone3/final-recorded-results.md).

Historical normalized manifests remain in Git at commit `0b011626214d30e280f47dfebf4ed2c95dd8cf28` for auditability only.
