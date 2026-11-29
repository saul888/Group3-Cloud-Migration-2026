# Milestone 3 — monitoring and backup verification

29 November 2026, Group 3. Uwimbabazi Keza implemented the monitoring stack, dashboard, backup and restore workflow and prepared the exporter Secret. John Akech enabled the exporter ingress rule. Denzel Mboya deployed the exporter using the existing Secret, verified the original dashboard and collected this evidence. These are distinct contributions; no teammate review is claimed by this package.

## Verified results

- Prometheus and Alertmanager: kube-prometheus-stack 94.2.0; Blackbox chart 12.0.0 (v0.29.1); existing provisioned Grafana dashboard retained without UI changes.
- HTTPS Blackbox target `https://app.team3.group9.xyz` at 30-second intervals; `probe_success` and response time plotted. Certificate remaining: 83.6306 days. Availability: 99.55506117908787% of available samples in a 24-hour lookback, not a measured full 24 hours or long-term SLA. Monitoring was installed on Nov 28 at about 22:49 UTC; collect actual sample count/window for final SLA analysis. A deliberately induced downtime was reported by Keza; the query alone does not establish its cause or exact duration.
- `FlashTansAppUnreachable` configured for 2 minutes of failed probes, and `max_over_time(ALERTS{alertname="FlashTansAppUnreachable",alertstate="firing"}[24h])` returned 1. The rule also has a TLS expiry warning below 14 days and a MongoDB availability alert. Historical alert firing verified, not external notification delivery.
- MongoDB exporter `percona/mongodb_exporter:0.40.0`: running with the existing Secret, queried from Prometheus. `mongodb_up` returned 1; query rate returned approximately 0.07166/s at the earlier check. The original dashboard displays operation rates by type and approximately 29 current connections. Screenshot `grafana-mongodb-operations-connections.png` verifies both panels. Rates include database-wide activity, not solely customer requests. Initial exporter logs contained URI parsing errors, but subsequent live scrapes and dashboard data succeeded; no claim of error-free startup.
- Daily CronJob at 02:00 UTC, 5 GiB PVC, retention seven archives. Scheduled backup logs show 11 product documents, 0 customers and 0 orders; gzip archive and SHA-256 sidecar produced. Backups include authentication-related admin data and must remain private; archive contents are NOT included here.
- Restore drill (Nov 28): checksum OK; application collections restored into `restore_drill`, 11 documents successful, 0 failed, counts matched 11/0/0, all 3 Team 3 items present. Restore command elapsed 1 second for this data size (not a general recovery-time guarantee). Scratch collections removed. Production was not overwritten. Existing drill script prints a mismatch but does not explicitly exit nonzero on count mismatch; inspect its log result and three items, not only Job completion. It uses a reserved scratch database name and `--drop`; never point it at production collections. Local PV is not off-site disaster recovery.

## Evidence index

- `backup-scheduled.txt`, `restore-drill.txt`: original job logs.
- `uptime-24h.json`: `100 * avg_over_time(probe_success{target="flashtans-app"}[24h])`.
- `certificate-expiry.json`: `(probe_ssl_earliest_cert_expiry{target="flashtans-app"} - time()) / 86400`.
- `alert-firing-proof.json`: historical firing query above.
- `blackbox-monitor-observed.yaml`: observed Helm-managed ServiceMonitor; not an independent apply target.
- Two unmodified dashboard screenshots: availability and database reachability (earlier capture, includes edit UI), and original operations/connections panels (later capture).
- Reusable manifests and Helm values: [`kubernetes/monitoring/milestone3`](../../../kubernetes/monitoring/milestone3/README.md). No Secret objects or backup archives are committed.

The config exports were normalized by removing server-managed metadata, status, the bound PVC volume name, and generated restore Job selectors/labels. The existing dashboard data, workload settings and command scripts were preserved. No normalized manifest was reapplied or tested on a fresh cluster by this packaging process.
