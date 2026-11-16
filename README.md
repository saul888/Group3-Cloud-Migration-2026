# Group 3 — Enterprise Cloud Migration (04-646A, Fall 2026)

**Course:** CMU 04-646A Cloud Computing Systems · **Repository:** Private team workspace

## Project goal
Migrate a web application from a legacy MySQL setup to a Kubernetes-based deployment on self-managed OpenStack, ultimately with a highly available NoSQL database, HTTPS, monitoring, and security controls.

**Milestone 1 — Monday, 16 November 2026:** Complete Phase 1 (migration strategy + reproducible OpenStack infrastructure as code) and Phase 2 (three-node Kubernetes cluster, NetworkPolicy-capable CNI, three Ready nodes).

## Team ownership
| Member | Area | Working branch |
|---|---|---|
| John | OpenStack, Terraform/Heat, networking, router, security groups, 3 VMs, Floating IP | `feature/openstack-iac` |
| Keza | Kubernetes control plane + two workers, Calico/Cilium, cluster validation | `feature/kubernetes-cluster` |
| Denzel | Strategy, risks, rollback, GitHub integration, documentation, evidence | `docs/milestone1-planning` |

Every member must make their own attributable commits and participate in a reviewed pull request; each must understand the full deployment for the final presentation.

**Milestone 1 status (16 Nov):** Planning, Terraform, security hardening, Kubernetes configuration and screenshot evidence have been merged. See [the final submission audit](docs/milestone1_submission_audit.md) for remaining checks and verification caveats.

## Repository layout
- [`docs/`](docs/) — milestone strategy, risk assessment, rollback, team coordination and final submission audit
- [`infrastructure/`](infrastructure/) — John's OpenStack templates and configuration
- [`kubernetes/`](kubernetes/) — Keza's installation scripts and configuration
- [`evidence/`](evidence/) — sanitized screenshots and command outputs
- [`application/`](application/) — future-phase application and database migration code

**Never commit:** admin passwords, OpenStack application credentials, private SSH keys, Terraform state or populated `.tfvars`, kubeconfig credentials, personal access tokens, or Kubernetes Secrets containing real values.

## Milestone dates
- **16 Nov:** Milestone 1 — Phases 1–2
- **18 Nov:** Static Azure VM public IP sent to TA
- **23 Nov:** Milestone 2 — Phases 3–4
- **30 Nov:** Milestone 3 — Phase 5
- **6 Dec:** Final submission (before 11:59 PM)
- **7 Dec:** Final presentation

Source of requirements: `Fall26_04-646A_Final_Exam_Project-1.pdf` (provided assignment). Consult the official PDF for exact grading requirements.
