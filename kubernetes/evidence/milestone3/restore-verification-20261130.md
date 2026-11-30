# Corrected backup and restore verification — 30 November 2026

Implementation and live experiments: Uwimbabazi Keza. Denzel captured the live kubectl output from john at 19:29:17 UTC and supplied the two original YAML files for repository synchronization. Both source specifications matched their last-applied configuration in that output. The log files here are verbatim selected job-log sections from the supplied terminal transcript (not independently rerun); no passwords, Secret values or database archive contents are included.

| Job | Observed condition | Time UTC |
|---|---|---|
| backup-manual-2 | Complete=True; succeeded: 1 | 17:27:02–17:27:08 |
| mongodb-restore-drill | Complete=True; succeeded: 1 | 17:27:08–17:27:14 |
| mongodb-restore-drill-failtest | Failed=True; failed: 1; BackoffLimitExceeded | 17:28:08–17:28:14 |

The forced mismatch changed expected product count in memory from 11 to 12, not the production dataset or archive manifest. The corrected script calls quit(1) on failed verification; the job state confirms failure (container exit-code field was not separately captured). Both tests restored into the reserved scratch namespace, checked archive checksum, reported 11 successful document restores with zero restore-tool failures, and cleaned scratch collections. At the later recovery check, all three nodes Ready, two app replicas Running, three MongoDB pods 2/2 Running, Grafana and Prometheus Running, public app HTTP 200, monitor HTTP 302, TLS verification 0 for both. No production restore or concurrent-write consistency test is claimed.
