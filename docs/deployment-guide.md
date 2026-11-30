# Ordered deployment guide — Group 3

This is an integration guide for an authorized clean lab, assembled from the tested component procedures. The complete sequence has not been run from scratch. Commands are for Linux shells unless stated. Stop at any failed gate; do not apply changes to the live project just to reproduce evidence. Protect credentials, backups, existing state and production data. Use actual assigned IPs/hostnames and authorized credentials, not a copy of another team's values.

## 1. Azure and OpenStack prerequisites (outer host)

Start with the course Azure Ubuntu 24.04 host, working nested virtualization/KVM and DevStack stable/2026.2. The original host was D16s_v5 and later resized to D8s_v5 (8 vCPU, 32 GiB). The original Terraform README describes the earlier host and must not be treated as the current sizing/security rules. The TA-provided environment, DevStack installation and Azure account/DNS are prerequisites outside the Terraform scope; this repo does not contain a complete DevStack bootstrap/local.conf or Azure provisioning automation.

Verify OpenStack authentication, public network, ubuntu-24.04 image, m1.medium flavor, capacity, authorized SSH public key, and DNS. See [Terraform instructions](../infrastructure/terraform/README.md) and [current security rules](../infrastructure/terraform/security.tf). On the DevStack host as stack, clone the private repository using authorized Git credentials, then:

```bash
source /opt/stack/devstack/openrc admin admin
cd infrastructure/terraform
terraform init
terraform validate
terraform plan -out=group3.plan
# Inspect the plan; apply only to the authorized clean workspace.
terraform apply group3.plan
openstack server list
openstack floating ip list
```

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

Legacy workstation: use the [MySQL source and Dockerfile](../application/flashtans-mysql/) with an authorized MySQL database flash_tans_db, DB_HOST, DB_USER, DB_PASSWORD, DB_NAME and DB_PORT configured outside Git. Build using docker build -t group3-legacy:local application/flashtans-mysql; run with a private env-file and appropriate private network to the database, mapping local port 3000. The code creates the tables when it starts. Add the three Team 3 products through the UI, capture UI/SQL counts, and back up the source. Historical baseline evidence is [here](../docs/milestone2_submission_index.md), not newly reproduced by this guide.

From john, run the [private primary port-forward script](../kubernetes/scripts/mongodb-port-forward.sh). Use an authenticated SSH tunnel to john's loopback port 27018 from the workstation. Supply migration MYSQL_* and MONGO_URI/MONGO_DB_NAME via private environment files, as described in the [migration README](../application/flashtans-mongo/README.md); use the directConnection configuration for the single-primary tunnel. In application/flashtans-mongo run npm ci, npm run check, npm test, npm run migrate:dry. Only after reviewing destination and backup, run npm run migrate:write on the approved clean destination. Inspect reconciliation and three item values. Production originally had 3 preexisting products, 8 imported, 11 total; do not assume those counts for a fresh empty database. Do not rerun the write on production. Remove temporary migration access after validation per the MongoDB README, using the current PRIMARY.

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

On the DevStack host use the [Apache configs](../infrastructure/reverse-proxy/apache/) and [HAProxy snippet](../infrastructure/reverse-proxy/haproxy/). Back up existing configurations, integrate Horizon restriction in its existing vhost (not standalone), validate apache2ctl configtest and HAProxy configuration before reload; preserve internal Keystone access. Permit Azure inbound 80/443, restrict SSH to approved source addresses; no direct public database or NodePort exposure. Verify DNS points to actual Azure static IP and 80/443 forwarding reaches ingress. Apply staging issuer and staging certificate, wait Ready and check ACME order before applying production issuer and the four Ingress/Middleware files in [ingress directory](../infrastructure/kubernetes/ingress/). Check both production certificates Ready, both redirects 301, HTTPS app 200 and Grafana 302 without disabling TLS verification. Apply [database NetworkPolicy](../infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml); verify unauthorized access blocked, authorized app/backup/exporter access and replica health. Test Horizon external 403 and authorized SSH-tunnel access.

## 6. Secure Metrics Server and HPA

Follow [recorded secure Metrics Server setup](../evidence/milestone3/autoscaling/preliminary-autoscaling/README.md). Enable serverTLSBootstrap in kubelet configuration on all nodes and kubeadm configuration; review each kubelet-serving CSR for the expected node identity and internal IP SANs before individual approval. Install pinned Metrics Server v0.8.1 from its official release manifest. Do not disable kubelet TLS verification. Confirm Metrics API Available=True and kubectl top nodes/pods before applying:

```bash
kubectl apply -f kubernetes/app/50-hpa.yaml
kubectl -n flashtans get hpa
```

Expected CPU target 60%, min 2/max 4. This section records the configuration and gate; the exact node-by-node certificate bootstrap on fresh VMs remains untested.

## 7. Monitoring, alerts and backups

Follow [monitoring instructions](../kubernetes/monitoring/README.md) with the existing Grafana Secret, namespaces, local-path-retain and authenticated MongoDB. Run create-monitoring-secrets.sh only with authorized credential files present; verify the monitoring user and Secret key references and successful exporter scrapes before proceeding. Install kube-prometheus-stack 94.2.0 and Blackbox chart 12.0.0 using canonical values. Apply the single exporter, alerts and Grafana ConfigMaps/Deployment. Verify dashboard, mongodb_up=1, operation/connection metrics, 30-second HTTPS probes, uptime, certificate expiry and alert history. Do not induce an outage without authorization.

Follow [backup/restore instructions](../kubernetes/backup/README.md): apply the PVC and CronJob, confirm scheduled backups and manual test, then run the scratch-only restore drill sequentially; do not use production data as the restore target. Manifest is not atomic with the dump under concurrent writes. Verify normal Complete and optional controlled mismatch Failed. Never upload archive contents.

## 8. Hardening and final gates

Apply [hardening overlays](../kubernetes/hardening/README.md) after baseline releases; do not overwrite them with unmodified baseline Helm values. Stage rollouts, retain existing values, and verify after each. Five vendor/system-container probe exceptions remain. Do not invent probes or claim all containers comply.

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
