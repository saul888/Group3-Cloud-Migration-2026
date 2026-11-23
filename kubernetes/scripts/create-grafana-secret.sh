#!/usr/bin/env bash
# Group 3 - Phase 4 - create the Grafana admin Secret (password generated once,
# stored in ~/group3-secrets/grafana.env, never committed, never printed).
#     bash kubernetes/scripts/create-grafana-secret.sh
set -euo pipefail
SECRETS_DIR="${SECRETS_DIR:-$HOME/group3-secrets}"
umask 077
mkdir -p "$SECRETS_DIR"
if [[ ! -s "$SECRETS_DIR/grafana.env" ]]; then
  printf 'GF_SECURITY_ADMIN_USER=group3admin\nGF_SECURITY_ADMIN_PASSWORD=%s\n' "$(openssl rand -hex 16)" \
    > "$SECRETS_DIR/grafana.env"
  echo "Generated new Grafana admin password"
fi
kubectl apply -f kubernetes/monitoring/00-namespace.yaml
kubectl -n monitoring create secret generic grafana-admin \
  --from-env-file="$SECRETS_DIR/grafana.env" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring get secret grafana-admin
