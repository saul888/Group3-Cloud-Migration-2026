#!/usr/bin/env bash
# Group 3 - Phase 3 - temporary private access to the MongoDB PRIMARY for the
# MySQL -> MongoDB migration. Run on john; leave it running while Renzel migrates.
#     bash kubernetes/scripts/mongodb-port-forward.sh
# Listens on john's 127.0.0.1:27018 only (not exposed to any network).
# Renzel reaches it through an SSH tunnel:  laptop:27018 -> john:127.0.0.1:27018 -> PRIMARY:27017
#
# Why the PRIMARY pod and not the Service? Only the primary accepts writes, and
# a port-forward is a single pipe to ONE pod, so the client must use
# directConnection=true and that pod must be the primary.
set -euo pipefail
NS=flashtans-db
LOCAL_PORT="${LOCAL_PORT:-27018}"
primary=$(kubectl -n "$NS" exec mongodb-0 -c mongosh -- \
  mongosh --quiet --norc --eval 'db.hello().primary || ""' | tr -d '\r')
if [[ "$primary" != mongodb-* ]]; then
  echo "No PRIMARY found - run verify-mongodb.sh first" >&2
  exit 1
fi
pod="${primary%%.*}"
echo "Forwarding 127.0.0.1:${LOCAL_PORT} -> ${pod}:27017 (PRIMARY). Ctrl+C to stop."
echo "If the primary changes (failover), stop and re-run this script."
exec kubectl -n "$NS" port-forward --address 127.0.0.1 "pod/${pod}" "${LOCAL_PORT}:27017"
