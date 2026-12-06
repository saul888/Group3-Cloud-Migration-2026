# Milestone 3 — workload resource and probe hardening

Validated on 29 November 2026 on the existing three-node Group 3 cluster. These changes were executed by Denzel during the group-wide verification, building on Keza's database/monitoring work and John's ingress/security work. They do not replace the original contributors' work.

## Reproduction

Run on john with kubectl and Helm configured, after the corresponding components have been installed using their documented procedures. The overlays assume the original release configuration, including existing requests, memory limits, monitoring PVC, and service settings. Do not use the overlays alone for a fresh Helm installation. Inspect server-side dry runs first and coordinate changes with the team. Apply one component at a time; verify node, workload and public endpoint health after each. No automated rollback is provided.

The resource settings for local-path-provisioner, MongoDB mongosh sidecar, Traefik and Calico are incorporated into the existing source manifests in this branch. For an existing MongoDB replica set, use a partitioned rollout (2, then 1, then 0), checking healthy synchronized replica members after each update; step down the primary safely before restarting it if needed. Check persistent data and app readiness. The mongosh probes only verify that the admin shell runs; mongod retains its own database health checks. For Calico, use the Installation resource rather than patching managed pods. Allow operator reconciliation before checking rollouts.

### Additional Helm overlays

From repository root, after the baseline releases are installed:

```bash
helm upgrade blackbox prometheus-community/prometheus-blackbox-exporter -n monitoring --version 12.0.0 --reuse-values --set resources.limits.cpu=200m --wait --timeout 3m
helm upgrade kps prometheus-community/kube-prometheus-stack -n monitoring --version 94.2.0 --reuse-values -f kubernetes/hardening/kps-values.yaml --wait --timeout 5m
helm upgrade cert-manager oci://quay.io/jetstack/charts/cert-manager -n cert-manager --version v1.21.3 --reuse-values -f kubernetes/hardening/cert-manager-values.yaml --wait --timeout 5m
```

Prometheus and Alertmanager can restart. Existing historical samples were verified on the retained Prometheus PVC after the upgrade; scrape gaps and overlapping exporter series are possible. Do not conflate sample counts with unique time slots or treat missing samples as successful.

### System components

Apply only once the existing baseline components are healthy. Run each command with `--dry-run=server` first, then without it; verify rollout and health before moving on. Preserve all existing configuration. These settings were applied to the running cluster; this assembled sequence has not been tested on a clean rebuild.

```bash
kubectl -n kube-system set resources deployment/metrics-server --containers=metrics-server --limits=cpu=500m,memory=512Mi
kubectl -n kube-system rollout status deployment/metrics-server --timeout=180s
kubectl -n kube-system set resources deployment/coredns --containers=coredns --limits=cpu=500m
kubectl -n kube-system rollout status deployment/coredns --timeout=180s
kubectl -n tigera-operator set resources deployment/tigera-operator --containers=tigera-operator --requests=cpu=50m,memory=192Mi --limits=cpu=500m,memory=512Mi
kubectl -n tigera-operator rollout status deployment/tigera-operator --timeout=300s
kubectl -n kube-system set resources daemonset/kube-proxy --containers=kube-proxy --requests=cpu=50m,memory=96Mi --limits=cpu=500m,memory=256Mi
# Add only after both local health endpoints return 200 on all nodes,
# and hostNetwork=true and maxUnavailable=1 are verified.
kubectl -n kube-system patch daemonset kube-proxy --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"kube-proxy","readinessProbe":{"httpGet":{"host":"127.0.0.1","port":10256,"path":"/healthz"},"periodSeconds":10,"timeoutSeconds":5,"failureThreshold":6},"livenessProbe":{"httpGet":{"host":"127.0.0.1","port":10256,"path":"/livez"},"initialDelaySeconds":30,"periodSeconds":20,"timeoutSeconds":5,"failureThreshold":6}}]}}}}' --dry-run=server
# Repeat without --dry-run=server only after preconditions pass.
kubectl -n kube-system rollout status daemonset/kube-proxy --timeout=300s
```

### Verification and scope

```bash
kubectl get nodes
kubectl get tigerastatus
kubectl get pods -A
kubectl get pvc -A
kubectl get hpa -A
kubectl get certificates -A
curl -fsS https://app.team3.group9.xyz/ready
for HOST in app.team3.group9.xyz monitor.team3.group9.xyz; do
  curl --max-time 10 -fsS -o /dev/null -w 'HTTP %{http_code} | TLS %{ssl_verify_result}\n' "https://$HOST/"
done
```

The final audit counted regular container templates in Deployments, StatefulSets and DaemonSets, not pod instances, static control-plane pods, ordinary init containers or finite Jobs. All 27 audited templates had CPU and memory requests and limits; 22/27 had both readiness and liveness configured after the follow-up audit. Readiness 22/27, liveness 23/27. Five remaining exceptions: cert-manager-controller (readiness only), cert-manager-cainjector, tigera-operator, calico-csi and csi-node-driver-registrar (both). Initial cross-node kube-proxy endpoint requests timed out; local checks through pod port-forward subsequently returned HTTP 200 for /healthz and /livez on all three nodes. Both probes were applied, rollout succeeded, and the app remained ready at verification. Cert-manager controller /livez returned 200 but /readyz returned 404. No unsupported or misleading probes were added to the remaining five components. This is not a claim of complete literal rubric compliance. Resource limits are based on observed usage, not peak-load testing. Static pods and finite jobs were outside this audit scope. See evidence summary.

The full group should review these changes and clarify the rubric's expectations for vendor/system component probes with the course staff. Do not restart the cluster merely to reproduce evidence.

### December 6 follow-up — cert-manager controller

After the existing controller's HTTP `/livez` endpoint returned `ok`, Denzel applied the strategic merge patch below and verified successful rollout, all three certificates Ready, all three nodes Ready and application readiness. This is a basic process-health readiness gate using the existing liveness handler, not a dedicated reconciliation-readiness endpoint. The historical November 29 audit above is preserved; the follow-up reported 23/27 regular workload templates fully configured, with four exceptions remaining.

After installing or upgrading the pinned cert-manager chart, verify the controller health endpoint on the installed version before applying this patch. Helm upgrades may remove the patch; revalidate before reapplying.

```bash
kubectl -n cert-manager patch deployment cert-manager --type=strategic --patch-file kubernetes/hardening/cert-manager-controller-readiness.json --dry-run=server -o name
kubectl -n cert-manager patch deployment cert-manager --type=strategic --patch-file kubernetes/hardening/cert-manager-controller-readiness.json
kubectl -n cert-manager rollout status deployment/cert-manager --timeout=180s
kubectl get certificates -A
kubectl get nodes
curl -fsS https://app.team3.group9.xyz/ready
```

Rollback this specific change if it fails: `kubectl -n cert-manager patch deployment cert-manager --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"cert-manager-controller","readinessProbe":null}]}}}}'` (only when no other readiness probe was installed). Verify rollout after rollback. [Recorded results](../../evidence/final-verification/2026-12-06/controller-probe-followup.txt).

### December 6 follow-up — cainjector

The existing HTTP /metrics endpoint responded with Prometheus HELP lines. The [patch](cert-manager-cainjector-probes.json) installs basic HTTP response checks, not dedicated certificate injection health checks. After a successful dry run and rollout the audit reported 24/27. At capture the replacement was 22 seconds old, before the 30-second liveness initial delay; verify sustained health before calling liveness stable. After Helm changes verify the endpoint and apply the patch with `kubectl -n cert-manager patch deployment cert-manager-cainjector --type=strategic --patch-file kubernetes/hardening/cert-manager-cainjector-probes.json --dry-run=server -o name`, then repeat without dry-run and verify rollout. If this specific change fails, remove the two newly added probes (only if there were no earlier probes) and verify rollout. [Recorded output](../../evidence/final-verification/2026-12-06/cainjector-probe-followup.txt).

### December 6 follow-up — Tigera operator and remaining CSI exceptions

Pinned operator v1.44.0 exposes optional metrics via METRICS_ENABLED, METRICS_HOST, and METRICS_PORT ([upstream source](https://github.com/tigera/operator/blob/v1.44.0/cmd/metrics.go)). The prior metrics connection was refused. The tested [patch](tigera-operator-probes.json) enables a loopback-only listener in the host network and sets maxSurge=0/maxUnavailable=1 to avoid overlapping listeners. The operator's HTTP metrics readiness and TCP liveness are limited process-response checks, not full Calico health checks. The rollout passed, endpoint responded, Calico was Available/not degraded, all nodes and certificates Ready, app ready, and audit was 25/27. Pod age 47s preceded the liveness initial delay of 60s; follow-up stability still required. Both cert-manager pods were previously observed Ready with zero restarts at ages 10m and 5m34s. See [recorded output](../../evidence/final-verification/2026-12-06/tigera-probe-followup.txt).

For an authorized deployment of this same version, first record original rollout revision and strategy, check host-network and loopback port availability, dry run `kubectl -n tigera-operator patch deployment tigera-operator --type=strategic --patch-file kubernetes/hardening/tigera-operator-probes.json --dry-run=server -o name`, then apply without dry-run and verify rollout, metrics endpoint, Calico status, nodes and app. On failure revert to the recorded revision and restore the original strategy, then verify recovery. Do not apply to different versions without checking support.

The two remaining CSI containers are generated by the Tigera operator. The pinned [CSI renderer](https://github.com/tigera/operator/blob/v1.44.0/pkg/render/csi.go) provides no probe handlers; its [CSI override API](https://github.com/tigera/operator/blob/v1.44.0/api/v1/csi_node_driver.go) only allows probe timing customization, not handler replacement. The [operator reconciliation source](https://github.com/tigera/operator/blob/v1.44.0/pkg/controller/utils/component.go) describes the ignore annotation as unsupported and explicitly warns that the resource is no longer managed. Do not disable management or add a dummy probe merely for a rubric count. Until supported mechanisms are verified, disclose both exceptions and seek rubric clarification.

### CSI stability follow-up

The Tigera operator was Ready after 10 minutes with zero restarts. CSI DaemonSet 3/3 Ready and all three CSINode registrations present; registrar startup logs confirm successful gRPC replies and plugin registration. No CSI modifications were made. See [evidence](../../evidence/final-verification/2026-12-06/csi-stability-followup.txt). Registration and Ready status do not replace configured probes. The literal full-mark criterion remains at risk; last explicit audit 25/27 regular workload templates, 27/27 resources.

## Final CSI hardening using Kubernetes admission (December 6)

This supersedes the historical two CSI exceptions above. Kubernetes v1.36.6 exposes the stable admissionregistration.k8s.io/v1 MutatingAdmissionPolicy API. Rather than disabling Tigera reconciliation, the group used a narrow CREATE-only Pod policy scoped to calico-system, CSI labels, exact original two container names/order and Calico v3.33.0 image. The official sig-storage livenessprobe:v2.20.0 sidecar serves HTTP /healthz on port 9808, making a CSI gRPC Probe call through /csi/csi.sock; the registrar's built-in /healthz on 9809 checks registration RPC responsiveness. Both original containers have HTTP readiness and liveness; the additional sidecar has TCP listener probes and 50m/64Mi requests, 200m/128Mi limits. The health sidecar runs UID 0 to access the socket, with all capabilities dropped, no privilege escalation and read-only root filesystem. This is a limited health check, not proof of every CSI mount operation. Health endpoints are pod-network listeners, not public Ingress/NodePorts; cluster-internal access remains subject to networking policy.

Files: [policy](calico-csi-probe-policy.json) and [binding](calico-csi-probe-binding.json), initially reconstructed from successful terminal commands; subsequently verified against the live API and updated with exact live specs. [Kubernetes admission documentation](https://kubernetes.io/docs/reference/access-authn-authz/mutating-admission-policy/) and [upstream CSI liveness probe](https://github.com/kubernetes-csi/livenessprobe/tree/v2.20.0).

For a new authorized lab on the same versions only, verify exact CSI image/order/labels, original CSI socket volume and registrar --http-endpoint support. Save original DaemonSet and inspect existing policy/binding. Do not change the active production-like cluster just to repeat evidence. From repo root:

```bash
kubectl create --dry-run=server -f kubernetes/hardening/calico-csi-probe-policy.json
kubectl create -f kubernetes/hardening/calico-csi-probe-policy.json
kubectl create --dry-run=server -f kubernetes/hardening/calico-csi-probe-binding.json
kubectl create -f kubernetes/hardening/calico-csi-probe-binding.json
```

Wait for admission propagation; create a Pod JSON for server dry-run only from the existing DaemonSet spec.template, retaining exact namespace and labels. Verify all three resulting containers have both probes and CPU/memory requests/limits, and the registrar has --http-endpoint=:9809. Never create a second real CSI pod on the same node. If any dry-run fails, remove binding then policy and confirm the original two-container dry run returns. After successful dry run, coordinate maintenance and delete just one CSI pod on one node; wait for its DaemonSet replacement, verify 3/3 Ready, port-forward 9808 and 9809 to distinct local ports and curl /healthz on each, then observe for at least 120 seconds beyond readiness and verify zero restarts, registered driver, healthy Calico/nodes/application. Only then repeat for another node. If any test fails, remove binding then policy, verify a dry run returns two containers, recreate affected mutated pods sequentially only after checking cluster health; do not disable Tigera. Removal of policy does not alter existing Pods, so a complete rollback must consider all previously mutated Pods. Recheck connectivity and app after each node. Policy failurePolicy Ignore is fail-open; repeated dry-run/live audit is necessary after upgrades or label/image changes. Do not expose health ports externally.

```bash
python3 kubernetes/hardening/audit-live-containers.py
kubectl -n calico-system get pods -l k8s-app=csi-node-driver -o wide
kubectl get csinode -o custom-columns='NODE:.metadata.name,DRIVERS:.spec.drivers[*].name'
kubectl get tigerastatus
kubectl get nodes
curl -fsS https://app.team3.group9.xyz/ready
```

Final observed audit: 28/28 types, 47/47 active regular container instances (Deployment/StatefulSet/DaemonSet-owned), all nine CSI containers Ready with zero restarts, both endpoints ok on each node, three node registrations. The template-only audit still omits injection. The live audit excludes init containers, static control-plane pods, Jobs and terminal/deleting pods; it checks field presence, not performance or full system behavior. [Canary](../../evidence/final-verification/2026-12-06/csi-canary-verification.txt) and [final rollout](../../evidence/final-verification/2026-12-06/csi-final-rollout.txt).

### Final live verification at 14:41:47 UTC, December 6

The submitted live API policy and binding specs were compared against the reconstructed committed files. The binding matched exactly; the policy matched after normalizing CEL formatting whitespace and removing the API defaults matchPolicy=Equivalent and scope=*. The checked-in JSON now contains the exact exported live specs, without server metadata. All 47 regular workload instances still meet the audit (19 ReplicaSet/Deployment, 18 DaemonSet, 10 StatefulSet); all nine CSI containers Ready with zero restarts at ages 15–34 minutes. All nodes/certificates Ready, six PVCs Bound, HPA 2 replicas at 4%/60%, MongoDB 3/3 Ready, primary mongodb-0, backup completed in 49s, monitoring workloads Ready, both HTTPS hosts verified (301 redirects, app 200, Grafana 302, TLS verification 0), 11 products including all three team items. The HTTP checks ran from john, not a separate external client; prior Windows transcript covers external client access.

Expanded scope audit: 17 ordinary init-container instances lack probes (12 Calico init instances also lack all four resource fields); four kubeadm static control-plane containers have missing resource fields, and controller-manager also lacks readinessProbe. Regular init containers cannot support readiness/liveness probes; see [Kubernetes init containers](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/). Static pods are kubelet-managed, and editing their manifests restarts critical components; see [kubeadm reconfiguration](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-reconfigure/). No changes made to these components before the demo. Completed Jobs excluded. Do not present the 47/47 result as all cluster containers or guaranteed rubric points. [Actual verification output](../../evidence/final-verification/2026-12-06/final-live-health-and-policy.txt).
