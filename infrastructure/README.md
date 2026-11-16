# OpenStack Infrastructure Provisioning with Terraform

**Project:** Group 3 — Enterprise Cloud Migration  
**Course:** 04-646A Cloud Computing Systems, Fall 2026  
**Institution:** Carnegie Mellon University Africa  
**Project Phase:** Phase 1 — Infrastructure Planning and Automation  
**Contributor:** John Akech  
**GitHub Branch:** `feature/openstack-iac`

---

## 1. Overview

This directory contains the Terraform configuration used to provision the OpenStack infrastructure for Group 3's Enterprise Cloud Migration project.

The objective of this work is to establish the infrastructure required to deploy a three-node Kubernetes cluster on OpenStack.

The deployment uses Microsoft Azure to host an Ubuntu virtual machine running OpenStack DevStack. Terraform manages the OpenStack networking, security, compute, and Floating IP resources required for the Kubernetes environment.

The implementation consists of two distinct activities:

1. **OpenStack environment preparation:** Provisioning the Azure host, verifying nested virtualization, installing DevStack, and configuring the required OpenStack services and Ubuntu image.
2. **Infrastructure provisioning with Terraform:** Defining and deploying the private network, subnet, router, security group, SSH key pair, three Ubuntu virtual machines, and Floating IP.

The Terraform configuration in this directory covers the second activity. Azure host provisioning, DevStack installation, and Kubernetes installation are not automated by these Terraform files.

## 2. Infrastructure Architecture

The deployment follows a layered architecture.

```text
                      Windows Workstation
                              |
                              | SSH
                              v
                  Microsoft Azure Public IP
                       102.133.163.20
                              |
                              v
                +--------------------------+
                | Azure Virtual Machine    |
                | group3-devstack          |
                | Ubuntu 24.04 LTS         |
                | 16 vCPUs / 64 GiB RAM    |
                | 256 GiB Storage          |
                +--------------------------+
                              |
                              v
                +--------------------------+
                | OpenStack DevStack       |
                | Nova, Neutron, Glance    |
                | Keystone, Horizon        |
                +--------------------------+
                              |
                              v
                   Existing External Network
                        172.24.4.0/24
                              |
                              v
                      OpenStack Router
                  group3-k8s-router
                    Gateway: 10.30.0.1
                              |
                              v
                   OpenStack Private Network
                    group3-k8s-network
                       10.30.0.0/24
                              |
                +-------------+-------------+
                |             |             |
                v             v             v
            +--------+    +--------+    +--------+
            |  john  |    | denzel |    |  keza  |
            +--------+    +--------+    +--------+
            Control       Worker 1     Worker 2
            Plane

          10.30.0.137   10.30.0.45   10.30.0.238
```

The `john` instance is associated with the OpenStack Floating IP `172.24.4.107`.

**Network access clarification:** The Floating IP belongs to the external network configured within the Azure-hosted OpenStack environment. It is not directly reachable from the public internet. Public application access requires additional traffic-forwarding and security configuration.

## 3. Technology Stack

| Technology | Version or Configuration | Purpose |
|---|---|---|
| Microsoft Azure | Standard D16s_v5 | Hosts the OpenStack environment |
| Ubuntu Server | 24.04 LTS | Host and guest operating systems |
| OpenStack DevStack | stable/2026.2 | Private cloud environment |
| Terraform | 1.17.2 | Infrastructure as Code |
| OpenStack Terraform Provider | 3.4.0 | OpenStack resource management |
| KVM/QEMU | Hardware-assisted virtualization | Guest virtual machine execution |
| OpenStack Nova | DevStack service | Compute management |
| OpenStack Neutron / OVN | DevStack networking | Networking, routing, and security |
| OpenStack Glance | DevStack service | Virtual machine image management |
| OpenStack Keystone | DevStack service | Identity and authentication |
| OpenStack Horizon | DevStack service | Web-based administration |

## 4. Host Environment

### 4.1 Azure Virtual Machine

OpenStack was deployed on an Azure virtual machine with the following configuration.

| Property | Value |
|---|---|
| Virtual machine name | `group3-devstack` |
| Resource group | `Group-Three` |
| Azure region | South Africa North |
| Operating system | Ubuntu 24.04 LTS |
| Instance size | Standard D16s_v5 |
| Virtual CPUs | 16 |
| Memory | 64 GiB |
| Storage | 256 GiB |
| Azure private IP | `172.16.0.4` |
| Azure public IP at verification | `102.133.163.20` |

These values describe the deployed environment at the time of verification. Public IP persistence depends on the Azure IP configuration.

### 4.2 Nested Virtualization

Nested virtualization was verified before deploying OpenStack instances.

The OpenStack compute service was configured to use KVM virtualization, allowing the Azure virtual machine to host additional virtual machines.

### 4.3 OpenStack Installation

OpenStack was installed using DevStack in the following directory:

`/opt/stack/devstack`

The core OpenStack services were checked following installation.

An Ubuntu 24.04 cloud image was uploaded to Glance and registered under the name:

`ubuntu-24.04`

This image was subsequently used to provision the three virtual machines.

OpenStack Horizon was accessed through an SSH tunnel rather than being exposed directly through a public HTTP endpoint.

**Environment limitation:** DevStack is intended primarily for development and testing. The environment should not be represented as a production-grade OpenStack deployment.

## 5. Terraform Infrastructure

Terraform was used to define and deploy the following OpenStack resources.

### 5.1 Network and Subnet

| Property | Configuration |
|---|---|
| Network name | `group3-k8s-network` |
| Subnet CIDR | `10.30.0.0/24` |
| Subnet gateway | `10.30.0.1` |
| Virtual router | `group3-k8s-router` |
| Existing external network | `public` |
| External network CIDR | `172.24.4.0/24` |

The private network provides connectivity between the three Ubuntu instances.

The virtual router connects this subnet to the existing OpenStack external network, supporting outbound network access.

The external network was already present in DevStack and was referenced by Terraform. It was not created by this Terraform configuration.

### 5.2 Security Group

Terraform created the following security group:

`group3-k8s-security`

The configured ingress rules permit:

- Internal TCP traffic originating from `10.30.0.0/24`.
- Internal UDP traffic originating from `10.30.0.0/24`.
- Internal ICMP traffic originating from `10.30.0.0/24`.
- SSH access on TCP port 22 originating from `172.24.4.0/24`.

The deployment also permits outbound traffic through the security group's egress configuration.

These permissions support initial inter-node communication and administrative access. Internal TCP and UDP access is intentionally broad for the initial environment and would require further restriction for production use.

### 5.3 SSH Key Pair

The OpenStack key pair is named:

`group3-k8s-key`

Terraform registers the public key stored in:

`group3-k8s.pub`

The corresponding private key is maintained separately from the GitHub repository.

The Terraform configuration references the public-key file relative to the module directory.

### 5.4 Virtual Machine Instances

Three Ubuntu virtual machines were provisioned through Terraform.

| Instance | Intended Kubernetes role | Private IP |
|---|---|---|
| `john` | Control plane | `10.30.0.137` |
| `denzel` | Worker node 1 | `10.30.0.45` |
| `keza` | Worker node 2 | `10.30.0.238` |

Each instance uses the following configuration:

| Property | Value |
|---|---|
| Operating system | Ubuntu 24.04 LTS |
| OpenStack image | `ubuntu-24.04` |
| Flavor | `m1.medium` |
| Virtual CPUs | 2 |
| Memory | 4 GiB |
| Disk | 40 GiB |
| Network | `group3-k8s-network` |
| Security group | `group3-k8s-security` |

The listed private IP addresses were observed in the deployed environment. They should not be assumed to remain unchanged following resource recreation unless fixed-address assignment is explicitly configured.

### 5.5 Floating IP

| Property | Value |
|---|---|
| Floating IP | `172.24.4.107` |
| Associated instance | `john` |
| Instance private IP | `10.30.0.137` |

The Floating IP was used to establish SSH connectivity from the Azure host to the `john` instance.

The worker instances were accessed through the private network using the control-plane instance as an SSH jump host.

## 6. Repository Structure

```text
infrastructure/
└── terraform/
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

### File Descriptions

| File | Description |
|---|---|
| `providers.tf` | OpenStack provider configuration |
| `network.tf` | Private network, subnet, router, and router interface |
| `security.tf` | Security group and network access rules |
| `keypair.tf` | OpenStack SSH public-key registration |
| `compute.tf` | Three Ubuntu virtual machine instances |
| `floating-ip.tf` | Floating IP allocation and association |
| `group3-k8s.pub` | SSH public key |
| `.terraform.lock.hcl` | Terraform provider dependency selections |
| `.gitignore` | Exclusion rules for local and sensitive files |
| `README.md` | Infrastructure architecture and deployment documentation |

## 7. Deployment Procedure

### 7.1 Prerequisites

Before deploying the Terraform configuration, the following requirements must be satisfied:

1. A functioning OpenStack environment is available.
2. Terraform and the required OpenStack provider can be installed.
3. Valid OpenStack authentication credentials are available.
4. The external network named `public` exists.
5. The Ubuntu image named `ubuntu-24.04` is available in Glance.
6. The compute flavor `m1.medium` exists.
7. The SSH public-key file `group3-k8s.pub` is present.
8. Sufficient compute, memory, disk, and network capacity is available.
9. The configured private subnet does not conflict with existing network ranges.

The configuration is intended for the project's prepared OpenStack environment. Deploying it elsewhere may require environment-specific adjustments.

### 7.2 Load OpenStack Credentials

On the existing Azure host, switch to the `stack` account:

```bash
sudo -u stack -i
```

Load the OpenStack administrator environment:

```bash
source /opt/stack/devstack/openrc admin admin
```

This loads the authentication variables required by the OpenStack Terraform provider.

Authentication credentials must not be committed to version control.

### 7.3 Navigate to the Terraform Directory

The original deployment was performed from:

```bash
cd /opt/stack/group3-terraform
```

### 7.4 Initialize Terraform

```bash
terraform init
```

This initializes the working directory and installs the configured provider.

### 7.5 Validate the Configuration

```bash
terraform fmt -check
terraform validate
```

These commands verify formatting and configuration validity.

### 7.6 Review the Execution Plan

```bash
terraform plan
```

The execution plan should be reviewed before making changes to infrastructure.

### 7.7 Apply the Configuration

For an authorized initial deployment into a compatible environment:

```bash
terraform apply
```

Terraform displays the proposed changes and requests confirmation before applying them.

**Existing deployment warning:** The live Group 3 deployment is already tracked by Terraform state stored on the Azure host. The state files are intentionally excluded from this repository.

A fresh repository clone does not contain that state. Running `terraform apply` against the existing environment from a new Terraform workspace could result in duplicate-resource creation attempts or resource conflicts.

Existing infrastructure should only be managed through the authoritative Terraform state or after an explicitly coordinated state migration or resource import.

The `terraform destroy` command must not be used against the shared environment without authorization.

## 8. Infrastructure Validation

The following verification activities were completed on November 16, 2026.

### 8.1 Terraform Validation

The command:

```bash
terraform validate
```

returned:

```text
Success! The configuration is valid.
```

The subsequent execution of:

```bash
terraform plan
```

returned:

```text
No changes. Your infrastructure matches the configuration.
```

This confirmed that Terraform detected no required changes at the time of verification.

### 8.2 Instance Status

The OpenStack command:

```bash
openstack server list
```

confirmed that all three Ubuntu instances were in the `ACTIVE` state.

### 8.3 SSH Access and Initialization

SSH access was tested on all three instances.

The control-plane instance was accessed using:

```bash
ssh -i ~/.ssh/group3-k8s \
  ubuntu@172.24.4.107 \
  'hostname && cloud-init status'
```

The response was:

```text
john
status: done
```

Equivalent checks through SSH jump connections confirmed:

```text
denzel
status: done
```

and:

```text
keza
status: done
```

These tests confirmed that the instances were accessible through the configured SSH paths and that cloud-init had completed successfully.

### 8.4 Internal Network Connectivity

ICMP connectivity was tested from `john` to the two worker instances.

| Source | Destination | Packets received | Packet loss |
|---|---|---|---|
| `john` | `denzel` (`10.30.0.45`) | 3 of 3 | 0% |
| `john` | `keza` (`10.30.0.238`) | 3 of 3 | 0% |

The results demonstrated successful communication from the intended control-plane instance to both worker instances.

### 8.5 DNS and HTTPS Connectivity

DNS resolution and outbound HTTPS connectivity were tested on all three instances using `archive.ubuntu.com`.

| Instance | DNS resolution | HTTPS response |
|---|---|---|
| `john` | Successful | HTTP 200 |
| `denzel` | Successful | HTTP 200 |
| `keza` | Successful | HTTP 200 |

These results confirmed that each instance could resolve the tested domain and reach the Ubuntu package repository over HTTPS.

The tests do not establish connectivity to every external package repository or container registry required by subsequent deployment phases.

## 9. Security Considerations

The deployment incorporates the following controls:

- SSH key-based authentication for administrative access.
- Azure Network Security Group restrictions for access to the Azure host.
- OpenStack security groups for guest-instance network traffic.
- SSH tunneling for access to the OpenStack Horizon dashboard.
- Separation of public SSH keys from private SSH credentials.
- Git ignore rules to reduce the risk of committing local state and credential files.

The following information must not be committed:

- SSH private keys.
- OpenStack passwords and authentication tokens.
- GitHub personal access tokens.
- Terraform state files.
- Secret-bearing Terraform variable files.
- Credential-bearing OpenStack environment files.
- DevStack configuration containing actual credentials.

Terraform state may contain sensitive infrastructure attributes and must be protected independently of the configuration files.

The current network security rules are appropriate for the project's initial connectivity requirements but have not been assessed or hardened to production security standards.

## 10. Known Limitations

The following limitations apply to the deployed infrastructure.

### 10.1 Single Host Dependency

All three OpenStack instances run on one underlying Azure virtual machine.

Consequently, failure of the Azure host would affect all three instances. The environment does not provide independent physical-host redundancy.

### 10.2 Development-Oriented OpenStack Deployment

The environment uses DevStack, which is primarily intended for development and testing rather than production cloud operations.

### 10.3 Local Terraform State

Terraform state is maintained on the Azure host. A shared remote state backend and state-locking workflow have not been configured.

### 10.4 Public Network Accessibility

The OpenStack Floating IP is not directly reachable from the public internet.

Application exposure through the team's public domain names requires additional Azure networking, forwarding, ingress, and HTTPS configuration.

### 10.5 Kubernetes Deployment

The infrastructure consists of three running Ubuntu instances intended to host Kubernetes.

The Terraform configuration does not install Kubernetes, initialize a control plane, join worker nodes, or configure a Kubernetes Container Network Interface plugin.

Those activities belong to Phase 2 and require separate verification.

## 11. Implementation Status

The following infrastructure activities were completed and verified as part of the Phase 1 provisioning work.

| Activity | Status |
|---|---|
| Provision Azure host | Completed |
| Verify nested virtualization | Completed |
| Install OpenStack DevStack | Completed |
| Verify core OpenStack services | Completed |
| Register Ubuntu 24.04 cloud image | Completed |
| Configure Terraform OpenStack provider | Completed |
| Provision private network and subnet | Completed |
| Provision virtual router and interface | Completed |
| Configure security group | Completed |
| Register OpenStack SSH key pair | Completed |
| Provision three Ubuntu instances | Completed |
| Allocate and associate Floating IP | Completed |
| Verify SSH access and cloud-init | Completed |
| Verify control-plane-to-worker connectivity | Completed |
| Verify DNS and outbound HTTPS connectivity | Completed |
| Validate Terraform configuration | Completed |
| Verify zero-change Terraform plan | Completed |
| Commit and push Terraform files to GitHub | Completed |

These results establish that the infrastructure provisioning work was deployed and tested.

The overall Phase 1 deliverable also includes a migration strategy, risk assessment, and rollback plan. Those documents are managed separately through the team's documentation work and are not claimed as completed by this Terraform README.

## 12. Next Phase: Kubernetes Deployment

The provisioned instances provide the infrastructure foundation for Phase 2.

The Kubernetes implementation team is responsible for:

1. Installing the required container runtime and Kubernetes components.
2. Initializing the control plane using `kubeadm`.
3. Joining the two worker instances.
4. Installing a NetworkPolicy-capable CNI plugin, such as Calico or Cilium.
5. Verifying cluster health using:

```bash
kubectl get nodes
```

Successful Phase 2 validation requires the three Kubernetes nodes to report `Ready`.

The infrastructure checks documented in this README do not substitute for Kubernetes cluster validation.

## 13. Individual Contribution

**John Akech — OpenStack Infrastructure and Terraform Automation**

The contribution covered the preparation of the Azure-hosted OpenStack environment, verification of nested virtualization, DevStack installation and service validation, Ubuntu image registration, development of the Terraform infrastructure configuration, and provisioning of the network, router, security group, SSH key pair, three virtual machines, and Floating IP.

Additional activities included diagnosing infrastructure and networking issues, validating virtual machine initialization and connectivity, preparing the infrastructure documentation, and committing the Terraform configuration to the team's GitHub repository.

The implementation was committed to branch `feature/openstack-iac` with commit reference `bd1707b`.

---

**Group 3 — Enterprise Cloud Migration**  
**Carnegie Mellon University Africa**  
**04-646A Cloud Computing Systems | Fall 2026**
