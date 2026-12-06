# Phase 3 — MongoDB replica set, storage and application deployment

**Owner:** Uwimbabazi Keza · **Branch:** `feature/keza-mongodb-k8s` · **Milestone 2 (23 Nov 2026)**

This folder and its siblings deploy the NoSQL half of the migration:

| Path | What it creates |
|---|---|
| `kubernetes/storage/00-local-path-storage.yaml` | Dynamic volume provisioner + StorageClass `local-path-retain` |
| `kubernetes/storage/pvc-smoke-test.yaml` | Throwaway test that a volume can be created on `john` |
| `kubernetes/mongodb/00..40-*.yaml` | Namespace `flashtans-db`, admin scripts, headless Service, 3-member StatefulSet, PodDisruptionBudget |
| `kubernetes/app/00..40-*.yaml` | Namespace `flashtans`, config, Deployment (Renzel's image), NodePort Service, PodDisruptionBudget |
| `kubernetes/scripts/create-mongodb-secrets.sh` | Generates credentials outside Git, creates the 3 Secrets |
| `kubernetes/scripts/init-mongodb-replicaset.sh` | `rs.initiate()` + users (idempotent) |
| `kubernetes/scripts/verify-mongodb.sh` | Health report + replicated write/read test |
| `kubernetes/scripts/mongodb-port-forward.sh` | Temporary private path for the migration |
| `kubernetes/scripts/collect-phase3-evidence.sh` | Saves sanitized evidence to `~/milestone2-evidence` |

## Architecture

```text
Browser ─HTTPS─> Azure 102.133.163.20 ─HAProxy 443 passthrough─> 172.24.4.107:30443 (Traefik, John)
                                                                      │ Ingress app.team3.group9.xyz
                                                                      ▼
                                namespace flashtans: Service flashtans-app :80  (NodePort 30300)
                                                     └─ Deployment flashtans-app ×2  (container :3000)
                                                                      │ MONGO_URI (Secret), replicaSet=rs0
                                                                      ▼
                       namespace flashtans-db: headless Service mongodb :27017
                         mongodb-0 (john, priority 2)   mongodb-1 (denzel)   mongodb-2 (keza)
                         PVC data-mongodb-0             PVC data-mongodb-1   PVC data-mongodb-2
                         └──────────── StorageClass local-path-retain (node disk, Retain) ───────────┘
```

| Item | Value |
|---|---|
| MongoDB | `mongo:4.4.30` (mongod) + `mongo:8.0.38` sidecar for the `mongosh` admin shell; replica set `rs0`, keyfile + SCRAM auth |
| Member DNS | `mongodb-{0,1,2}.mongodb.flashtans-db.svc.cluster.local:27017` |
| App database | `flash_tans_db` |
| Users (all in `admin`) | `group3_admin` (root) · `flashtans_app` (readWrite flash_tans_db) · `flashtans_migration` (readWrite, temporary) · `flashtans_backup` (backup+restore, Phase 5) |
| App image | `renzel001/team3-flashtans-mongo:v2.0.3`, port 3000, `/health` and `/ready` |
| App Service | `flashtans-app.flashtans.svc.cluster.local:80`, NodePort `30300` |
| Credentials | `~/group3-secrets/` on `john` only (mode 600). **Never in Git.** |

## Deployment, in order (run on `john` from the repository root)

### Stage 0 — preflight (read-only)
```bash
kubectl get nodes -o wide
kubectl describe nodes | grep -E '^Name:|^Taints:'
kubectl get storageclass
kubectl top nodes 2>/dev/null || echo "metrics-server not installed (fine for now)"
# on EACH VM (john, denzel, keza):
grep -c -w avx /proc/cpuinfo        # 0 on our VMs (Nehalem CPU model) -> MongoDB 4.4.30, see below
free -m; df -h /
sudo ctr -n k8s.io images pull docker.io/library/mongo:4.4.30   # all 3 nodes (mongod)
sudo ctr -n k8s.io images pull docker.io/library/mongo:8.0.38   # all 3 nodes (mongosh sidecar)
sudo ctr -n k8s.io images pull docker.io/renzel001/team3-flashtans-mongo:v2.0.3   # denzel + keza
```
Expected: 3 nodes `Ready`; `john` tainted `node-role.kubernetes.io/control-plane:NoSchedule`; workers `<none>`; no StorageClass yet; ≥ 1.5 GiB available RAM; image pulls succeed.

**Finding (22 Nov 2026):** `lscpu` on all three VMs reports `Intel Core i7 9xx (Nehalem Class)` and `grep -c -w avx /proc/cpuinfo` returns `0`. MongoDB 5.0+ is compiled for AVX and fails with *Illegal instruction* without it. We therefore run `mongod` from `mongo:4.4.30` (end-of-life since Feb 2024; accepted risk, documented). The permanent fix is Nova `cpu_mode = host-passthrough` on the DevStack host plus hard-rebooting the VMs; moving to 8.0 afterwards needs the 4.4→5.0→6.0→7.0→8.0 upgrade path or a fresh deployment and re-migration.

### Stage 1 — storage
```bash
kubectl apply -f kubernetes/storage/00-local-path-storage.yaml
kubectl -n local-path-storage rollout status deploy/local-path-provisioner
kubectl get storageclass
kubectl apply -f kubernetes/storage/pvc-smoke-test.yaml
kubectl -n group3-storage-test get pvc,pod -o wide       # repeat until Bound / Running
kubectl -n group3-storage-test logs smoke-writer         # GROUP3_PVC_OK
kubectl delete -f kubernetes/storage/pvc-smoke-test.yaml
kubectl get pv     # smoke PV is "Released" (Retain policy) -> delete it:
kubectl delete pv $(kubectl get pv -o jsonpath='{.items[?(@.spec.claimRef.name=="smoke-pvc")].metadata.name}')
```

### Stage 2 — secrets
```bash
bash kubernetes/scripts/create-mongodb-secrets.sh
```
Expected: three Secrets listed (`mongodb-keyfile`, `mongodb-users`, `flashtans-mongodb`), no values printed, files in `~/group3-secrets`.

### Stage 3 — MongoDB StatefulSet
```bash
kubectl apply -f kubernetes/mongodb/
kubectl -n flashtans-db get pods,pvc -o wide        # repeat until 3 pods Running 2/2 and 3 PVCs Bound
```
Expected: `mongodb-0/1/2` each on a **different** node, `READY 2/2` (mongod + mongosh sidecar); PVCs `data-mongodb-N` `Bound` to `local-path-retain`.

### Stage 4 — initiate the replica set and verify
```bash
bash kubernetes/scripts/init-mongodb-replicaset.sh   # ends with INIT COMPLETE
bash kubernetes/scripts/verify-mongodb.sh            # 1 PRIMARY + 2 SECONDARY => HEALTHY, probe FOUND on secondary
```

### Stage 5 — high availability and persistence test (authorized clean lab only)

The historical test used mongodb-0 as primary. Before any new test, identify the current primary with `kubectl -n flashtans-db exec mongodb-0 -c mongosh -- mongosh --quiet --norc --eval 'db.hello().primary'`, confirm three healthy members and a verified backup. Do not rerun a database failure test on the live submission cluster merely to reproduce evidence. The following historical example assumes mongodb-0 is primary; election timing and the returning primary are not guaranteed.
```bash
kubectl -n flashtans-db delete pod mongodb-0          # the current primary
kubectl -n flashtans-db get pods -w                   # mongodb-0 recreated with the SAME name
bash kubernetes/scripts/verify-mongodb.sh mongodb-1   # a new PRIMARY was elected; data still there
kubectl -n flashtans-db get pvc                       # same PVCs, same AGE - storage followed the pod
```
mongodb-0 has priority 2; it may regain PRIMARY after rejoining, but verify actual role and health before continuing.

### Stage 6 — migration (Renzel runs it; Keza opens the path)
1. Keza on `john`: `bash kubernetes/scripts/mongodb-port-forward.sh` (leave running).
2. Send Renzel `~/group3-secrets/renzel-migration.env` **privately** (not the group chat, not GitHub).
3. Renzel tunnels `localhost:27018 → john:127.0.0.1:27018`, runs `npm run migrate:dry`, then `npm run migrate:write`.
4. Keza: `bash kubernetes/scripts/verify-mongodb.sh` — counts must equal the actual reconciliation summary. Historical production: 8 legacy products imported into a destination with 3 preexisting products, yielding 11 total, including the three Team 3 items; a fresh lab may have different counts.
5. After successful reconciliation, remove the temporary migration user on the current PRIMARY (first verify the discovered hostname):
   ```bash
   PRIMARY=$(kubectl -n flashtans-db exec mongodb-0 -c mongosh -- mongosh --quiet --norc --eval 'db.hello().primary || ""')
   case "$PRIMARY" in mongodb-[012].*) ;; *) echo 'No known primary'; exit 1;; esac
   kubectl -n flashtans-db exec "${PRIMARY%%.*}" -c mongosh -- mongosh --quiet --norc /scripts/drop-migration-user.js
   ```

### Stage 7 — application
```bash
kubectl apply -f kubernetes/app/00-namespace.yaml -f kubernetes/app/10-configmap.yaml -f kubernetes/app/20-deployment.yaml -f kubernetes/app/30-service.yaml -f kubernetes/app/40-pdb.yaml
# Apply 50-hpa.yaml only after Metrics Server is functioning (see docs/deployment-guide.md).
kubectl -n flashtans rollout status deploy/flashtans-app
kubectl -n flashtans get deploy,pods,svc -o wide
kubectl -n flashtans logs deploy/flashtans-app            # "MongoDB connected successfully"
 # For a local pre-ingress check, run `kubectl -n flashtans port-forward --address 127.0.0.1 svc/flashtans-app 13000:80` in a separate terminal.
curl -fsS http://127.0.0.1:13000/ready; echo
curl -fsS http://127.0.0.1:13000/api/products | head -c 400; echo
# DevStack-to-Floating-IP HTTPS through existing Traefik NodePort 30443 (observed 200):
curl -sS --max-time 15 --connect-to app.team3.group9.xyz:443:172.24.4.107:30443 -o /dev/null -w 'Floating IP HTTPS status: %{http_code}\n' https://app.team3.group9.xyz/
# Direct raw application NodePort 30300 was not opened or tested.
# Optional authorized lab self-healing test: first confirm at least two Ready app replicas; delete ONE app pod and watch replacement. Do not repeat unnecessarily.
POD=$(kubectl -n flashtans get pods -l app.kubernetes.io/name=flashtans-app -o jsonpath='{.items[0].metadata.name}')
kubectl -n flashtans delete pod "$POD"
kubectl -n flashtans get pods -w      # a pod with a NEW name appears and becomes 1/1 Ready
```

### Stage 8 — evidence
```bash
bash kubernetes/scripts/collect-phase3-evidence.sh
```
Copy `~/milestone2-evidence/*.txt` into `evidence/milestone2/kubernetes-mongodb/` after checking there is no secret.

## Troubleshooting

| Symptom | Likely cause | Check / fix |
|---|---|---|
| PVC `Pending`, event "waiting for first consumer" | Normal until a pod uses it | Wait for the pod to schedule |
| PVC `Pending`, helper pod `Pending` on john | Helper lacks control-plane toleration | Confirm you applied **our** storage file, not upstream |
| mongod pod `Pending`, "didn't match pod anti-affinity" | Fewer than 3 schedulable nodes | `kubectl get nodes`; a node is NotReady or still tainted |
| mongod `CrashLoopBackOff`, exit 132 / "Illegal instruction" | A MongoDB ≥5.0 image on a VM without AVX | Keep `mongod` on `mongo:4.4.30`, or fix Nova `cpu_mode` first |
| `kubectl exec ... -c mongosh` fails | Wrong container name | MongoDB pods have two containers: `mongod` (database) and `mongosh` (admin shell) |
| Log: "permissions on /keyfile/keyfile are too open" | Keyfile mode | Init container must run; `kubectl -n flashtans-db logs mongodb-0 -c prepare-keyfile` |
| `rs.initiate` "quorum check failed" | Another member not reachable yet | Wait for 3/3 Ready, re-run init script |
| App `CrashLoopBackOff`, "Unable to start Flash Tans" | Wrong URI/password or RS not initiated | `kubectl -n flashtans logs <pod> --previous`; re-run Stage 2 + 4 |
| App `ImagePullBackOff` | Image private or tag typo | `sudo crictl pull docker.io/renzel001/team3-flashtans-mongo:v2.0.3` |
| Migration: "NotWritablePrimary" | Port-forward points at a secondary | Restart `mongodb-port-forward.sh` (it finds the primary) |
| Migration: "Destination collections are not empty" | App or test wrote first | Inspect before using `--allow-existing`; do migration before Stage 7 |

## Security notes
- Secrets are created from files in `~/group3-secrets` with `--from-env-file`, so no password appears in Git, in shell history or in `ps`.
- The repo `.gitignore` already excludes `**/*secret*.yaml`; still run `git diff --cached` before every commit.
- MongoDB is never exposed outside the cluster (headless ClusterIP only). The migration path is a temporary, loopback-only port-forward through SSH.
- Phase 5 now includes the [database NetworkPolicy](../../infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml). It permits only labeled application, backup/restore, MongoDB peer and monitoring exporter pods. Peer access is required for replication, and exporter access is needed for DB metrics; these exceptions are narrowly scoped and documented. Unauthorized access was blocked in the recorded test. See [security evidence](../../evidence/milestone3/security/) and [monitoring/backup evidence](../../evidence/milestone3/monitoring-backup/).
