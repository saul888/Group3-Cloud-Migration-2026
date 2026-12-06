# Monitoring and alerting

- **Prometheus + Grafana**: Grafana at `https://monitor.team3.group9.xyz`
- **Dashboard** "Flash Tans - Cluster, Application & Availability": cluster health (nodes, pods) and app performance (response time, DB queries)
- **Blackbox Exporter**: probes `https://app.team3.group9.xyz` every 30 s; shows uptime % and days until certificate expiry
- **Alert** `FlashTansAppUnreachable`: fires when the app is unreachable for 2 minutes
- **Grafana protected**: admin password in a Secret, anonymous access and sign-up disabled

## Install

PR #22 supplies the working exporter at the existing path below; its duplicate backup and monitoring manifests were removed. PRs #22, #23 and #24 are already merged. These are Keza's canonical baseline values; preserve the subsequent resource/probe hardening overlays in kubernetes/hardening/README.md, including the December 6 follow-up patches. Start with existing namespaces, working MongoDB, local-path-retain storage, Grafana PVC/service/ingress, and securely provisioned Grafana and MongoDB Secret prerequisites. The combined fresh installation has not been independently tested. Do not apply changes to the live cluster simply to reproduce evidence.
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts && helm repo update
bash kubernetes/scripts/create-monitoring-secrets.sh
helm upgrade --install kps prometheus-community/kube-prometheus-stack --version 94.2.0 \
  -n monitoring -f kubernetes/monitoring/helm/kube-prometheus-stack-values.yaml --wait --timeout 10m
helm upgrade --install blackbox prometheus-community/prometheus-blackbox-exporter --version 12.0.0 \
  -n monitoring -f kubernetes/monitoring/helm/blackbox-exporter-values.yaml --wait
kubectl apply -f kubernetes/monitoring/milestone3/mongodb-exporter.yaml
kubectl apply -f kubernetes/monitoring/alerts/flashtans-alerts.yaml
kubectl apply -f kubernetes/monitoring/20-grafana-deployment.yaml -f kubernetes/monitoring/40-grafana-provisioning.yaml -f kubernetes/monitoring/41-grafana-dashboard-flashtans.yaml
```

## Alert test

This deliberately interrupts service; run only during authorized maintenance, coordinate HPA behavior, and verify recovery. The historical alert test is already recorded; no repeat is required for submission.
```bash
kubectl -n flashtans scale deploy/flashtans-app --replicas=0   # alert fires after 2 minutes
kubectl -n flashtans scale deploy/flashtans-app --replicas=2   # restore
```