# Final cluster hardening verification — 2026-11-29

Summary transcribed from Denzel's terminal output during the live group verification (not a raw machine-generated log). The automated final script completed successfully on john after CSI, Tigera and kube-proxy rollouts. Earlier individual rollouts completed for storage provisioner, Metrics Server, Traefik, MongoDB, monitoring, cert-manager, CoreDNS, Calico controllers, Typha and Calico Node.

## Final audit output (excerpt)

```text
PENDING: cert-manager cert-manager cert-manager-controller readinessProbe
PENDING: cert-manager cert-manager-cainjector cert-manager-cainjector readinessProbe, livenessProbe
PENDING: tigera-operator tigera-operator tigera-operator readinessProbe, livenessProbe
PENDING: calico-system csi-node-driver calico-csi readinessProbe, livenessProbe
PENDING: calico-system csi-node-driver csi-node-driver-registrar readinessProbe, livenessProbe
PENDING: kube-system kube-proxy kube-proxy readinessProbe, livenessProbe
Fully compliant: 21 / 27
Remaining: 6
```

All 27 regular workload container templates had CPU and memory requests and limits. This count excludes static pods, normal init containers and finite Jobs. The six exceptions above are not claimed as compliant. Kube-proxy endpoint checks timed out; only resources were applied.

## Final live results

- Kubernetes nodes denzel, john, keza: Ready, v1.36.6.
- Tigera statuses calico, ippools, tiers: Available=True, Progressing=False, Degraded=False.
- Three MongoDB members 2/2 Running with zero restarts after the staged update. A post-MongoDB-rollout read-only status check showed one PRIMARY, two SECONDARY members, all health=1 and identical optimeDate 2026-11-29T14:41:23Z.
- Earlier post-MongoDB-rollout product check: 11 total products, three Team 3 products. This check preceded the final system rollouts.
- Application two replicas 1/1 Running; HPA CPU 4%/60%, min 2 max 4, current 2.
- All six PVCs Bound: three MongoDB data 5Gi each, backup 5Gi, Grafana 1Gi, Prometheus 5Gi.
- All three certificate resources Ready.
- All running workload pods Ready at final check; finite backup/restore/startup jobs Completed. Static control-plane pods retained historical restarts.
- Public app HTTP 200, TLS verification 0; Grafana HTTP 302, TLS verification 0.
- Prometheus historical Blackbox data survived the Helm upgrade: 1,909 samples for old exporter series and seven for new series at the subsequent inspection; both instant vectors had value 1. These are per-series observations, not deduplicated availability measurements.

The final health snapshot is not proof of uninterrupted availability during maintenance or of peak-load adequacy. The original autoscaling and SLA evidence remains separate. See kubernetes/hardening/README.md for reproducible configuration and remaining limitations.
