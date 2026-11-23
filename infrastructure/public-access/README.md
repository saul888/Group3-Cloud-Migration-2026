# Phase 4: Public Access, Ingress, and HTTPS

## Overview

Group 3 exposes its Kubernetes workloads through an Azure-hosted
DevStack/OpenStack environment using Traefik, Apache, and HAProxy.

Public hostnames:
- app.team3.group9.xyz
- monitor.team3.group9.xyz

Azure public IP: 102.133.163.20
OpenStack floating IP: 172.24.4.107

## Traffic Architecture

HTTP:
Internet -> Azure NSG TCP 80 -> Apache
-> 172.24.4.107:30080 -> Traefik -> Kubernetes Service

HTTPS:
Internet -> Azure NSG TCP 443 -> HAProxy (TCP passthrough)
-> 172.24.4.107:30443 -> Traefik -> Kubernetes Service

TLS terminates inside Kubernetes, not on the Azure host.

## Implemented Components

### OpenStack Security

Terraform manages the Kubernetes security group.

Traefik NodePorts:
- TCP 30080: allowed from 172.24.4.1/32
- TCP 30443: allowed from 172.24.4.1/32

The NodePorts are not exposed directly to the public internet.

Configuration:
infrastructure/terraform/security.tf

### Traefik

Installed with Helm:
- Chart: traefik/traefik
- Chart version: 42.4.1
- Application version: v3.7.19
- Namespace: traefik
- Release: group3-traefik

Configuration:
infrastructure/kubernetes/traefik/traefik-values.yaml

### Apache HTTP Forwarding

Apache uses hostname-based virtual hosts to forward requests for
both public domains to Traefik's HTTP NodePort.

Unknown hostnames are denied.

Horizon remains accessible locally, while remote dashboard
requests are denied.

Configuration:
infrastructure/reverse-proxy/apache/

#### Apache Access Control and Recovery

The catch-all Apache virtual host uses `Require local`, not
`Require all denied`. This blocks unmatched public requests while
permitting locally originated DevStack API traffic.

The `group3-horizon-private.conf` snippet must be inserted inside
the existing `<VirtualHost>` in
`/etc/apache2/sites-available/horizon.conf`. It is not a standalone
virtual host. The rules restrict internal OpenStack endpoints to
local requests and the `172.24.4.0/24` network. The `/dashboard`
endpoint remains localhost-only.

On November 22, 2026, a previous Apache access rule caused
Keystone discovery requests to return HTTP 403. As a result,
`nova-compute` failed to start and could not process instance
recovery operations.

Recovery checklist:

1. Verify internal Keystone connectivity and confirm that public
   requests to administrative endpoints are denied.
2. Run `sudo apache2ctl configtest` before reloading Apache.
3. Check Nova with
   `openstack compute service list --service nova-compute`.
4. If Nova compute is failed after correcting access rules,
   restart only `devstack@n-cpu.service`.
5. Compare Nova states with `sudo virsh list --all`.
   Investigate powered-off VMs before using Nova-managed recovery.
6. Verify Kubernetes nodes, Traefik NodePorts, public endpoints,
   and cert-manager after recovery.

All three VMs and Kubernetes nodes were recovered on November 22.
At that point both domains returned HTTP 404 before the application/Grafana
Ingress routes were installed. This is historical troubleshooting context.

On November 23, both Ingress routes and their production TLS certificates
were confirmed in Kubernetes, and both endpoints passed trusted HTTPS
checks without `curl -k` (see **Verified Results** below).

### HAProxy HTTPS Forwarding

HAProxy listens on TCP 443 and forwards encrypted connections
to Traefik's HTTPS NodePort without TLS termination.

The repository contains the Group 3 configuration snippet,
not the complete system haproxy.cfg.

Configuration:
infrastructure/reverse-proxy/haproxy/

### Azure Network Security Group

Inbound public access:
- TCP 80: Allow
- TCP 443: Allow

Kubernetes NodePorts remain restricted by OpenStack security rules.

### cert-manager

Installed using Helm:
- Version: v1.21.3
- Namespace: cert-manager
- Release: cert-manager

ClusterIssuers:
- letsencrypt-staging: Ready
- letsencrypt-prod: Ready

The staging Certificate includes:
- app.team3.group9.xyz
- monitor.team3.group9.xyz

Staging issuance was verified:
- Certificate READY=True
- ACME Order valid
- HTTP-01 validation successful

Configuration:
infrastructure/kubernetes/cert-manager/

## Verified Results

- Both DNS names resolve to 102.133.163.20.
- Traefik HTTP NodePort responds.
- Traefik HTTPS NodePort completes a TLS handshake.
- Apache forwards both hostnames correctly.
- HAProxy passes TLS traffic through to Traefik.
- Unknown HTTP hostnames return 403.
- Remote Horizon access returns 403.
- Local Horizon responds with a login redirect.
- Both DNS hostnames were reachable in the November 23 validation from the
  Kubernetes control-plane VM, with trusted HTTPS and HTTP-to-HTTPS redirects.
- Let's Encrypt staging certificate issuance succeeded.
- Flash Tans Ingress: `flashtans/flashtans-app`, host `app.team3.group9.xyz`;
  Service `flashtans-app:80`; production certificate `flashtans-app-prod-tls`
  reported `READY=True`.
- Grafana Deployment and Service: `monitoring/grafana`, Service port 80;
  Grafana Ingress: `monitoring/grafana`, host `monitor.team3.group9.xyz`;
  production certificate `grafana-prod-tls` reported `READY=True`.
- App HTTPS `200`, TLS verification `0`; app HTTP `301` redirected to
  `https://app.team3.group9.xyz/`.
- Monitoring HTTPS `302` (Grafana sign-in redirect), TLS verification `0`;
  monitoring HTTP `301` redirected to `https://monitor.team3.group9.xyz/`.
- Let's Encrypt staging certificate `group3-staging-cert` also reported
  `READY=True`.
- Azure/DevStack `apache2ctl configtest` returned `Syntax OK` (non-fatal proxy-sharing and FQDN warnings were shown).
- Local Keystone discovery `http://127.0.0.1/identity/v3/` returned HTTP `200`.
- Horizon `http://102.133.163.20/dashboard` returned HTTP `403` when checked both from the Azure host and independently from Windows PowerShell outside the VM.
- Nova Compute service was reported `active` by the operator (exact terminal output was not preserved in this evidence).

**Verification provenance:** These November 23 results were captured from
`ubuntu@john` using `curl` without `-k` and `kubectl get ingress,certificate -A`.
They establish the server-side public-domain path and TLS trust from that VM;
independent off-cluster browser validation remains advisable.

## Final Milestone 2 integration status

- [PR #17](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/17) was reviewed and **merged**; application/migration PR #15 and Kubernetes/MongoDB PR #16 are also merged.
- On 23 November 2026, the DevStack host ran an end-to-end direct Floating IP HTTPS test with `--connect-to app.team3.group9.xyz:443:172.24.4.107:30443` and returned **HTTP 200**, with normal TLS verification. See [original screenshot](../../evidence/milestone2/public-access/19-floating-ip-30443-terminal.png).
- This proves the existing Traefik HTTPS path through the Floating IP, **not** raw application NodePort `30300`. [PR #18](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/18) proposing that optional opening was **closed without merge**.
- The original public application screenshot `16a` was taken **before the final product migration** and displays an empty storefront. The later [production reconciliation and API tests](../../evidence/milestone2/application-migration/) prove 11 products in MongoDB. Do not mislabel `16a`.
- For stronger presentation evidence, a fresh external browser screenshot showing the three Team 3 products and an exact recorded Nova Compute active state would be useful; these are not claimed as already captured.

## Evidence

The screenshots documenting the actual infrastructure configuration
and verification results are available here:

[View Phase 4 verification screenshots](../../evidence/milestone2/public-access/)

## Security Notes

- Do not commit SSH private keys, Kubernetes Secret contents,
  ACME account keys, or Terraform state files.
- Preserve Horizon's local-only access controls.
- Validate Apache and HAProxy configurations before reloading them.
- Keep OpenStack NodePort access restricted to the DevStack host.
