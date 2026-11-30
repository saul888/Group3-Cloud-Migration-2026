# Milestone 3 — final coordinated HTTPS autoscaling test

Contributor: Denzel Ogero Mboya Andrew (dmboya), Group 3. Test date: 29 November 2026. This supplements, rather than replaces, the [27 November preliminary evidence](../preliminary-autoscaling/README.md) and [Docker Scout results](../docker-scout/README.md).

## Configuration and method

Existing Flash Tans deployment (`flashtans/flashtans-app`), HPA `autoscaling/v2`, minimum 2, maximum 4, CPU target 60% relative to the configured 100m CPU request. Metrics Server was already operational. Prometheus and Grafana were available for this coordinated test. A single timestamped HPA watch was running throughout the test and recovery. ApacheBench generated read-only HTTPS storefront traffic:

```sh
ab -t 90 -n 20000 -c 10 -s 10 https://app.team3.group9.xyz/
```

The test used TLS 1.3, concurrency 10, and the HTTPS hostname on port 443. No manual replica changes were made to produce the observed scaling cycle.

## Measured results

| Measure | Result |
|---|---:|
| Duration | 90.001 s |
| Completed requests | 14,494 |
| ApacheBench reported failed requests | 0 |
| Throughput | 161.04 requests/s |
| Mean request time | 62.095 ms |
| Median latency | 60 ms |
| p95 latency | 75 ms |
| p99 latency | 87 ms |
| Maximum latency | 144 ms |
| Peak observed HPA CPU | 240% of requested CPU |
| Replica cycle | 2 → 4 → 2 |
| Recovery HTTP status | 200 |
| Recovery HTTPS response time | 0.491007 s |

## Timestamped observations (UTC, 29 November)

| Time | Observation |
|---|---|
| 09:56:37 | HPA baseline: 4%, two replicas |
| 09:59:05 | Load start |
| 09:59:39 | HPA 229%, two replicas |
| 09:59:54 | HPA 240%, four replicas |
| 10:00:36 | Load end |
| 10:01:24 | HPA 4%, four replicas retained |
| 10:06:10 | HPA 3%, two replicas |
| 10:06:25 | HPA 4%, two replicas |

The observed scale-up occurred 49 seconds after the recorded load start; this is a watch observation, not an exact pod-readiness latency. Kubernetes events independently report `SuccessfulRescale` to four because CPU exceeded target and to two because all metrics were below target. Final HPA conditions are AbleToScale=True and ScalingActive=True. ScalingLimited=True/TooFewReplicas is consistent with the configured minimum at idle. Final application pods are both Ready/Running with zero restarts. All three MongoDB pods report 2/2 Running; this is a pod-health observation, not an independent database restore or replication test.

## Required screenshots

- [HPA scale-up](hpa-live-scale-up.png): timestamped CPU spike and replica increase.
- [Grafana scale-up](grafana-scale-up.png): corresponding application CPU and memory per pod, desired and available replicas rising to four.
- [HPA full cycle](hpa-complete-cycle.png): 2 → 4 → 2 with timestamped CPU readings.
- [Grafana full cycle](grafana-complete-cycle.png): application CPU spike, memory readings for four pods, and desired/available pod counts rising and returning to baseline. Node CPU and memory panels show one displayed exporter instance (10.30.0.238:9100), not a cluster aggregate.
- [Benchmark output](https-load-results.png): actual completed requests, throughput and latency distribution.
- [Baseline dashboard](grafana-baseline.png) and [load in progress](https-load-in-progress.png): supplementary evidence.

Grafana's displayed time labels are consistent with UTC+02:00 (approximately 12:00 local corresponds to 10:00 UTC). HPA CPU is instantaneous utilization relative to requested CPU; Grafana per-pod CPU is plotted in cores using its own sampling/aggregation, so the values are not expected to be numerically identical. The memory graph records the additional pods and memory usage, not a memory-triggered scaling event.

## Original logs and scope

The eight text files are extracted byte-for-byte from `original-final-evidence.tar.gz`; the seven PNGs are unmodified user screenshots. See `hpa-live-watch.txt`, `https-load-test.txt`, `load-start.txt`, `load-end.txt`, `hpa-final-recovery.txt`, `pods-final.txt`, `database-final.txt`, and `https-final-recovery.txt`. The source archive is retained for provenance. The SSH disconnect occurred after recovery was captured; the watch file was preserved.

This test establishes successful bounded HTTPS autoscaling and recovery, not a long-term SLA, a production capacity limit, or correctness of every possible business transaction. The earlier Grafana MongoDB DOWN indication was not resolved by this autoscaling experiment itself. Keza's monitoring dashboard and Secret, John's exporter NetworkPolicy permission, and Denzel's subsequent working exporter deployment and verification are documented in [PR #22](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/22) and [PR #24](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/24). Later evidence shows working operation-rate and connection panels. The shared final report, runbook integration, genuine teammate review and merge remain separate deliverables.
