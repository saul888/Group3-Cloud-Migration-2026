# Group 3 — Enterprise Cloud Migration (04-646A, Fall 2026)

**Course:** CMU 04-646A Cloud Computing Systems · **Repository:** Private team workspace

## Project goal
Migrate a web application from a legacy MySQL setup to a Kubernetes-based deployment on self-managed OpenStack, ultimately with a highly available NoSQL database, HTTPS, monitoring, and security controls.

**Milestone 1 — Monday, 16 November 2026:** Complete Phase 1 (migration strategy + reproducible OpenStack infrastructure as code) and Phase 2 (three-node Kubernetes cluster, NetworkPolicy-capable CNI, three Ready nodes).

## Team ownership
| Member | Area | Working branch |
|---|---|---|
| Aroma | OpenStack, Terraform/Heat, networking, router, security groups, 3 VMs, Floating IP | `feature/openstack-iac` |
| Keza | Kubernetes control plane + two workers, Calico/Cilium, cluster validation | `feature/kubernetes-cluster` |
| Denzel | Strategy, risks, rollback, GitHub integration, documentation, evidence | `docs/milestone1-planning` |

Every member must make their own attributable commits and participate in a reviewed pull request; each must understand the full deployment for the final presentation.

## Repository layout
- [`docs/`](docs/) — milestone strategy, risk assessment, rollback and team coordination (pending review on `docs/milestone1-planning`)
- [`infrastructure/`](infrastructure/) — Aroma's OpenStack templates and configuration
- [`kubernetes/`](kubernetes/) — Keza's installation scripts and configuration
- [`evidence/`](evidence/) — sanitized screenshots and command outputs
- [`application/`](application/) — future-phase application and database migration code

## What has and has not been verified
- Denzel successfully accessed Ubuntu on the shared Azure VM, the Horizon dashboard, and observed 20 DevStack units `active (running)`.
- During the 15 November check, the OpenStack *Project* and *Admin* instance listings had no items, and the project overview displayed zero routers and Floating IPs.
- A reproducible Terraform/Heat deployment and a healthy three-node Kubernetes cluster have **not yet been evidenced**. Do not present this repository as proof those tasks are complete.

## Integration workflow
1. Aroma commits IaC on his branch, runs and documents a successful apply, shares VM access with Keza.
2. Keza commits install scripts/CNI settings on her branch, verifies `kubectl get nodes -o wide` shows three `Ready` nodes.
3. Denzel completes the planning docs and cross-checks evidence against the rubric.
4. Open pull requests to `main`; another team member reviews before merge.
5. Keep deployment proof, screenshots, and all contribution records.

**Never commit:** admin passwords, OpenStack application credentials, private SSH keys, Terraform state or populated `.tfvars`, kubeconfig credentials, personal access tokens, or Kubernetes Secrets containing real values.

## Milestone dates
- **16 Nov:** Milestone 1 — Phases 1–2
- **18 Nov:** Static Azure VM public IP sent to TA
- **23 Nov:** Milestone 2 — Phases 3–4
- **30 Nov:** Milestone 3 — Phase 5
- **6 Dec:** Final submission (before 11:59 PM)
- **7 Dec:** Final presentation

Source of requirements: `Fall26_04-646A_Final_Exam_Project-1.pdf` (provided assignment). Consult the official PDF for exact grading requirements.
