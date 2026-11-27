# Milestone 3 — application image and autoscaling validation

Owner: Denzel Ogero Mboya (dmboya). Status: planned; no new runtime results claimed.

## Existing evidence

Phase 3 Docker Scout baseline and remediation outputs are in [application-migration](../../milestone2/application-migration/). The final local test image reported zero detected vulnerabilities; its policy status was 5/7, with license and attestation findings. The Phase 5 verification must scan the actual deployed image, currently specified as `renzel001/team3-flashtans-mongo:v2.0.3`, and identify the running image digest. Do not claim the test image and live image match without verification.

## Deployment and validation sequence

1. Confirm the three Kubernetes nodes are Ready, the existing application is healthy, and the team agrees the Azure host should remain running. Do not redeploy MongoDB or rerun the migration.
2. Record Kubernetes version, check whether the Metrics API already exists, and verify `kubectl top nodes` and `kubectl top pods -n flashtans`. If unavailable, choose a compatible Metrics Server release and investigate certificate/network prerequisites before installing. Do not weaken kubelet TLS verification without explicit justification and team agreement.
3. Review [50-hpa.yaml](../../../kubernetes/app/50-hpa.yaml). Proposed limits: 2–4 replicas, 60% CPU utilization relative to CPU requests. Each current app pod requests 100m CPU, so the target is 60m average CPU per pod. Confirm cluster capacity with the team before applying.
4. Validate with `kubectl apply --dry-run=server -f kubernetes/app/50-hpa.yaml`, then apply after coordination. Run `kubectl -n flashtans get hpa flashtans-app -w` and check HPA conditions.
5. Coordinate with Keza for simultaneous Grafana CPU and pod-count evidence. Generate a bounded, gradually increased read-only load against the team's own HTTPS storefront or product-list API only, monitoring error rate, latency, and cluster pressure; stop if services become unhealthy. Record actual load, timestamps, HPA metric changes and replica increases. Capture recovery and scale-down after stopping load.
6. Commit original sanitized Scout output, deployment image/digest evidence, HPA screenshots, load-test output, and time-aligned Grafana evidence. Document measured results and limitations; request a teammate review before merging.

## Required evidence (pending)

- Actual deployed image Scout quickview, CVEs and comparison against the original baseline.
- Metrics API availability and resource readings.
- HPA configuration and live `kubectl get hpa -w` showing metric spike and replica increase.
- HTTPS load test configuration and observed results.
- Grafana CPU/memory and pod count during the same test window.
- Scale-down and healthy application after testing.
