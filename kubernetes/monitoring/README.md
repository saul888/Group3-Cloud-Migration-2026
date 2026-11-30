# Monitoring and alerting

- **Prometheus + Grafana**: Grafana at `https://monitor.team3.group9.xyz`
- **Dashboard** "Flash Tans - Cluster, Application & Availability": cluster health (nodes, pods) and app performance (response time, DB queries)
- **Blackbox Exporter**: probes `https://app.team3.group9.xyz` every 30 s; shows uptime % and days until certificate expiry
- **Alert** `FlashTansAppUnreachable`: fires when the app is unreachable for 2 minutes
- **Grafana protected**: admin password in a Secret, anonymous access and sign-up disabled

## Install
```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts && helm repo update
bash kubernetes/scripts/create-monitoring-secrets.sh
helm upgrade --install kps prometheus-community/kube-prometheus-stack --version 94.2.0 \
  -n monitoring -f kubernetes/monitoring/helm/kube-prometheus-stack-values.yaml --wait --timeout 10m
helm upgrade --install blackbox prometheus-community/prometheus-blackbox-exporter --version 12.0.0 \
  -n monitoring -f kubernetes/monitoring/helm/blackbox-exporter-values.yaml --wait
helm upgrade --install mongodb-exporter prometheus-community/prometheus-mongodb-exporter --version 4.1.0 \
  -n flashtans-db -f kubernetes/monitoring/helm/mongodb-exporter-values.yaml --wait
kubectl apply -f kubernetes/monitoring/alerts/flashtans-alerts.yaml
kubectl apply -f kubernetes/monitoring/
```

## Alert test
```bash
kubectl -n flashtans scale deploy/flashtans-app --replicas=0   # alert fires after 2 minutes
kubectl -n flashtans scale deploy/flashtans-app --replicas=2   # restore
```