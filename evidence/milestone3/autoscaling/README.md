# Milestone 3 — application security and autoscaling (interim)

Owner: Denzel Ogero Mboya (dmboya).
Status as of 27 November 2026: implementation and preliminary testing verified; final coordinated monitoring test and review pending. This is a working evidence index, not the final report.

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

## Hold point

- [x] Application image security and live image identity evidence
- [x] Secure Metrics Server and HPA configuration
- [x] Preliminary HTTPS test, automatic scaling and recovery
- [x] Preliminary logs and screenshots committed
- [ ] Keza confirms working Prometheus/Grafana data source and CPU, memory and live application pod-count panels
- [ ] Coordinated HTTPS retest with timestamped HPA log, live CPU spike/replica screenshot and matching Grafana evidence
- [ ] Finalize report/runbook contribution, open or update PR and obtain genuine teammate review before merge

Grafana showed no configured data sources when checked. Do not fabricate panels, install competing monitoring components, or claim the final evidence is complete. Keep the Azure host running unless the team agrees otherwise.

## Ready-to-run checklist for the coordinated test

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

No final submission or merge is authorized by this interim checklist.
