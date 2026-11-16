# Group 3 - OpenStack Infrastructure (Phase 1)

## Overview

This directory contains Terraform configuration for our Cloud Computing
Enterprise Cloud Migration project.

We deployed OpenStack DevStack 2026.2 on an Ubuntu 24.04 Azure VM and
used Terraform to provision the infrastructure for a three-node
Kubernetes cluster.

## Architecture

Azure VM: group3-devstack
- Azure public IP: 102.133.163.20
- Azure private IP: 172.16.0.4
- Resources: 16 vCPUs, 64 GiB RAM, 256 GiB storage

OpenStack:
- Private network: group3-k8s-network
- Subnet: 10.30.0.0/24
- Gateway: 10.30.0.1
- Router: group3-k8s-router
- External network: public (172.24.4.0/24)
- Security group: group3-k8s-security
- SSH key pair: group3-k8s-key
- OS image: ubuntu-24.04
- VM flavor: m1.medium

## Kubernetes VM Infrastructure

| VM | Intended role | Private IP |
|---|---|---|
| john | Control plane | 10.30.0.137 |
| denzel | Worker | 10.30.0.45 |
| keza | Worker | 10.30.0.238 |

Each VM has 2 vCPUs, 4 GiB RAM, and 40 GiB disk.

Floating IP: 172.24.4.107, associated with john.

Note: This Floating IP belongs to the internal OpenStack external
network. It is not directly accessible from the public internet.

## Terraform Files

- providers.tf: OpenStack provider configuration
- network.tf: Network, subnet, router, and router interface
- security.tf: Security group and network access rules
- keypair.tf: OpenStack SSH public key registration
- compute.tf: Three Ubuntu virtual machines
- floating-ip.tf: Floating IP allocation and association
- group3-k8s.pub: Public SSH key only

## Tools

- Ubuntu 24.04 LTS
- OpenStack DevStack 2026.2
- Terraform 1.17.2
- OpenStack Terraform provider 3.4.0
- KVM / QEMU
- OpenStack Neutron with OVN networking

## Deployment Workflow

Terraform was executed on the Azure host as the stack user.

The OpenStack authentication environment was loaded using:

    source /opt/stack/devstack/openrc admin admin

Terraform commands used:

    terraform init
    terraform fmt
    terraform validate
    terraform plan
    terraform apply

After deployment, we verified that a subsequent Terraform plan
reported no changes.

IMPORTANT: The Terraform state is stored locally on the Azure host
and is deliberately excluded from GitHub. Do not run terraform apply
from a fresh clone against the existing OpenStack environment without
first coordinating state management or importing existing resources.

## Verification Results

- All three OpenStack instances reached ACTIVE status.
- Ubuntu booted and cloud-init completed on all three VMs.
- SSH authentication succeeded for all three VMs.
- The control plane could ping both workers with 0% packet loss.
- DNS resolution succeeded on all three VMs.
- HTTPS requests to Ubuntu's package repository returned HTTP 200.
- Terraform reported no configuration drift in the final plan.

## Access and Security

Horizon is accessed through an SSH tunnel instead of exposing the
administrator dashboard directly to the public internet.

SSH private keys, OpenStack passwords, DevStack local.conf, Terraform
state files, and other secrets must never be committed to GitHub.

The private SSH key used to access the Kubernetes VMs is stored
separately on the Azure host.

## Current Scope

Phase 1 infrastructure provisioning is deployed and tested.

Kubernetes installation and cluster validation belong to Phase 2.
The migration strategy, risk assessment, and rollback documentation
are separate Phase 1 deliverables.
