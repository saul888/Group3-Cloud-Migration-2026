#!/usr/bin/env bash
# Group 3 - Phase 3 - initiate rs0 and create database users.
# Run on john after the StatefulSet pods are Running:
#     bash kubernetes/scripts/init-mongodb-replicaset.sh
# Safe to re-run: it skips what already exists and re-syncs user passwords
# from the "mongodb-users" Secret.
set -euo pipefail
NS=flashtans-db

echo "Waiting for all 3 MongoDB pods to be Ready (up to 5 min)..."
kubectl -n "$NS" rollout status statefulset/mongodb --timeout=300s
kubectl -n "$NS" get pods -l app.kubernetes.io/name=mongodb -o wide

# If the set already exists, run on the current PRIMARY; otherwise on mongodb-0.
primary=$(kubectl -n "$NS" exec mongodb-0 -c mongosh -- \
  mongosh --quiet --norc --eval 'db.hello().primary || ""' 2>/dev/null | tr -d '\r' || true)
target=mongodb-0
if [[ "$primary" == mongodb-* ]]; then
  target="${primary%%.*}"   # mongodb-N.mongodb.flashtans-db... -> mongodb-N
  echo "Replica set already has PRIMARY $primary"
fi
echo "Running /scripts/init-replicaset.js on $target ..."
kubectl -n "$NS" exec "$target" -c mongosh -- mongosh --quiet --norc /scripts/init-replicaset.js
