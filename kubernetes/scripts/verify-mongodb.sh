#!/usr/bin/env bash
# Group 3 - Phase 3 - replica-set health report and replicated write/read test.
#     bash kubernetes/scripts/verify-mongodb.sh
set -euo pipefail
NS=flashtans-db
pod="${1:-mongodb-0}"
kubectl -n "$NS" get statefulset,pods,pvc -o wide
echo
kubectl -n "$NS" exec "$pod" -c mongosh -- mongosh --quiet --norc /scripts/verify-replicaset.js
