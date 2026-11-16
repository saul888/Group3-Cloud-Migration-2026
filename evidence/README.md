# Milestone Evidence

This directory contains screenshots and supporting verification evidence for the **04-646A Cloud Computing Systems Fall 2026 Enterprise Cloud Migration Project**.

Evidence is organized by milestone and infrastructure component. Screenshots capture actual deployment configurations and command outputs, providing traceable records of implementation and verification.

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
        └── 11-internal-network-connectivity.png
```

## Milestone 1: OpenStack Infrastructure

**Evidence date:** November 16, 2026  
**Implementation:** OpenStack infrastructure provisioning using Terraform

The infrastructure evidence documents the deployment and verification of a three-node environment intended to host a Kubernetes cluster.

| Evidence | Description |
|---|---|
| `01-terraform-validation.png` | Successful `terraform validate`, confirming the Terraform configuration is valid. |
| `02-terraform-plan.png` | Successful `terraform plan`, confirming no differences between the configuration and deployed infrastructure at verification time. |
| `03-openstack-instances.png` | Three OpenStack instances (`john`, `denzel`, and `keza`) in `ACTIVE` status. |
| `04a-openstack-network.png` | OpenStack network listing showing `group3-k8s-network`. |
| `04b-openstack-subnet.png` | Subnet configuration showing `group3-k8s-subnet`, CIDR `10.30.0.0/24`, and DHCP enabled. |
| `05-openstack-router.png` | Active virtual router, `group3-k8s-router`, with an external gateway and internal subnet interface. |
| `06-openstack-security-group.png` | `group3-k8s-security` security group with internal communication, ICMP, SSH, and outbound rules. |
| `07-openstack-floating-ip.png` | Active Floating IP `172.24.4.107`, associated with the control-plane VM's fixed IP `10.30.0.137`. |
| `08-control-plane-ssh.png` | Successful SSH connection to `john`, confirming its hostname, private IP address, and completed cloud-init initialization. |
| `09-worker-denzel-ssh.png` | Successful SSH connection to `denzel` through the control-plane VM. |
| `10-worker-keza-ssh.png` | Successful SSH connection to `keza` through the control-plane VM. |
| `11-internal-network-connectivity.png` | Successful ICMP connectivity from `john` to both worker VMs, with 0% packet loss during the tests. |

### Verified Infrastructure Configuration

| Component | Configuration |
|---|---|
| Infrastructure platform | OpenStack DevStack hosted on Microsoft Azure |
| Provisioning tool | Terraform |
| Private network | `group3-k8s-network` |
| Private subnet | `10.30.0.0/24` |
| Virtual router | `group3-k8s-router` |
| Security group | `group3-k8s-security` |
| Control-plane VM | `john` — `10.30.0.137` |
| Worker VM 1 | `denzel` — `10.30.0.45` |
| Worker VM 2 | `keza` — `10.30.0.238` |
| OpenStack Floating IP | `172.24.4.107`, associated with `john` |

These screenshots establish the infrastructure provisioning and connectivity baseline for Phase 1. They do not independently verify Kubernetes installation or cluster readiness, which must be documented separately under Phase 2.

## Evidence Collection and Security

All evidence must reflect actual commands, configurations, and observed results. Screenshots should remain readable and retain sufficient context to establish what was tested.

Before committing additional evidence:

- Remove or redact passwords, authentication tokens, private SSH keys, and other secrets.
- Do not include Terraform state files, populated credential files, or Kubernetes configuration files containing sensitive access information.
- Use descriptive filenames and organize new evidence under the appropriate milestone and component.
- Review staged files before committing them to the repository.
- Record failed tests separately when they are relevant to troubleshooting; do not present them as successful verification results.

## Repository References

The Terraform implementation is maintained under `infrastructure/terraform/`.

Milestone 1 infrastructure screenshots are located under `evidence/milestone1/infrastructure/`.

Additional milestone evidence should be added as the Kubernetes, application migration, networking, security, and observability phases are implemented and verified.
