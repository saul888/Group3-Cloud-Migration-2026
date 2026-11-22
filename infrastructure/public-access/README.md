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
Both public domains responded over HTTP and HTTPS with HTTP 404,
which is expected while application Ingress routes are absent.

Production TLS issuance remains pending application and Grafana
integration. HTTPS tests using `curl -k` do not establish
certificate trust.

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
- Both domains are reachable publicly over HTTP and HTTPS.
- Let's Encrypt staging certificate issuance succeeded.

HTTP 404 responses were expected during testing because application
and monitoring Ingress routes had not yet been deployed.

## Outstanding Work

- Deploy application and Grafana Services.
- Create hostname-specific Kubernetes Ingress routes.
- Issue production TLS certificates in the appropriate namespaces.
- Verify trusted HTTPS without bypassing certificate validation.
- Enable HTTP-to-HTTPS redirects.
- Verify application and monitoring functionality through both domains.

Production certificates have not yet been issued.

## Evidence

Screenshots are stored in:

evidence/milestone2/public-access/

The screenshots document actual configuration and verification results.

## Security Notes

- Do not commit SSH private keys, Kubernetes Secret contents,
  ACME account keys, or Terraform state files.
- Preserve Horizon's local-only access controls.
- Validate Apache and HAProxy configurations before reloading them.
- Keep OpenStack NodePort access restricted to the DevStack host.
