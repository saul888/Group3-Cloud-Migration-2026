# Monitoring and backup — Milestone 3 deployment supplement

These files reproduce the observed monitoring and backup configuration, with generated Kubernetes metadata removed. This is a supplement to the existing repository deployment instructions, not a replacement or a tested fresh-cluster installation. Use only on an authorized cluster. Do not apply this directory recursively: Helm values are not Kubernetes manifests and the restore Job must be run intentionally.

Prerequisites: existing `monitoring` and `flashtans-db` namespaces; working Kubernetes and MongoDB rs0; `local-path-retain` storage class; the existing Grafana Service, PVC and ingress from Milestone 2; John's NetworkPolicy allowing the backup and exporter pod labels to reach TCP 27017; Helm and access to the Prometheus community chart repository. Provision these Secret references securely before starting workloads (never put values in Git): `monitoring/grafana-admin` keys `GF_SECURITY_ADMIN_USER`, `GF_SECURITY_ADMIN_PASSWORD`; `flashtans-db/mongodb-backup-uri` key `MONGO_BACKUP_URI`; `flashtans-db/mongodb-exporter-uri` key `mongodb-uri`. The latter two must reference actual authenticated MongoDB users authorized for backup/restore and monitoring respectively. Exact user creation and grants were not exported; confirm them with Keza or an authorized DBA before reproducing from scratch. Do not use the application admin account as a shortcut.

From this directory on a new authorized cluster, after prerequisites:

```sh
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install kps prometheus-community/kube-prometheus-stack --namespace monitoring --version 94.2.0 -f prometheus-values.yaml --wait
helm upgrade --install blackbox prometheus-community/prometheus-blackbox-exporter --namespace monitoring --version 12.0.0 -f blackbox-values.yaml --wait
kubectl apply -f grafana-config.yaml -f grafana-deployment.yaml
kubectl apply -f alert-rules.yaml -f mongodb-exporter.yaml
kubectl apply -f backup-pvc.yaml -f backup-cronjob.yaml
```

The Blackbox ServiceMonitor is created by the chart. Do not create a duplicate. Existing Grafana provisioned JSON is preserved; the dashboard's availability, response time, certificate expiry, CPU, memory, pod and MongoDB panels use the Prometheus data source. The exported Helm values are as deployed, including chart retention and storage configuration; no independent clean installation has been executed. These commands are for reproduction, not a request to upgrade the currently working deployment. Use `kubectl rollout status` and Prometheus target checks before relying on monitoring. Backup PVC is local, not cross-node durable storage.

## Restore drill (only on authorization)

First ensure the scheduled backup has succeeded and its archive/checksum are on the mounted PVC. Verify `restore_drill` is a reserved, disposable scratch database, no other job uses it, and production data is not being modified by the drill. Apply `restore-drill.yaml` only if no Job of that name already exists; for a repeat, coordinate a unique Job name or remove the old completed Job after saving its logs. Do not apply this automatically. Check `kubectl -n flashtans-db logs job/mongodb-restore-drill` for `RESULT: RESTORE VERIFIED`, matched counts and three Team 3 products. The observed script does not exit nonzero on count mismatch. This is an application-collection recovery drill, not a full production restore or oplog-replay validation. Preserve backup archives privately. See the evidence folder for actual timed results.
