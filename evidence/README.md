# Milestone Evidence

This directory contains deployment screenshots and verification evidence for the **04-646A Cloud Computing Systems, Fall 2026 Enterprise Cloud Migration Project**.

Evidence is organized by milestone and infrastructure component. The screenshots document actual Terraform operations, deployed OpenStack resources, network connectivity, security group changes, and post-change Kubernetes verification.

## Directory Structure

```text
evidence/
├── README.md
└── milestone1/
    └── infrastructure/
        ├── 01-terraform-validation.png
        ├── 02-terraform-plan.png
        ├── 03-openstack-instances.png
        ├── 04a-openstack-network.png
        ├── 04b-openstack-subnet.png
        ├── 05-openstack-router.png
        ├── 06-openstack-security-group.png
        ├── 07-openstack-floating-ip.png
        ├── 08-control-plane-ssh.png
        ├── 09-worker-denzel-ssh.png
        ├── 10-worker-keza-ssh.png
        ├── 11-internal-network-connectivity.png
        ├── 12-terraform-state-list.png
        ├── 13-terraform-plan-reverification.png
        ├── 16-hardened-security-group.png
        ├── 17-kubernetes-post-hardening.png
        └── 18-cross-node-post-hardening.png
```

Screenshot numbers `14` and `15` are unused because those additional Terraform apply screenshots were not included in the committed evidence.

## Milestone 1: OpenStack Infrastructure

**Evidence date:** November 16, 2026  
**Infrastructure platform:** OpenStack DevStack hosted on Microsoft Azure  
**Provisioning tool:** Terraform

The infrastructure evidence documents the deployment and verification of three OpenStack virtual machines, their supporting network resources, and the security configuration required for a Kubernetes cluster.

### 1. Terraform Validation and Deployment Verification

| Evidence | Description |
|---|---|
| `01-terraform-validation.png` | Successful `terraform validate`, confirming that the Terraform configuration is syntactically valid and passes provider validation. |
| `02-terraform-plan.png` | Successful Terraform plan showing no differences between the original configuration and deployed infrastructure at verification time. |
| `12-terraform-state-list.png` | Terraform state listing showing the infrastructure resources and data sources managed or referenced by the configuration. |
| `13-terraform-plan-reverification.png` | Additional successful `terraform plan -no-color` execution from the authenticated OpenStack session, confirming no detected infrastructure drift at that time. |

These screenshots establish Terraform configuration validity, state tracking, and consistency between the configuration and the deployed resources during the recorded checks.

The original initial infrastructure `terraform apply` execution log is not included in this evidence collection. Deployment results are supported by Terraform state, successful no-change plans, and direct OpenStack resource verification.

### 2. OpenStack Resource Verification

| Evidence | Description |
|---|---|
| `03-openstack-instances.png` | Three OpenStack instances (`john`, `denzel`, and `keza`) in `ACTIVE` status. |
| `04a-openstack-network.png` | OpenStack network listing showing the provisioned `group3-k8s-network`. |
| `04b-openstack-subnet.png` | Subnet configuration showing `group3-k8s-subnet`, CIDR `10.30.0.0/24`, and DHCP enabled. |
| `05-openstack-router.png` | Active `group3-k8s-router` with an external gateway and an interface connected to the private subnet. |
| `06-openstack-security-group.png` | Original security group configuration before hardening, including broad internal TCP and UDP ingress rules. |
| `07-openstack-floating-ip.png` | Active Floating IP `172.24.4.107`, associated with the control-plane VM's fixed IP `10.30.0.137`. |

### 3. VM Accessibility and Internal Connectivity

| Evidence | Description |
|---|---|
| `08-control-plane-ssh.png` | Successful SSH connection to `john`, confirming hostname, private IP address, and completed cloud-init initialization. |
| `09-worker-denzel-ssh.png` | Successful SSH connection to `denzel` through the control-plane VM. |
| `10-worker-keza-ssh.png` | Successful SSH connection to `keza` through the control-plane VM. |
| `11-internal-network-connectivity.png` | Successful ICMP connectivity from `john` to both worker VMs, with 0% packet loss during the recorded tests. |

### 4. Security Group Hardening

The initial Terraform deployment permitted unrestricted TCP and UDP ingress traffic between instances on the Kubernetes subnet.

Following coordination with the Kubernetes implementation team, the security group was updated to permit explicitly identified Kubernetes and Calico traffic.

The following ingress permissions were configured:

| Protocol | Port | Allowed source | Purpose |
|---|---|---|---|
| TCP | 22 | `10.30.0.0/24` | Internal SSH access |
| TCP | 22 | `172.24.4.0/24` | SSH access from the OpenStack external network |
| TCP | 6443 | `10.30.0.0/24` | Kubernetes API server |
| TCP | 10250 | `10.30.0.0/24` | Kubernetes kubelet API |
| TCP | 5473 | `10.30.0.0/24` | Calico Typha |
| UDP | 4789 | `10.30.0.0/24` | Calico VXLAN encapsulation |
| ICMP | — | `10.30.0.0/24` | Internal network diagnostics |

The unrestricted internal TCP and UDP ingress rules were subsequently removed through Terraform.

| Evidence | Description |
|---|---|
| `16-hardened-security-group.png` | Final OpenStack security group listing confirming that the unrestricted internal TCP/UDP ingress rules were removed and the explicitly permitted ingress rules remain. |

**Security scope and limitations:** All three VMs currently share the same OpenStack security group. Consequently, the permitted ingress ports apply across the group rather than being restricted to specific destination roles. IPv4 and IPv6 outbound traffic remains allowed by the security group's default egress rules.

Application NodePorts `30080` (HTTP) and `30443` (HTTPS) are planned for the ingress phase but are not included in this Milestone 1 configuration. Their future security group rules must restrict access to the intended DevStack host traffic source.

### 5. Post-Hardening Kubernetes Verification

After removing the broad TCP and UDP ingress rules, Kubernetes and Calico health were checked to ensure that the security changes had not disrupted the running cluster.

| Evidence | Description |
|---|---|
| `17-kubernetes-post-hardening.png` | Verification that all three Kubernetes nodes remained `Ready` and the Calico components, including node agents and Typha, remained running after the firewall update. |
| `18-cross-node-post-hardening.png` | Successful HTTP connectivity test between temporary Pods on different worker nodes, returning `cross-node-ok` after the security changes. |

The cross-node test used:

- **Client Pod:** `nettest-keza`, running on `keza`.
- **Server Pod:** `nettest-denzel`, running on `denzel`.
- **Test protocol:** HTTP over TCP port `8080`.
- **Observed response:** `cross-node-ok`.

The test provides evidence that the verified application traffic continued to work across worker nodes after security hardening. It does not establish that every possible Kubernetes or application network flow has been tested.

### 6. Verified Infrastructure Configuration

| Component | Configuration |
|---|---|
| Infrastructure platform | OpenStack DevStack hosted on Microsoft Azure |
| Infrastructure as Code | Terraform |
| Private network | `group3-k8s-network` |
| Private subnet | `10.30.0.0/24` |
| Virtual router | `group3-k8s-router` |
| Security group | `group3-k8s-security` |
| Control-plane VM | `john` — `10.30.0.137` |
| Worker VM 1 | `denzel` — `10.30.0.45` |
| Worker VM 2 | `keza` — `10.30.0.238` |
| OpenStack Floating IP | `172.24.4.107`, associated with `john` |
| Kubernetes version verified | `v1.36.6` |
| Kubernetes node status | Three nodes `Ready` |
| CNI | Calico |
| Pod CIDR | `10.244.0.0/16` |
| Calico encapsulation | VXLAN |
| Calico BGP | Disabled |

## Verification Summary

The collected evidence supports the following outcomes:

1. Terraform configuration validation completed successfully.
2. Terraform tracked the deployed OpenStack resources.
3. No infrastructure drift was detected during the recorded no-change Terraform plans.
4. Three OpenStack VMs were provisioned and verified as active.
5. The private network, subnet, router, security group, and Floating IP were verified.
6. SSH access and internal VM communication were demonstrated.
7. Broad internal TCP and UDP ingress permissions were replaced with explicit Kubernetes and Calico ingress rules.
8. All three Kubernetes nodes remained ready after security hardening.
9. Calico components remained operational.
10. Cross-node HTTP communication succeeded after the firewall update.

This evidence primarily documents **Phase 1: Cloud Infrastructure Provisioning**, with additional Kubernetes and Calico verification supporting **Phase 2: Kubernetes Cluster Setup**.

It does not, by itself, establish completion of all Phase 2 requirements, including comprehensive NetworkPolicy enforcement testing.

## Evidence Collection and Security

All evidence must reflect actual commands, configurations, and observed results. Screenshots should remain readable and retain sufficient context to identify the operation performed and its outcome.

Before committing additional evidence:

- Remove or redact passwords, authentication tokens, private SSH keys, and other secrets.
- Do not commit Terraform state files, populated credential files, or Kubernetes configuration files containing sensitive access information.
- Use descriptive filenames and organize evidence under the appropriate milestone and component.
- Review staged files before committing them to the repository.
- Preserve relevant failure evidence separately when documenting troubleshooting.
- Distinguish historical configuration screenshots from evidence of the current deployed state.
- Do not represent planned work or incomplete verification as a completed implementation.

## Repository References

**Terraform implementation:** `infrastructure/terraform/`

**Milestone 1 infrastructure evidence:** `evidence/milestone1/infrastructure/`

**Terraform security configuration:** `infrastructure/terraform/security.tf`

Additional milestone evidence will be added as the application migration, ingress, security, monitoring, and operational verification phases progress.


## Milestone 2 integration (23 November 2026)

The evidence above was originally collected for Milestone 1. **Phases 3 and 4 have since been completed.** See the up-to-date [Milestone 2 submission index](../docs/milestone2_submission_index.md) for exact rubric mapping and the final report.

- [Phase 3 production reconciliation and 11 products](milestone2/application-migration/)
- [Kubernetes/MongoDB StatefulSet and resilience tests](milestone2/kubernetes-mongodb/README.md)
- [Public TLS, DNS and direct Floating IP HTTPS evidence](milestone2/public-access/README.md)

The earlier public storefront screenshot `16a` was taken before the final data migration and displays an empty product list. The later production reconciliation/cluster tests support the full 11-product count. The latest original terminal screenshot records the OpenStack Floating IP HTTPS route returning HTTP 200.
