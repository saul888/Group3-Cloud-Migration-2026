#!/usr/bin/env bash
# Group 3 - Milestone 3 - secrets for the MongoDB exporter and the backup job.
# Run on john from the repository root:  bash kubernetes/scripts/create-monitoring-secrets.sh
# - Re-uses the existing flashtans_backup user (created in Milestone 2).
# - Creates a read-only monitoring user "flashtans_monitor" (clusterMonitor + read local).
# - Passwords stay in ~/group3-secrets (mode 600); none is printed or put on a command line.
set -euo pipefail
SECRETS_DIR="${SECRETS_DIR:-$HOME/group3-secrets}"
NS=flashtans-db
umask 077
# shellcheck disable=SC1091
source "$SECRETS_DIR/mongodb-users.env"
HOSTS="mongodb-0.mongodb.${NS}.svc.cluster.local:27017,mongodb-1.mongodb.${NS}.svc.cluster.local:27017,mongodb-2.mongodb.${NS}.svc.cluster.local:27017"

if [[ ! -s "$SECRETS_DIR/mongodb-monitor.env" ]]; then
  printf 'MONGO_MONITOR_USERNAME=flashtans_monitor\nMONGO_MONITOR_PASSWORD=%s\n' "$(openssl rand -hex 24)" \
    > "$SECRETS_DIR/mongodb-monitor.env"
  echo "Generated monitoring user password"
fi
# shellcheck disable=SC1091
source "$SECRETS_DIR/mongodb-monitor.env"

# 1. Create/update the monitoring user on the PRIMARY. The script (with the
#    password) is sent through stdin, so it never appears in a process list.
primary=$(kubectl -n "$NS" exec mongodb-0 -c mongosh -- mongosh --quiet --norc --eval 'db.hello().primary || ""' | tr -d '\r')
pod="${primary%%.*}"
[[ "$pod" == mongodb-* ]] || { echo "No PRIMARY found" >&2; exit 1; }
echo "Creating/updating ${MONGO_MONITOR_USERNAME} on PRIMARY ${pod} ..."
kubectl -n "$NS" exec -i "$pod" -c mongosh -- mongosh --quiet --norc <<JS
const admin = db.getSiblingDB('admin');
admin.auth(process.env.MONGO_ADMIN_USERNAME, process.env.MONGO_ADMIN_PASSWORD);
const roles = [{ role: 'clusterMonitor', db: 'admin' }, { role: 'read', db: 'local' }];
if (admin.getUser('${MONGO_MONITOR_USERNAME}')) {
  admin.updateUser('${MONGO_MONITOR_USERNAME}', { pwd: '${MONGO_MONITOR_PASSWORD}', roles }, { w: 'majority' });
  print('updated ${MONGO_MONITOR_USERNAME}');
} else {
  admin.createUser({ user: '${MONGO_MONITOR_USERNAME}', pwd: '${MONGO_MONITOR_PASSWORD}', roles }, { w: 'majority' });
  print('created ${MONGO_MONITOR_USERNAME}');
}
JS

# 2. Connection strings as Kubernetes Secrets (from files, not command-line literals).
printf 'mongodb-uri=mongodb://%s:%s@%s/admin?replicaSet=rs0&authSource=admin\n' \
  "$MONGO_MONITOR_USERNAME" "$MONGO_MONITOR_PASSWORD" "$HOSTS" > "$SECRETS_DIR/exporter-uri.env"
printf 'MONGO_BACKUP_URI=mongodb://%s:%s@%s/?replicaSet=rs0&authSource=admin\n' \
  "$MONGO_BACKUP_USERNAME" "$MONGO_BACKUP_PASSWORD" "$HOSTS" > "$SECRETS_DIR/backup-uri.env"

kubectl -n "$NS" create secret generic mongodb-exporter-uri \
  --from-env-file="$SECRETS_DIR/exporter-uri.env" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" create secret generic mongodb-backup-uri \
  --from-env-file="$SECRETS_DIR/backup-uri.env" --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" get secret mongodb-exporter-uri mongodb-backup-uri
