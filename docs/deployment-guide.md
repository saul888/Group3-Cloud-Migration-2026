# Ordered deployment guide — Group 3

This is an integration guide for an authorized clean lab, assembled from the tested component procedures. The complete sequence has not been run from scratch. Commands are for Linux shells unless stated. Stop at any failed gate; do not apply changes to the live project just to reproduce evidence. Protect credentials, backups, existing state and production data. Use actual assigned IPs/hostnames and authorized credentials, not a copy of another team's values.

## 1. Azure and OpenStack prerequisites (outer host)

Start with the course Azure Ubuntu 24.04 host, working nested virtualization/KVM and DevStack stable/2026.2. The original host was D16s_v5 and later resized to D8s_v5 (8 vCPU, 32 GiB). The Terraform README distinguishes the original and current host sizing and security rules. The TA-provided environment, DevStack installation and Azure account/DNS are prerequisites outside the Terraform scope; this repo does not contain a complete DevStack bootstrap/local.conf or Azure provisioning automation.

Verify the course host prerequisites with the authorized administrator: `hostname`, `lscpu`, `test -c /dev/kvm`, `free -h`, `df -h /`, `ip -br addr`, and the installed DevStack revision (`git -C /opt/stack/devstack rev-parse HEAD`). Confirm the TA-provided public DNS and Azure inbound policy. The December 6 read-only inspection identified DevStack commit `e66e72e0cdb4e652df430e6afb8cfa24fb8e178e` on `stable/2026.2` and three non-secret local.conf settings: HOST_IP=172.16.0.4, FLOATING_RANGE=172.24.4.0/24, IPV4_ADDRS_SAFE_TO_USE=10.20.0.0/24. These are observed host-specific settings, not a complete reusable local.conf or bootstrap procedure; adapt to a new authorized environment. Do not run stack.sh on the existing host. [Recorded verification](../evidence/final-verification/2026-12-06/terraform-source-identity.txt). See [Terraform instructions](../infrastructure/terraform/README.md) and [security.tf](../infrastructure/terraform/security.tf).

From an authorized private repository checkout on the DevStack host, as stack, use an isolated fresh workspace for a new authorized OpenStack project. Do not use these steps in the existing project or overwrite its local state.

```bash
source /opt/stack/devstack/openrc admin admin
openstack network list --external
openstack image show ubuntu-24.04
openstack flavor show m1.medium
openstack quota show
terraform version
cd infrastructure/terraform
umask 077
# Only in this authorized fresh checkout: use your own key, never commit it.
mkdir -p "$HOME/.ssh"
ssh-keygen -t ed25519 -f "$HOME/.ssh/group3-rebuild" -C group3-rebuild
cp "$HOME/.ssh/group3-rebuild.pub" group3-k8s.pub
terraform init -lockfile=readonly
terraform validate
terraform plan -out=group3.tfplan
# Review the planned resources and confirm the target project is empty/authorized.
# Only then apply the saved plan once.
terraform apply group3.tfplan
terraform state list
openstack server list
openstack floating ip list
openstack security group rule list group3-k8s-security
terraform plan -detailed-exitcode -no-color
```

Do not commit the local replacement public key, private key, plan or state. If the external network, bridge source IP, image or flavor differs, first adapt and review the Terraform configuration with the infrastructure owner. The original template assumes an already functioning DevStack installation and pre-existing public network/image/flavor, as documented. For the existing deployment use the original state workspace `/opt/stack/group3-terraform` only after the owner confirms it; see the read-only audit procedure in the Terraform README.

Use the corresponding private key outside Git. Do not create duplicate resources using a fresh Terraform state against the running project. Verify three instances ACTIVE, cloud-init complete, private connectivity and SSH via the host. Original node addresses: john 10.30.0.137, denzel 10.30.0.45, keza 10.30.0.238; FIP 172.24.4.107. They are observed, not fixed by Terraform. Update IP-dependent configs on a rebuild. Current NodePort 30080/30443 and external SSH rules restrict the DevStack source 172.24.4.1/32.

## 2. Kubernetes and networking

Follow [Kubernetes cluster instructions](../kubernetes/README.md): on each guest run prepare-node.sh; initialize john with kubeadm v1.36.6 using its actual private IP, pod CIDR 10.244.0.0/16 and service CIDR 10.96.0.0/12; install pinned Calico v3.33.0 and apply the Installation; generate a fresh join command on john and join both workers. Do not reuse expired tokens. Verify three Ready nodes, Calico available and nonoverlapping CIDRs. Use the repository's current Calico Installation (resource configuration included). Keep the control plane and worker credentials private.

## 3. Storage, database, legacy baseline and ETL

Run on john from repository root with kubectl configured. Follow [MongoDB stages 0–4](../kubernetes/mongodb/README.md). The actual guests lack AVX, so mongod is pinned to 4.4.30 (EOL, documented risk); helper mongosh image is 8.0.38. Verify capability and images, storage and PVCs before continuing. On a new environment:

```bash
kubectl apply -f kubernetes/storage/00-local-path-storage.yaml
kubectl -n local-path-storage rollout status deploy/local-path-provisioner
bash kubernetes/scripts/create-mongodb-secrets.sh
kubectl apply -f kubernetes/mongodb/
bash kubernetes/scripts/init-mongodb-replicaset.sh
bash kubernetes/scripts/verify-mongodb.sh
```

Confirm one primary, two secondaries, three bound PVCs and separate nodes. Do not reset credentials or initialize over existing data.

Legacy workstation (Linux/WSL example for an isolated new lab, not a rerun of the original Windows Docker Compose deployment): use the [MySQL source and Dockerfile](../application/flashtans-mysql/). The following example uses MySQL 8.0; the original exact MySQL image digest is not established. Run from repository root with Docker and OpenSSL installed, choose unused names and ports, and stop if any names already exist. Keep env files outside Git and do not print them.

```bash
umask 077
mkdir -p "$HOME/group3-legacy-secrets"
# Generate once for this new lab; do not overwrite existing credentials.
test ! -e "$HOME/group3-legacy-secrets/mysql.env" || exit 1
PW=$(openssl rand -hex 24)
printf 'MYSQL_ROOT_PASSWORD=%s\nMYSQL_DATABASE=flash_tans_db\nMYSQL_USER=flashtans\nMYSQL_PASSWORD=%s\n' "$(openssl rand -hex 24)" "$PW" > "$HOME/group3-legacy-secrets/mysql.env"
printf 'DB_HOST=group3-legacy-db\nDB_PORT=3306\nDB_NAME=flash_tans_db\nDB_USER=flashtans\nDB_PASSWORD=%s\n' "$PW" > "$HOME/group3-legacy-secrets/app.env"
printf 'MYSQL_HOST=127.0.0.1\nMYSQL_PORT=3307\nMYSQL_DATABASE=flash_tans_db\nMYSQL_USER=flashtans\nMYSQL_PASSWORD=%s\n' "$PW" > "$HOME/group3-legacy-secrets/migration-mysql.env"
unset PW
docker network create group3-legacy-net
docker volume create group3-legacy-data
docker run -d --name group3-legacy-db --network group3-legacy-net \
  --env-file "$HOME/group3-legacy-secrets/mysql.env" \
  -v group3-legacy-data:/var/lib/mysql -p 127.0.0.1:3307:3306 mysql:8.0
# Repeat until the database accepts the application user's authenticated query.
docker exec group3-legacy-db sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysql -u "$MYSQL_USER" "$MYSQL_DATABASE" -e "SELECT 1"'
docker build -t group3-legacy:local application/flashtans-mysql
docker run -d --name group3-legacy-app --network group3-legacy-net \
  --env-file "$HOME/group3-legacy-secrets/app.env" \
  -p 127.0.0.1:3000:3000 group3-legacy:local
curl -fsS http://127.0.0.1:3000/health
```

Open http://127.0.0.1:3000/admin, add the three Team 3 products through the UI, record the UI and SQL counts (products, customers, orders, order_items), and take a private backup before migrating. Use the three names, prices and stock from the historical reconciliation evidence. The application seeds three products on an empty database; a new lab need not start with the original historical count of five. Confirm counts and backup contents, not just the application health response.

```bash
docker exec group3-legacy-db sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysql -u "$MYSQL_USER" "$MYSQL_DATABASE" -e "SELECT name,price,stock FROM products; SELECT COUNT(*) FROM products; SELECT COUNT(*) FROM customers; SELECT COUNT(*) FROM orders; SELECT COUNT(*) FROM order_items;"'
docker exec group3-legacy-db sh -c 'MYSQL_PWD="$MYSQL_PASSWORD" mysqldump --single-transaction --no-tablespaces -u "$MYSQL_USER" "$MYSQL_DATABASE"' > "$HOME/group3-legacy-secrets/baseline.sql"
test -s "$HOME/group3-legacy-secrets/baseline.sql"
```

Historical baseline evidence is [here](../docs/milestone2_submission_index.md). This clean-lab example has not been executed end to end; it is not new evidence.

From john, run the [private primary port-forward script](../kubernetes/scripts/mongodb-port-forward.sh). In a separate workstation terminal open the authenticated loopback tunnel (substitute the assigned jump and Floating IP):

```bash
From `john`, start `bash kubernetes/scripts/mongodb-port-forward.sh` and leave it running.

The workstation must have authorized SSH access to `john` before using ProxyJump. In our deployment, the OpenStack private key is held by the `stack` account on the DevStack host, so we use two SSH tunnels instead:

**On Azure, as `stack` (in a separate terminal):**

```bash
ssh -i ~/.ssh/group3-k8s -N -L 127.0.0.1:27018:127.0.0.1:27018 ubuntu@172.24.4.107
```

**On the workstation (in another terminal):**

```bash
ssh -N -L 127.0.0.1:27018:127.0.0.1:27018 group3-azure
```

The `group3-azure` alias requires the workstation's existing SSH configuration. For a new lab, replace the alias, IP addresses, and OpenStack key path with the appropriate authorized values. Run the workstation tunnel in the same environment as the migration client, or verify that the client can reach the forwarded localhost port.

Keep both SSH tunnels and the Kubernetes port-forward running while performing the migration. This makes MongoDB accessible to the migration client through `127.0.0.1:27018` without copying the OpenStack private key to the workstation. Run the migration dry run before any approved write.7
```

Securely obtain the generated migration-only env file `~/group3-secrets/renzel-migration.env` from the authorized database operator, keep it outside Git, and export the variables from it and the workstation MySQL env file before running the migration. Example on the workstation with both protected files available:

```bash
set -a
source "$HOME/group3-legacy-secrets/migration-mysql.env"
source "$HOME/group3-legacy-secrets/renzel-migration.env"
set +a
cd application/flashtans-mongo
```

The generated URI uses `directConnection=true` for the single-primary tunnel. See the [migration README](../application/flashtans-mongo/README.md). Stop and reopen the port-forward if primary changes. Do not share credentials or run shell tracing. In application/flashtans-mongo run npm ci, npm run check, npm test, npm run migrate:dry. Only after reviewing destination and backup, run npm run migrate:write on the approved clean destination. Inspect reconciliation and three item values. Production originally had 3 preexisting products, 8 imported, 11 total; do not assume those counts for a fresh empty database. Do not rerun the write on production. Remove temporary migration access after validation per the MongoDB README, using the current PRIMARY.

## 4. Application and Grafana base

```bash
kubectl apply -f kubernetes/app/00-namespace.yaml -f kubernetes/app/10-configmap.yaml -f kubernetes/app/20-deployment.yaml -f kubernetes/app/30-service.yaml -f kubernetes/app/40-pdb.yaml
kubectl -n flashtans rollout status deploy/flashtans-app
bash kubernetes/scripts/create-grafana-secret.sh
kubectl apply -f kubernetes/monitoring/10-grafana-pvc.yaml -f kubernetes/monitoring/30-grafana-service.yaml -f kubernetes/monitoring/40-grafana-provisioning.yaml -f kubernetes/monitoring/41-grafana-dashboard-flashtans.yaml -f kubernetes/monitoring/20-grafana-deployment.yaml
kubectl -n monitoring rollout status deploy/grafana
```

App uses versioned v2.0.3 image, 2 replicas and Secret-based database connection. Confirm database-backed readiness and products. Grafana provisioning ConfigMaps must exist before its Deployment. Prometheus datasource becomes functional in step 7.

## 5. Public access, TLS and security

Follow [public-access instructions](../infrastructure/public-access/README.md), including host-side Apache and HAProxy snippets. Install Traefik and cert-manager on john using pinned charts:

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update
helm upgrade --install group3-traefik traefik/traefik --version 42.4.1 -n traefik --create-namespace -f infrastructure/kubernetes/traefik/traefik-values.yaml --wait
helm upgrade --install cert-manager oci://quay.io/jetstack/charts/cert-manager --version v1.21.3 -n cert-manager --create-namespace --set crds.enabled=true --wait
```

On the DevStack host use the [Apache configs](../infrastructure/reverse-proxy/apache/) and [HAProxy snippet](../infrastructure/reverse-proxy/haproxy/). Back up existing configurations, integrate Horizon restriction in its existing vhost (not standalone), validate apache2ctl configtest and HAProxy configuration before reload; preserve internal Keystone access. Permit Azure inbound 80/443, restrict SSH to approved source addresses; no direct public database or NodePort exposure. Verify DNS points to actual Azure static IP and 80/443 forwarding reaches ingress. On john, after external DNS and forwarding are working, apply staging first:

```bash
kubectl apply -f infrastructure/kubernetes/cert-manager/letsencrypt-staging.yaml
kubectl wait --for=condition=Ready clusterissuer/letsencrypt-staging --timeout=180s
kubectl apply -f infrastructure/kubernetes/cert-manager/group3-staging-certificate.yaml
kubectl -n traefik wait --for=condition=Ready certificate/group3-staging-cert --timeout=300s
kubectl get orders,challenges -A
# Only after staging succeeds:
kubectl apply -f infrastructure/kubernetes/cert-manager/letsencrypt-prod.yaml
kubectl wait --for=condition=Ready clusterissuer/letsencrypt-prod --timeout=180s
kubectl apply -f infrastructure/kubernetes/ingress/flashtans-https-redirect.yaml -f infrastructure/kubernetes/ingress/grafana-https-redirect.yaml
kubectl apply -f infrastructure/kubernetes/ingress/flashtans-app.yaml -f infrastructure/kubernetes/ingress/grafana.yaml
kubectl -n flashtans wait --for=condition=Ready certificate/flashtans-app-prod-tls --timeout=300s
kubectl -n monitoring wait --for=condition=Ready certificate/grafana-prod-tls --timeout=300s
```

If certificate creation has not yet occurred, inspect ingress-shim events and retry the wait once the Certificate exists. Do not repeatedly request production certificates on failure. Check both production certificates Ready, both redirects 301, HTTPS app 200 and Grafana 302 without disabling TLS verification. Apply [database NetworkPolicy](../infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml); verify unauthorized access blocked, authorized app/backup/exporter access and replica health. Test Horizon external 403 and authorized SSH-tunnel access.

## 6. Secure Metrics Server and HPA

Follow the [recorded secure Metrics Server setup](../evidence/milestone3/autoscaling/preliminary-autoscaling/README.md). For a clean cluster only, on john back up the kubelet-config ConfigMap securely, then edit its embedded KubeletConfiguration to include `serverTLSBootstrap: true`:

```bash
umask 077
kubectl -n kube-system get cm kubelet-config -o yaml > "$HOME/kubelet-config-before.yaml"
kubectl -n kube-system edit cm kubelet-config
```

On **each node**, one at a time, back up `/var/lib/kubelet/config.yaml`, add or update the same top-level setting without duplicate YAML keys, restart kubelet, and check its status. This is the documented method from the earlier successful setup, not a new tested rebuild procedure. Confirm node readiness before moving to the next node.

```bash
sudo cp -a /var/lib/kubelet/config.yaml "/var/lib/kubelet/config.yaml.before-serving-$(date +%s)"
sudoedit /var/lib/kubelet/config.yaml
sudo systemctl restart kubelet
sudo systemctl is-active kubelet
```

On john inspect pending requests individually. The requester must match a known node (`system:node:<node-name>`), signer must be `kubernetes.io/kubelet-serving`, usages must be appropriate for server authentication and the signed request's DNS/IP SANs must match that node. Substitute the exact reviewed CSR name in each command; never approve every pending CSR blindly.

```bash
kubectl get nodes -o wide
kubectl get csr
kubectl get csr <reviewed-csr-name> -o yaml
kubectl get csr <reviewed-csr-name> -o jsonpath='{.spec.request}' | base64 -d | openssl req -noout -text
kubectl certificate approve <reviewed-csr-name>
# Repeat review for each known node; check certificate issuance.
kubectl get csr
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.8.1/components.yaml
kubectl -n kube-system rollout status deployment/metrics-server --timeout=300s
kubectl wait --for=condition=Available apiservice/v1beta1.metrics.k8s.io --timeout=180s
kubectl top nodes
kubectl top pods -n flashtans
```

Do not disable kubelet TLS verification. Future serving-certificate renewals may need the same individual review. Only after working metrics, apply:

```bash
kubectl apply -f kubernetes/app/50-hpa.yaml
kubectl -n flashtans get hpa
```

Expected CPU target 60%, min 2/max 4. This section records the configuration and gate; the exact node-by-node certificate bootstrap on fresh VMs remains untested.

## 7. Monitoring, alerts and backups

Follow [monitoring instructions](../kubernetes/monitoring/README.md) with the existing Grafana Secret, namespaces, local-path-retain and authenticated MongoDB. Run create-monitoring-secrets.sh only with authorized credential files present; verify the monitoring user and Secret key references and successful exporter scrapes before proceeding. Install kube-prometheus-stack 94.2.0 and Blackbox chart 12.0.0 using canonical values. Apply the single exporter, alerts and Grafana ConfigMaps/Deployment. Verify dashboard, mongodb_up=1, operation/connection metrics, 30-second HTTPS probes, uptime, certificate expiry and alert history. Do not induce an outage without authorization.

Follow [backup/restore instructions](../kubernetes/backup/README.md): apply the PVC and CronJob, confirm scheduled backups and manual test, then run the scratch-only restore drill sequentially; do not use production data as the restore target. Manifest is not atomic with the dump under concurrent writes. Verify normal Complete and optional controlled mismatch Failed. Never upload archive contents.

## 8. Hardening and final gates

Apply [hardening overlays](../kubernetes/hardening/README.md) after baseline releases; do not overwrite them with unmodified baseline Helm values. Stage rollouts, retain existing values, and verify after each. The December 6 follow-up patches and CSI admission policy in that README achieved 28/28 effective regular workload container types and 47/47 active instances with both probes and resources. Apply the CSI policy only to the verified versions; validate injection with a server-side dry run and, when authorized, replace CSI pods sequentially as documented. Operator templates alone do not reflect injected fields. Static pods, init containers and Jobs are outside the recorded audit scope. Validate each follow-up patch against the pinned version and verify rollout, sustained stability and application health.

```bash
kubectl get nodes -o wide
kubectl get pods,pvc -A
kubectl get all -n flashtans
kubectl get hpa -n flashtans
kubectl get certificate -A
kubectl get tigerastatus
curl -fsS https://app.team3.group9.xyz/ready
curl -fsS https://app.team3.group9.xyz/api/products
curl -sS -o /dev/null -w 'HTTP %{http_code} TLS %{ssl_verify_result}\n' https://monitor.team3.group9.xyz/
```

Check the three Team 3 products in the external browser and database. Review [final recorded results](milestone3/final-recorded-results.md), [Scout and autoscaling](../evidence/milestone3/autoscaling/) and [hardening evidence](../evidence/milestone3/cluster-hardening/). Do not rerun disruptive tests on production without coordinating the team. Rehearse live demo separately. A GitHub commit or merged PR is not a submission receipt.
