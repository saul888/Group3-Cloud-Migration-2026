# Milestone 2 — Flash Tans direct Floating IP / NodePort 30300 validation

**Status:** Terraform change proposed; do not claim the live test passed until a
teammate applies the plan and records its actual output.

## Context

- The Flash Tans application is served by the `flashtans/flashtans-app` NodePort
  Service at TCP `30300` (`kubernetes/app/30-service.yaml`).
- `john` has OpenStack Floating IP `172.24.4.107`.
- Traefik's HTTP/HTTPS ports `30080`/`30443` are already restricted to the
  DevStack host `172.24.4.1/32`; TCP `30300` was missing.
- This PR adds only TCP `30300`, source `172.24.4.1/32`, to the existing
  Terraform-managed OpenStack security group. The NodePort is **not** meant to be
  exposed to the public internet. Public users must use
  `https://app.team3.group9.xyz`.

## Authorized operator (John): preflight

Do not create a second Terraform state. Use the **existing state-managed**
workspace on the DevStack host, with the normal OpenStack credentials.
Synchronize the reviewed `security.tf` file only after this PR is approved.

Read-only checks, run on the **DevStack host**:

```bash
ip -4 route get 172.24.4.107
curl --max-time 8 -sS -o /dev/null -w 'NodePort before: HTTP %{http_code}\n' http://172.24.4.107:30300/ready
```

Confirm the route uses source `172.24.4.1` before using the `/32` rule.
A refused or timed-out connection before applying the rule is useful baseline
evidence, but may indicate a secondary issue; do not assume the security group
is the only possible cause.

From `john` (where `kubectl` is configured), verify that the Service and
Deployment still exist:

```bash
kubectl -n flashtans get service flashtans-app -o wide
kubectl -n flashtans get endpointslice -l kubernetes.io/service-name=flashtans-app
kubectl -n flashtans get deployment flashtans-app
```

## Apply through the existing Terraform state only

After the team approves/merges this PR, update the operator's existing
Terraform working copy without clobbering other in-progress changes.
From **that existing state-managed Terraform directory**:

```bash
terraform fmt -check
terraform validate
terraform plan -out=milestone2-nodeport30300.tfplan
terraform show -no-color milestone2-nodeport30300.tfplan
```

**Stop** if the plan proposes anything beyond creating the single intended
`openstack_networking_secgroup_rule_v2.flashtans_app_nodeport` rule. If the
plan is clean, John can apply the saved plan:

```bash
terraform apply milestone2-nodeport30300.tfplan
```

Don't run Terraform from a new clone that lacks the live state, and don't
manually create the security-group rule in Horizon or with OpenStack CLI:
that would introduce configuration drift.

## Required post-apply verification (DevStack host)

```bash
curl --max-time 10 -fsS -w '\nHTTP %{http_code}\n' http://172.24.4.107:30300/health
curl --max-time 10 -fsS -w '\nHTTP %{http_code}\n' http://172.24.4.107:30300/ready
curl --max-time 10 -fsS http://172.24.4.107:30300/api/products
```

Expected: successful HTTP response from `/health`, `/ready` reports
`{"status":"ready"}`, and `/api/products` includes all three Team 3 products.
Avoid exposing personal data in evidence. **Do not assert success without
the observed outputs**. Save a screenshot showing the route/response and the
restricted `30300` rule.

## Regressions to rule out

- Recheck public `https://app.team3.group9.xyz` and
  `https://monitor.team3.group9.xyz`.
- Recheck Kubernetes application pod readiness.
- Verify only `172.24.4.1/32` is permitted to TCP `30300`.
- Do not open TCP `30300` to `0.0.0.0/0` or in the Azure public NSG.

If no response after the Terraform change, check OpenStack security group
attachment, actual route source, Nova/Neutron status and the `NodePort`
Service endpoints before making further network changes.
