# Horizon verification — 16 November 2026

**Verifier:** Denzel Mboya (planning/integration). **Status:** Seven original Horizon screenshots are uploaded. Additional Terraform validation/state screenshots are prepared for upload; keep this pull request open until checked.

This evidence records **visible OpenStack Horizon resources**, not proof of Terraform's provisioning commands or reproducibility.

| Screenshot filename | Verified observation | Caveat |
|---|---|---|
| `01-instances-shutoff.png` | john (10.30.0.137), denzel (10.30.0.45), keza (10.30.0.238); Ubuntu 24.04, m1.medium, group3-k8s-key | **All 3 were Shutoff / Shut Down** in this screenshot; must re-check after agreed startup |
| `02-network-overview.png` | group3-k8s-network, Active, Admin State UP, private (not external) | Does not prove Terraform created it |
| `03-subnet.png` | group3-k8s-subnet, 10.30.0.0/24, IPv4, gateway 10.30.0.1 | Matches Terraform |
| `04-router.png` | group3-k8s-router, Active, UP, external network public | Does not prove end-to-end connectivity |
| `05-security-groups.png` | group3-k8s-security exists | See rule details next |
| `06-security-group-rules.png` | Outbound IPv4/IPv6 unrestricted; inbound ICMP, TCP (all ports), UDP (all ports) from 10.30.0.0/24; SSH/22 from 172.24.4.0/24 | **Needs least-privilege review**, including NodePort source restrictions |
| `07-floating-ip.png` | 172.24.4.107, public pool, Active, associated with john / 10.30.0.137 | External OpenStack floating IP is not the Azure public IP |

## Remaining actions
1. **John Akech**: share sanitized original Terraform execution evidence (`validate`, `plan`, original `apply` record if available), `terraform state list`, and OpenStack SSH/connection test outputs. Do not re-run `apply` or `destroy` merely for screenshots, and never commit credentials, private keys, or Terraform state.
2. **John Akech + Uwimbabazi Keza**: restrict broad internal rules where possible, keep the required K8s control-plane/CNI/node traffic functional, and constrain later NodePorts to the DevStack host as required by the rubric. Apply changes through Terraform, not manual Horizon edits.
3. **Team**: start VMs only after coordinating cost-saving shutdown decisions, then verify 3 Active instances. Uwimbabazi Keza separately verifies 3 Kubernetes nodes Ready and a NetworkPolicy-capable CNI.
4. **John Akech**: submit the detailed updated infrastructure README through a reviewed PR.
5. **Denzel Mboya**: Horizon screenshots 01–07 uploaded. Upload the prepared `08-terraform-validation.png` and `09-terraform-state-list.png` here. Terraform state listing showed **17 entries: 15 managed resources plus 2 data source lookups**. The read-only `terraform plan -no-color -lock=false` attempted under the `denzel` account failed for missing OpenStack API auth; John Akech should run the plan from an authorized session. Do not represent the failed plan as a validation pass.

## Handling
These screenshots contain dashboard configuration metadata, but no plaintext passwords or private SSH keys. Keep the repository private and re-check for secrets before adding further evidence.
