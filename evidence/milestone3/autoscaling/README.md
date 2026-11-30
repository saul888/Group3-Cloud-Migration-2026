# Milestone 3 — application security and autoscaling

Owner: Denzel Ogero Mboya (dmboya).
Status as of 30 November 2026: application security, Metrics Server, HPA, coordinated HTTPS/Grafana testing and pod self-healing verified on 29 November. Individual evidence is ready for teammate review; shared report and merge are pending.

## Verified implementation

| Work | Recorded result | Evidence |
|---|---|---|
| Docker Scout baseline and production comparison | 31 reported findings reduced to zero, including all 16 fixable critical/high findings | [Docker Scout evidence](docker-scout/README.md) |
| Running image identity | Registry index, linux/amd64 manifest and runtime configuration digest linked | [Image identity](docker-scout/kubectl_live_image_identity.txt) |
| Metrics Server v0.8.1 | Secure kubelet serving certificates issued on all three nodes; Metrics API Available=True | [Metrics Server and preliminary test](preliminary-autoscaling/README.md) |
| CPU HPA | 2–4 replicas, 60% utilization of a 100m CPU request; dry run and live deployment verified | [HPA manifest](../../../kubernetes/app/50-hpa.yaml) |
| Preliminary HTTPS load | 14,640 completed requests in 90.007 seconds, 0 reported failures, 162.65 requests/s | [Benchmark log](preliminary-autoscaling/https-preliminary-02.txt) |
| Scale-up and recovery | Recorded peak 225% CPU relative to requests; 2 → 4 → 3 → 2 replicas; recovery HTTP 200 | [Watch log](preliminary-autoscaling/hpa-preliminary-watch.txt), [events](preliminary-autoscaling/hpa-scale-down.txt), [recovery](preliminary-autoscaling/https-after-recovery.txt) |

Prior Phase 3 evidence: [application migration](../../milestone2/application-migration/). The detailed evidence READMEs record the residual license/attestation policy findings, certificate backup limitation and overlapping preliminary watch sessions. Original logs are preserved. Zero detected CVEs is not a claim that the whole cluster is vulnerability-free.

## Final coordinated test — 29 November 2026

The [final test evidence](final-autoscaling/README.md) supersedes the preliminary test for the coordinated-monitoring requirement, while preserving both test histories. ApacheBench completed 14,494 HTTPS requests in 90.001 seconds with zero reported failures, 161.04 requests/s and p95 latency of 75 ms. The timestamped HPA watch records a peak of 240% of requested CPU and a 2 → 4 → 2 replica cycle. Grafana screenshots capture application CPU, per-pod memory and desired/available replicas in the same test window. Recovery returned HTTP 200; two application pods were Ready/Running with zero restarts. All three MongoDB pods were 2/2 Running at the final check.

- [Benchmark log](final-autoscaling/https-load-test.txt)
- [Timestamped HPA watch](final-autoscaling/hpa-live-watch.txt) and [live scale-up screenshot](final-autoscaling/hpa-live-scale-up.png)
- [Grafana scale-up](final-autoscaling/grafana-scale-up.png) and [complete cycle](final-autoscaling/grafana-complete-cycle.png)
- [Recovery conditions/events](final-autoscaling/hpa-final-recovery.txt) and [HTTPS recovery](final-autoscaling/https-final-recovery.txt)

The test does not establish long-term SLA availability or independent database correctness. The database exporter/DB-query panel was verified separately later on 29 November and is documented in [PR #22](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/22). Do not use the earlier dashboard's MongoDB DOWN indication as the final status.

## Pod self-healing — 29 November 2026

The separate test deleted one application pod while another remained running. Kubernetes automatically created a replacement, restored 2/2 ready replicas, and 120/120 HTTP probes succeeded. The product endpoint retained 11 products, including three Team 3 items; all three nodes remained Ready and Calico healthy at the final check. This is 100% observed availability during that bounded test, not the longer Blackbox availability ratio (99.5612% of available samples in PR #22).

Evidence: [report](../self-healing/self-healing-report.txt), [HTTP probe log](../self-healing/http-availability.txt), [test script](../self-healing/self-healing-test.sh). Original files were committed in `22af62d`.

Use the final coordinated autoscaling results above rather than the preliminary benchmark for the report. See [PR #22's consolidated results](https://github.com/saul888/Group3-Cloud-Migration-2026/blob/feature/milestone3-monitoring-backup-verification/docs/milestone3/final-recorded-results.md).

## Completion checklist

- [x] Application image security and live image identity evidence
- [x] Secure Metrics Server and HPA configuration
- [x] Preliminary HTTPS test, automatic scaling and recovery
- [x] Preliminary logs and screenshots committed
- [x] Prometheus/Grafana application CPU, memory and pod-count panels verified during coordinated testing
- [x] Coordinated HTTPS retest with timestamped HPA log, live CPU spike/replica screenshot and matching Grafana evidence
- [x] Final recovery and original evidence uploaded (commit `4f2eef3`)
- [x] Pod self-healing evidence and 120-request log uploaded
- [ ] Finalize shared report/runbook and obtain genuine teammate approval of PR #21 before merge

The initial Grafana data-source blocker was resolved before the final test. No additional load testing is required to demonstrate this recorded autoscaling cycle. Coordinate infrastructure uptime with the team, particularly during SLA monitoring.

## Reproduction checklist (for future authorized tests)

Run only after team coordination and confirmation that monitoring works. Use the team's own HTTPS application; do not write orders or modify the database. Check capacity, errors and workload health before and during testing. Commands below are a proposed repeat procedure, not newly executed results.

1. On John, confirm health and baseline:
   ```sh
   date -u
   kubectl get nodes
   kubectl top nodes
   kubectl -n flashtans get hpa flashtans-app
   kubectl -n flashtans get pods -o wide
   kubectl -n flashtans-db get pods
   curl --max-time 10 -fsS -o /dev/null -w 'HTTP %{http_code}\n' https://app.team3.group9.xyz/
   ```
2. Create a unique timestamped evidence directory on John. Keep the monitor running in terminal A throughout the load and recovery; use a new file for every watch (never overlap writers). In terminal B use the same directory path shown in A.
   ```sh
   E="$HOME/milestone3-final-$(date -u +%Y%m%dT%H%M%SZ)"
   mkdir -p "$E"
   printf '%s\n' "$E"
   kubectl -n flashtans get hpa flashtans-app -w | while IFS= read -r line; do
     printf '%s %s\n' "$(date -u +%FT%TZ)" "$line"
   done | tee "$E/hpa-watch.txt"
   ```
3. In terminal B, set E to the exact directory printed in A. Record UTC times and run a bounded, read-only load after confirming the team is ready. The previous successful test used the following upper bounds; begin with the smaller smoke test and proceed only if healthy.
   ```sh
   date -u | tee "$E/smoke-start.txt"
   ab -n 100 -c 5 -s 10 https://app.team3.group9.xyz/ 2>&1 | tee "$E/smoke.txt"
   ```
   If healthy:
   ```sh
   date -u | tee "$E/load-start.txt"
   ab -t 90 -n 20000 -c 10 -s 10 https://app.team3.group9.xyz/ 2>&1 | tee "$E/load.txt"
   date -u | tee "$E/load-end.txt"
   ```
   Stop with Ctrl+C if service health degrades, errors rise or team requests a stop. No escalation without capacity and health review.
4. During the same UTC time window, capture the HPA watch showing CPU spike and replica changes; capture Grafana application CPU, memory and live pod counts with time axis and namespace/workload selection visible. Save actual timestamps and screenshots, not reconstructed charts.
5. Stop load and leave HPA watch running through automatic scale-down. Save recovery evidence:
   ```sh
   kubectl -n flashtans describe hpa flashtans-app | tee "$E/hpa-final.txt"
   kubectl -n flashtans get events --sort-by=.lastTimestamp | tee "$E/events.txt"
   kubectl -n flashtans get pods -o wide | tee "$E/pods-final.txt"
   kubectl -n flashtans-db get pods | tee "$E/db-pods-final.txt"
   curl --max-time 10 -fsS -o /dev/null -w 'HTTP %{http_code}\nResponse time %{time_total}s\n' https://app.team3.group9.xyz/ | tee "$E/recovery.txt"
   date -u | tee "$E/recovery-time.txt"
   ```
6. Preserve logs and screenshots on the feature branch. Reconcile the final report with observed results and obtain teammate review. Do not manually scale to simulate HPA behavior.

This evidence index is not a substitute for the shared final report, runbook or genuine teammate review. Do not merge before review.
