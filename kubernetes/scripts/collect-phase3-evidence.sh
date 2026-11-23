#!/usr/bin/env bash
# Group 3 - Milestone 2 - save Phase 3 Kubernetes/MongoDB evidence (read-only, no secrets).
# Run on john:   bash kubernetes/scripts/collect-phase3-evidence.sh [output_dir]
set -euo pipefail
if [[ "$(hostname -s)" != john ]]; then
  echo "Run on john as the user with the working kubectl configuration." >&2
  exit 1
fi
out="${1:-$HOME/milestone2-evidence}"
mkdir -p "$out"
date -Iseconds > "$out/captured-at.txt"
kubectl get nodes -o wide                                   | tee "$out/01-nodes.txt"
kubectl get storageclass                                    | tee "$out/02-storageclass.txt"
kubectl get pv                                              | tee "$out/03-pv.txt"
kubectl -n flashtans-db get statefulset,pods,svc,pvc,pdb -o wide | tee "$out/04-mongodb-resources.txt"
kubectl -n flashtans-db exec mongodb-0 -c mongosh -- \
  mongosh --quiet --norc /scripts/verify-replicaset.js      | tee "$out/05-replicaset-health.txt"
kubectl -n flashtans get deploy,rs,pods,svc,pdb -o wide     | tee "$out/06-app-resources.txt"
kubectl -n flashtans get deploy flashtans-app \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}' | tee "$out/07-app-image.txt"
kubectl -n flashtans logs deploy/flashtans-app --tail=20    | tee "$out/08-app-logs.txt"
kubectl -n flashtans run http-check --rm -i --restart=Never --image=busybox:1.37.0 -- \
  sh -c 'wget -qO- http://flashtans-app/ready; echo; wget -qO- http://flashtans-app/api/products | head -c 600; echo' \
                                                            | tee "$out/09-app-api-from-cluster.txt"
# Make sure no secret material slipped into the files.
if grep -rEi 'mongodb://[^ ]*:[^ ]*@|password' "$out"; then
  echo "WARNING: possible secret found above - fix before committing" >&2
fi
printf '\nSaved Phase 3 evidence in %s\n' "$out"
