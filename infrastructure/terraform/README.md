# OpenStack Infrastructure Provisioning with Terraform

**Project:** Group 3 — Enterprise Cloud Migration
**Course:** 04-646A Cloud Computing Systems, Fall 2026
**Institution:** Carnegie Mellon University Africa
**Phase:** Phase 1 — Infrastructure Planning and Automation
**Contributor:** John Akech
**Original working branch:** `feature/openstack-iac` (subsequently merged into `main`)

## 1. Overview

This directory contains the Terraform Infrastructure as Code (IaC) configuration used to provision OpenStack resources for Group 3's Enterprise Cloud Migration project.

The objective is to establish the compute and networking infrastructure required for a three-node Kubernetes deployment.

The environment consists of an Ubuntu virtual machine hosted on Microsoft Azure, an OpenStack DevStack installation running on that machine, and three Ubuntu instances provisioned within OpenStack using Terraform.

**Scope:** Terraform manages OpenStack networking, security, SSH key registration, virtual machines, and Floating IP resources. It does not provision the Azure host, install DevStack, or install Kubernetes.

## 2. Deployment Architecture

```text
Windows Workstation
        |
        | SSH
        v
Microsoft Azure VM
group3-devstack
Ubuntu 24.04 LTS
16 vCPUs | 64 GiB RAM | 256 GiB Disk
        |
        v
OpenStack DevStack
Nova | Neutron | Glance | Keystone | Horizon
        |
        v
Existing OpenStack External Network
172.24.4.0/24
        |
        v
Virtual Router: group3-k8s-router
Private Gateway: 10.30.0.1
        |
        v
Private Network: group3-k8s-network
Subnet: 10.30.0.0/24
        |
        +---- john    10.30.0.137
        |     Intended Kubernetes control plane
        |
        +---- denzel  10.30.0.45
        |     Intended Kubernetes worker
        |
        +---- keza    10.30.0.238
              Intended Kubernetes worker
```

The `john` instance is associated with OpenStack Floating IP `172.24.4.107`.

This address belongs to the OpenStack external network hosted within Azure. It is not directly accessible from the public internet.

## 3. Deployment Environment

### 3.1 Azure Host

| Property | Configuration |
|---|---|
| VM name | `group3-devstack` |
| Resource group | `Group-Three` |
| Region | South Africa North |
| Operating system | Ubuntu 24.04 LTS |
| VM size | Standard D16s_v5 |
| vCPUs | 16 |
| RAM | 64 GiB |
| Disk | 256 GiB |
| Private IP | `172.16.0.4` |
| Public IP at verification | `102.133.163.20` |

Nested virtualization and KVM availability were verified before launching OpenStack virtual machines.

### 3.2 Software Versions

| Component | Version used |
|---|---|
| OpenStack DevStack | stable/2026.2 |
| Terraform | 1.17.2 |
| OpenStack Terraform provider | 3.4.0 |
| Host operating system | Ubuntu 24.04 LTS |
| Guest operating system | Ubuntu 24.04 LTS |

The Terraform configuration permits Terraform versions `>= 1.5.0` and specifies the OpenStack provider constraint `~> 3.4.0`.

The checked-in `.terraform.lock.hcl` records the selected provider dependency.

### 3.3 OpenStack Preparation

OpenStack DevStack was installed separately from the Terraform configuration.

The following prerequisites were prepared:

- Functional OpenStack compute, networking, image, and authentication services.
- An Ubuntu 24.04 cloud image named `ubuntu-24.04`.
- An existing external network named `public`.
- An OpenStack compute flavor named `m1.medium`.
- Administrative credentials for OpenStack API access.

The OpenStack Horizon dashboard was accessed through an SSH tunnel rather than exposing it directly on a public HTTP endpoint.

## 4. Terraform Resources

### 4.1 Networking

The `network.tf` file defines:

- Private network: `group3-k8s-network`
- Private subnet: `group3-k8s-subnet`
- Subnet CIDR: `10.30.0.0/24`
- DHCP: Enabled
- DNS servers: `8.8.8.8` and `1.1.1.1`
- Virtual router: `group3-k8s-router`
- Router interface connecting the private subnet to the router

The router references the existing external network named `public`.

The deployed virtual machines reported `10.30.0.1` as their default gateway. This gateway address was observed during verification rather than explicitly specified in the Terraform subnet resource.

### 4.2 Network Security

The `security.tf` file creates `group3-k8s-security`. It was tightened for the active Kubernetes/Calico configuration after initial provisioning. The current rules are:

| Protocol/port | Permitted source | Purpose |
|---|---|---|
| ICMP | `10.30.0.0/24` | Private-network diagnostics |
| TCP 22 | `172.24.4.0/24` | SSH from the OpenStack external network |
| TCP 22 | `10.30.0.0/24` | Internal administrative SSH |
| TCP 6443 | `10.30.0.0/24` | Kubernetes API |
| TCP 10250 | `10.30.0.0/24` | Kubelet API |
| TCP 5473 | `10.30.0.0/24` | Calico Typha (confirm required) |
| UDP 4789 | `10.30.0.0/24` | Calico VXLAN encapsulation |

The original unrestricted internal TCP/UDP ingress rules were removed. The Terraform configuration does not explicitly define egress rules. Before claiming least-privilege completion, confirm that the `172.24.4.0/24` SSH source is no broader than necessary, and whether Typha actually uses TCP 5473 in this deployment.

No application NodePort ingress rules are included in the Phase 1 template. When NodePorts are added in later phases, their ingress sources **must be restricted to the DevStack host's verified IP**. Post-hardening test evidence is under `evidence/milestone1/infrastructure/16-*.png`, `17-*.png` and `18-*.png`.

### 4.3 SSH Authentication

The `keypair.tf` file registers an OpenStack key pair named:

`group3-k8s-key`

It references the public key stored in `group3-k8s.pub`.

The corresponding private key is maintained separately and is not included in this repository.

### 4.4 Compute Instances

The `compute.tf` file uses Terraform's `for_each` mechanism to define three Ubuntu instances.

| Instance | Intended role | Observed private IP |
|---|---|---|
| `john` | Kubernetes control plane | `10.30.0.137` |
| `denzel` | Kubernetes worker | `10.30.0.45` |
| `keza` | Kubernetes worker | `10.30.0.238` |

All three instances use:

- Image: `ubuntu-24.04`
- Flavor: `m1.medium`
- Observed flavor specifications: 2 vCPUs, 4 GiB RAM, 40 GiB disk
- Network: `group3-k8s-network`
- Security group: `group3-k8s-security`
- SSH key pair: `group3-k8s-key`

The intended Kubernetes roles are stored as OpenStack instance metadata.

Terraform does not install Kubernetes or configure these roles within the guest operating systems.

Private IP addresses were assigned by OpenStack. The Terraform configuration does not explicitly assign fixed private IP addresses to these instances.

### 4.5 Floating IP

The `floating-ip.tf` file allocates a Floating IP from the existing OpenStack external network.

It identifies the Neutron network port belonging to `john` and associates the Floating IP with that port.

The observed association is:

| Property | Value |
|---|---|
| Floating IP | `172.24.4.107` |
| Instance | `john` |
| Private IP | `10.30.0.137` |

The Floating IP was successfully used for SSH access from the Azure host.

## 5. Repository Structure

```text
infrastructure/terraform/
├── .gitignore
├── .terraform.lock.hcl
├── README.md
├── compute.tf
├── floating-ip.tf
├── group3-k8s.pub
├── keypair.tf
├── network.tf
├── providers.tf
└── security.tf
```

The Terraform source files define the OpenStack infrastructure. The public-key file supports instance authentication, and the lock file records the selected provider dependency.

Terraform state, private SSH keys, and credentials are excluded from version control.

## 6. Deployment Procedure

### 6.1 Prerequisites

Deployment requires:

1. An operational OpenStack environment.
2. Valid OpenStack API credentials.
3. The external network `public`.
4. The Ubuntu image `ubuntu-24.04`.
5. The compute flavor `m1.medium`.
6. A valid `group3-k8s.pub` public-key file.
7. Sufficient compute, memory, storage, and networking capacity.
8. Compatible network address ranges.

The environment must be prepared before applying the Terraform configuration.

### 6.2 Initialize the Environment

The original deployment was performed on the Azure host using the `stack` account.

OpenStack authentication was loaded using:

```bash
source /opt/stack/devstack/openrc admin admin
```

The original working directory was:

```text
/opt/stack/group3-terraform
```

### 6.3 Terraform Commands

```bash
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

| Command | Purpose |
|---|---|
| `terraform init` | Initializes the working directory and provider |
| `terraform fmt` | Formats Terraform configuration |
| `terraform validate` | Checks configuration validity |
| `terraform plan` | Previews proposed infrastructure changes |
| `terraform apply` | Applies the approved infrastructure changes |

The execution plan must be reviewed before running `terraform apply`.

### 6.4 Existing Deployment and State Management

The existing Group 3 infrastructure is already managed by Terraform state stored on the Azure host.

Terraform state files are deliberately excluded from GitHub because they can contain sensitive information.

A fresh clone of this repository does not contain the state associated with the running environment.

**Do not run `terraform apply` or `terraform destroy` against the existing deployment from an independent workspace without coordinating Terraform state management.**

An authorized deployment in another OpenStack environment may also require adjustments to images, flavors, networks, and authentication settings.

## 7. Verification Results

The following tests were completed on November 16, 2026.

### 7.1 Terraform Validation

The command:

```bash
terraform validate
```

returned:

```text
Success! The configuration is valid.
```

A subsequent:

```bash
terraform plan
```

returned:

```text
No changes. Your infrastructure matches the configuration.
```

This confirmed that Terraform detected no required changes in the existing deployment at the time of verification.

### 7.2 Virtual Machine Status

All three instances were reported as `ACTIVE` by OpenStack Nova.

### 7.3 SSH Access and Cloud-Init

SSH connectivity was successfully established to all three instances.

Each instance returned its expected hostname and:

```text
status: done
```

This confirmed successful SSH authentication and completion of cloud-init initialization.

### 7.4 Private Network Connectivity

ICMP connectivity was tested from `john` to both worker instances.

| Destination | Packets received | Packet loss |
|---|---|---|
| `denzel` (`10.30.0.45`) | 3/3 | 0% |
| `keza` (`10.30.0.238`) | 3/3 | 0% |

These results confirmed successful connectivity from the intended control-plane node to both workers.

### 7.5 DNS and Outbound HTTPS

All three instances successfully resolved `archive.ubuntu.com` and received HTTP 200 responses when accessing the tested Ubuntu package repository through HTTPS.

| Instance | DNS | HTTPS |
|---|---|---|
| `john` | Successful | HTTP 200 |
| `denzel` | Successful | HTTP 200 |
| `keza` | Successful | HTTP 200 |

These results establish connectivity to the tested destination only. Access to additional Kubernetes repositories and container registries requires separate verification.

## 8. Security Considerations

The implementation uses SSH key-based authentication, Azure Network Security Group restrictions, OpenStack security groups, and SSH tunneling for administrative dashboard access.

The following must not be committed to this repository:

- Private SSH keys
- OpenStack passwords or tokens
- GitHub personal access tokens
- Terraform state files
- Secret-bearing Terraform variable files
- Credential-bearing OpenStack configuration files

The included `.gitignore` reduces the risk of accidental commits but does not replace manual review or secret scanning.

## 9. Known Limitations

The current implementation has the following limitations:

1. **Single Azure host:** All three OpenStack instances run on the same underlying Azure VM, creating a single point of failure.
2. **Development environment:** DevStack is intended for development and testing rather than production operations.
3. **Local Terraform state:** A shared remote state backend has not been configured.
4. **Residual security considerations:** Verify SSH source scope, necessity of Calico Typha access, and restrict all future application NodePort ingress to the DevStack host.
5. **No direct public application access:** The OpenStack Floating IP is not publicly routable from the internet.
6. **Kubernetes not provisioned by Terraform:** The configuration creates Ubuntu instances but does not install or initialize Kubernetes.

## 10. Implementation Status

| Activity | Status |
|---|---|
| Prepare Azure host and OpenStack | Completed |
| Verify nested virtualization | Completed |
| Register Ubuntu image | Completed |
| Deploy private network and subnet | Completed |
| Deploy router and router interface | Completed |
| Configure security group | Completed |
| Register SSH public key | Completed |
| Deploy three Ubuntu instances | Completed |
| Allocate and associate Floating IP | Completed |
| Verify SSH and cloud-init | Completed |
| Verify private network connectivity | Completed |
| Verify DNS and outbound HTTPS | Completed |
| Validate Terraform configuration | Completed |
| Confirm zero-change Terraform plan | Completed |
| Commit and push Terraform configuration | Completed |

The migration strategy, risk assessment, and rollback plan are separate Phase 1 documentation deliverables coordinated within the team.

## 11. Phase 2 Handover

The infrastructure provides three operational Ubuntu instances for the Kubernetes implementation team.

Phase 2 requires:

1. Installing Kubernetes prerequisites and a container runtime.
2. Initializing the control plane using `kubeadm`.
3. Joining both worker nodes.
4. Installing a NetworkPolicy-capable CNI, such as Calico or Cilium.
5. Validating cluster health through `kubectl get nodes`.

The Kubernetes team subsequently documented three Ready nodes and installed Calico. See `kubernetes/README.md`, `kubernetes/evidence/` and `docs/milestone1_submission_audit.md` for their configuration, screenshots and verification limitations.

## 12. Individual Contribution

**John Akech — OpenStack Infrastructure and Terraform Automation**

Prepared and verified the Azure-hosted OpenStack environment, developed the Terraform configuration for networking, routing, security groups, SSH key registration, compute instances, and Floating IP association, and performed infrastructure connectivity and deployment validation.

The contribution also included troubleshooting virtualization and networking issues, documenting the infrastructure, and publishing the Terraform configuration to the team's GitHub repository.

**Initial infrastructure commit:** `bd1707b`

---

**Group 3 — Enterprise Cloud Migration**
**Carnegie Mellon University Africa**
**04-646A Cloud Computing Systems, Fall 2026**