# Group 3 — Enterprise Cloud Migration (04-646A, Fall 2026)

**Course:** CMU 04-646A Cloud Computing Systems · **Repository:** Private team workspace

## Project goal
Migrate a web application from a legacy MySQL setup to a Kubernetes-based deployment on self-managed OpenStack, ultimately with a highly available NoSQL database, HTTPS, monitoring, and security controls.

**Milestone 1 — Monday, 16 November 2026:** Complete Phase 1 (migration strategy + reproducible OpenStack infrastructure as code) and Phase 2 (three-node Kubernetes cluster, NetworkPolicy-capable CNI, three Ready nodes).

## Team ownership
| Member | Actual Milestone 1 responsibility | Evidence |
|---|---|---|
| John Akech | OpenStack, Terraform, networking, security groups, 3 VMs, Floating IP | [`infrastructure/terraform/`](infrastructure/terraform/), [PR #6](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/6) |
| Uwimbabazi Keza | kubeadm control plane and workers, Calico VXLAN, cluster validation | [`kubernetes/`](kubernetes/), [PR #5](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/5) |
| Denzel Mboya | Migration strategy, risks, rollback, GitHub integration, documentation and evidence | [`docs/`](docs/), [PR #1](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/1) |

All three members have attributable GitHub commits. The course also requires teammate-reviewed PRs; outstanding review records are flagged in the [submission checklist](docs/evidence_checklist.md). Every member must understand the deployment for the final presentation.

**Milestone 1 status (16 Nov):** Planning, Terraform/security hardening, Kubernetes configuration and screenshot evidence are committed. Follow the [submission guide](docs/milestone1_submission_guide.md) and [rubric audit](docs/milestone1_submission_audit.md) for unresolved runtime/review/submission checks. **A GitHub merge is not a Canvas submission.**

## Repository layout
- [`docs/`](docs/) — milestone strategy, risk assessment, rollback, team coordination and final submission audit
- [`infrastructure/`](infrastructure/) — John Akech's OpenStack templates and configuration
- [`kubernetes/`](kubernetes/) — Uwimbabazi Keza's installation scripts and configuration
- [`evidence/`](evidence/) — sanitized screenshots and command outputs
- [`application/`](application/) — future-phase application and database migration code

**Never commit:** admin passwords, OpenStack application credentials, private SSH keys, Terraform state or populated `.tfvars`, kubeconfig credentials, personal access tokens, or Kubernetes Secrets containing real values.

## Milestone dates
- **16 Nov:** Milestone 1 — Phases 1–2
- **18 Nov:** Deadline to confirm static Azure VM public IP and send it to TA
- **23 Nov:** Milestone 2 — Phases 3–4
- **30 Nov:** Milestone 3 — Phase 5
- **6 Dec:** Final submission (before 11:59 PM)
- **7 Dec:** Final presentation

Source of requirements: `Fall26_04-646A_Final_Exam_Project-1.pdf` (provided assignment). Consult the official PDF for exact grading requirements.
