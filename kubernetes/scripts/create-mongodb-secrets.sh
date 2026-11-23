#!/usr/bin/env bash
# Group 3 - Phase 3 - create the MongoDB / app Kubernetes Secrets.
# Run on john (where kubectl works) from the repository root:
#     bash kubernetes/scripts/create-mongodb-secrets.sh
#
# - Generates random credentials ONCE and stores them in ~/group3-secrets (mode 600),
#   OUTSIDE the Git repository. Re-running re-uses them (safe / idempotent).
# - Creates/updates three Secrets:
#     flashtans-db/mongodb-keyfile      shared replica-set member key
#     flashtans-db/mongodb-users        admin, app, migration, backup users
#     flashtans/flashtans-mongodb       MONGO_URI for the application
# - Never prints a password. Never passes a password on a command line.
set -euo pipefail

SECRETS_DIR="${SECRETS_DIR:-$HOME/group3-secrets}"
NS_DB=flashtans-db
NS_APP=flashtans
RS=rs0
APP_DB=flash_tans_db

umask 077
mkdir -p "$SECRETS_DIR"
chmod 700 "$SECRETS_DIR"

gen() { openssl rand -hex 24; }   # hex => no characters that need URL-encoding

if [[ ! -s "$SECRETS_DIR/mongodb-keyfile" ]]; then
  openssl rand -base64 756 > "$SECRETS_DIR/mongodb-keyfile"
  echo "Generated new replica-set keyfile"
fi

if [[ ! -s "$SECRETS_DIR/mongodb-users.env" ]]; then
  cat > "$SECRETS_DIR/mongodb-users.env" <<EOF
MONGO_ADMIN_USERNAME=group3_admin
MONGO_ADMIN_PASSWORD=$(gen)
MONGO_APP_USERNAME=flashtans_app
MONGO_APP_PASSWORD=$(gen)
MONGO_MIGRATION_USERNAME=flashtans_migration
MONGO_MIGRATION_PASSWORD=$(gen)
MONGO_BACKUP_USERNAME=flashtans_backup
MONGO_BACKUP_PASSWORD=$(gen)
EOF
  echo "Generated new database user credentials"
fi

# shellcheck disable=SC1091
source "$SECRETS_DIR/mongodb-users.env"

HOSTS="mongodb-0.mongodb.${NS_DB}.svc.cluster.local:27017,mongodb-1.mongodb.${NS_DB}.svc.cluster.local:27017,mongodb-2.mongodb.${NS_DB}.svc.cluster.local:27017"

# In-cluster connection string used by the app pods.
printf 'MONGO_URI=mongodb://%s:%s@%s/%s?replicaSet=%s&authSource=admin\n' \
  "$MONGO_APP_USERNAME" "$MONGO_APP_PASSWORD" "$HOSTS" "$APP_DB" "$RS" \
  > "$SECRETS_DIR/flashtans-app.env"

# Connection settings for Renzel's migration through an SSH tunnel + port-forward
# (directConnection=true: talk only to the one forwarded member, which must be PRIMARY).
cat > "$SECRETS_DIR/renzel-migration.env" <<EOF
MONGO_URI=mongodb://${MONGO_MIGRATION_USERNAME}:${MONGO_MIGRATION_PASSWORD}@127.0.0.1:27018/${APP_DB}?authSource=admin&directConnection=true
MONGO_DB_NAME=${APP_DB}
EOF

kubectl apply -f kubernetes/mongodb/00-namespace.yaml -f kubernetes/app/00-namespace.yaml

kubectl -n "$NS_DB" create secret generic mongodb-keyfile \
  --from-file=keyfile="$SECRETS_DIR/mongodb-keyfile" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl -n "$NS_DB" create secret generic mongodb-users \
  --from-env-file="$SECRETS_DIR/mongodb-users.env" \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl -n "$NS_APP" create secret generic flashtans-mongodb \
  --from-env-file="$SECRETS_DIR/flashtans-app.env" \
  --dry-run=client -o yaml | kubectl apply -f -

echo
echo "Secrets ready (values not shown):"
kubectl -n "$NS_DB" get secret mongodb-keyfile mongodb-users
kubectl -n "$NS_APP" get secret flashtans-mongodb
echo
echo "Local copies (never commit these): $SECRETS_DIR"
ls -l "$SECRETS_DIR"
