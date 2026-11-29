#!/bin/bash
set -Eeuo pipefail

DIR="$HOME/self-healing-evidence"
mkdir -p "$DIR"

exec > >(tee "$DIR/self-healing-report.txt") 2>&1

echo "===== SELF-HEALING TEST ====="
date -u

NS=flashtans
APP=flashtans-app
URL=https://app.team3.group9.xyz/api/products

kubectl -n "$NS" rollout status deployment/"$APP" --timeout=120s

READY=$(kubectl -n "$NS" get deployment "$APP" \
  -o jsonpath='{.status.readyReplicas}')

if [ "${READY:-0}" -lt 2 ]; then
    echo "STOP: At least two ready replicas required."
    exit 1
fi

echo "===== BEFORE FAILURE ====="

kubectl -n "$NS" get pods -l "app.kubernetes.io/name=flashtans-app" -o wide

POD=$(kubectl -n "$NS" get pods -l "app.kubernetes.io/name=flashtans-app" \
  --field-selector=status.phase=Running \
  -o jsonpath='{.items[0].metadata.name}')

if [ -z "$POD" ]; then
    echo "STOP: No matching application pod."
    exit 1
fi

echo "Selected pod: $POD"

(
    for i in $(seq 1 120)
    do
        CODE=$(curl --max-time 5 -s -o /dev/null \
          -w '%{http_code}' "$URL" || true)
        printf '%s %s\n' "$(date -u +%FT%TZ)" "$CODE"
        sleep 1
    done
) > "$DIR/http-availability.txt" &

MONITOR=$!

sleep 10

echo "===== SIMULATING POD FAILURE ====="
date -u

kubectl -n "$NS" delete pod "$POD" --wait=false

echo "===== AUTOMATIC RECOVERY ====="

kubectl -n "$NS" get pods -l "app.kubernetes.io/name=flashtans-app" -o wide

kubectl -n "$NS" rollout status deployment/"$APP" --timeout=180s


wait "$MONITOR"
kubectl -n "$NS" rollout status deployment/"$APP" --timeout=180s
if [ -n "$(kubectl -n "$NS" get pod "$POD" --ignore-not-found -o name)" ]; then
    echo "STOP: Original pod still exists."
    exit 1
fi
echo "Original pod successfully removed."


echo "===== AFTER RECOVERY ====="

kubectl -n "$NS" get pods -l "app.kubernetes.io/name=flashtans-app" -o wide

kubectl -n "$NS" get deployment "$APP"

echo "===== HTTP AVAILABILITY RESULTS ====="

awk '
{
    total++
    if ($2 == 200) success++
    else failed++
}
END {
    print "Total requests:", total
    print "Successful requests:", success+0
    print "Failed requests:", failed+0
    if(total>0)
        printf "Observed availability: %.2f%%\n",100*success/total
}' "$DIR/http-availability.txt"

echo "===== DATA VALIDATION ====="

curl -fsS --max-time 10 "$URL" |
python3 -c 'import json,sys; p=json.load(sys.stdin); print("Products:",len(p)); print("Team 3 products:",sum("Team 3" in x["name"] for x in p))'

echo "===== FINAL CLUSTER HEALTH ====="

kubectl get nodes
kubectl get tigerastatus

date -u

echo "Evidence saved in $DIR"
echo "===== TEST COMPLETED ====="
