#!/usr/bin/env bash
# Run as ubuntu on john, where kubectl is configured. Read-only cluster queries.
set -euo pipefail
if [[ "$(hostname -s)" != john ]]; then
  echo "Run on john as the user with the working kubectl configuration." >&2
  exit 1
fi
output_dir="${1:-$HOME/milestone1-evidence}"
mkdir -p "$output_dir"
date -Iseconds > "$output_dir/captured-at.txt"
kubectl get nodes -o wide | tee "$output_dir/nodes.txt"
kubectl get pods -A | tee "$output_dir/pods.txt"
kubectl get tigerastatus | tee "$output_dir/calico-status.txt"
kubectl get installation default -o jsonpath='{.spec.calicoNetwork}' > "$output_dir/calico-network.json"
printf '\nSaved read-only cluster outputs in %s\n' "$output_dir"
