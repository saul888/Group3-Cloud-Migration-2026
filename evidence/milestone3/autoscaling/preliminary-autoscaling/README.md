# Milestone 3 — secure Metrics Server and preliminary autoscaling test

Owner: Denzel Ogero Mboya (dmboya). Test date: 27 November 2026 (UTC on cluster). Application: `flashtans-app` in namespace `flashtans`.

## Secure Metrics Server

Metrics Server v0.8.1 was installed. The initial kubelet serving certificates lacked IP SANs. The kubeadm kubelet configuration and each node's local configuration were updated to enable `serverTLSBootstrap: true`. Node-specific kubelet-serving CSRs were inspected and individually approved; certificates were issued by the Kubernetes CA with the node DNS and internal IP SANs. No insecure kubelet TLS option was used. All three nodes were Ready and `kubectl top nodes` and `kubectl top pods -n flashtans` reported readings. `v1beta1.metrics.k8s.io` was Available=True, and the last 30 seconds of Metrics Server logs had no reported errors at the time of verification. Future serving-certificate renewal may require review and approval of new CSRs. John's original local backup was accidentally overwritten during an unsuccessful worker SSH attempt; the earlier cluster ConfigMap backup was retained. Worker backups were created before modification.

## HPA configuration and test results

The HPA was deployed using `autoscaling/v2`, min=2, max=4, CPU target=60% of a 100m CPU request per pod. Each application container has a CPU limit of 500m, memory request of 128Mi, and memory limit of 256Mi. The server-side dry run succeeded; HPA reported AbleToScale=True and ScalingActive=True.

| Metric | Initial HTTPS test | Sustained HTTPS test |
|---|---:|---:|
| Concurrency | 5 | 10 |
| Completed requests | 100 | 14,640 |
| Reported failed requests | 0 | 0 |
| Duration (s) | 1.256 | 90.007 |
| Throughput (requests/s) | 79.62 | 162.65 |
| Mean time per request (ms, ab) | 62.794 | 61.480 |
| p95 latency (ms) | 75 | 74 |

Commands: `ab -n 100 -c 5 -s 10 https://app.team3.group9.xyz/` and `ab -t 90 -n 20000 -c 10 -s 10 https://app.team3.group9.xyz/`. TLS 1.3 negotiated. The archived HPA watch contains observed CPU readings of 156%, 225%, 169%, 130%, 122%, then declining to baseline; utilization is relative to requested CPU, not total node CPU. The peak 225% corresponds to roughly 225m average CPU per pod. The HPA changed from two to four replicas, and Kubernetes recorded `SuccessfulRescale` due to above-target CPU and a ReplicaSet scale-up from 2 to 4. Both extra pods started, and later `SuccessfulRescale` events recorded 4 to 3 to 2 replicas below target. Recovery: two Ready application pods, CPU 4% in the recovery snapshot, HTTPS HTTP 200 and 0.245033 seconds response time.

## Evidence provenance and limitations

- Nine original server logs are included; `original-autoscaling-evidence.tar.gz` retains their exact bytes. `hpa-preliminary-watch.txt` is a readable derivative with 1,204 null bytes removed; existing line breaks preserved. The file had been written by overlapping watch sessions, so the log is not a clean timestamped continuous trace; recorded sample values are retained, and event logs independently confirm scale transitions. No invented timestamps or samples.
- Four screenshots are unmodified user captures: Metrics API, baseline HPA, automatic scale-up, and recovery. The actual CPU spike is in the watch text, not in a screenshot of the live spike.
- This is preliminary testing. Grafana had no configured data source when checked; time-aligned Grafana CPU, memory and live pod counts remain pending. Repeat a coordinated HTTPS test when monitoring is ready and capture the live watch screenshot and Grafana charts from the same window. The benchmark does not establish a long-term SLA or prove every business transaction succeeded. Teammate review and final integration remain pending.
- Docker Scout evidence is in the sibling `docker-scout` directory.
