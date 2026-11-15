# Milestone 1 — Migration Strategy, Risks and Rollback Plan

**Course:** 04-646A Cloud Computing Systems (Fall 2026)  
**Team:** Group 3 · **Due:** 16 November 2026  
**Planning:** Denzel · **OpenStack:** Aroma · **Kubernetes:** Keza

*This is the team’s planning document, not proof of a completed deployment. Flash Tans and MongoDB are proposed choices until the team confirms them.*

## 1. Migration strategy

**Our approach: Replatform the application and refactor its database.** The coursework assumes a legacy monolithic web application with a replicated MySQL database. We propose reusing **Flash Tans**, as recommended by the assignment, and moving it to **Kubernetes running on our self-managed OpenStack cloud**. We propose **MongoDB** for the new NoSQL database (Cassandra is also permitted).

**Why Kubernetes and OpenStack?** OpenStack gives us control of the virtual machines and networks. Terraform or Heat makes infrastructure repeatable instead of manually creating it in Horizon. Kubernetes provides a platform for health checks, self-healing and later autoscaling. The trade-off is that our team must manage the cluster’s security and reliability ourselves.

**Phase 1 — Infrastructure (Aroma).** Use Terraform/Heat to create all required networks and subnets, a router, least-privilege security groups, **three VMs named after team members**, and a Floating IP. Save the template and the successful deployment output. The rubric requires infrastructure creation through code, not manual Horizon operations.

**Phase 2 — Kubernetes (Keza).** Set up **one control plane and two worker nodes** with kubeadm (or an equivalent tool), configure kubectl, and install **Calico or Cilium** to enforce NetworkPolicy. The pod CIDR must not overlap with OpenStack subnets. Verify that `kubectl get nodes -o wide` shows all **three nodes as Ready**.

**Later phases — Application and data.** Preserve the working MySQL version before migration. Add **three team-number-labelled items through the legacy application's UI**; record the product screenshots, SQL query evidence and source table counts. Create a repeatable extraction/transformation/loading script from MySQL into a **three-member MongoDB replica set** running on Kubernetes (StatefulSet, headless Service and persistent volumes). Refactor application queries/data models, use a versioned Docker image, and compare source and destination record counts before cutover.

**Later phases — Public access.** Route the two TA-provided hostnames through the Azure VM to Kubernetes using a maintained ingress/Gateway implementation; keep Horizon behind its SSH tunnel. Obtain Let's Encrypt certificates using **staging before production**, then enable HTTPS redirects. Monitoring, backups, image scanning and autoscaling follow in Phase 5.

**Target request path:** Internet → Azure VM public IP → HTTP/HTTPS forwarding → OpenStack Floating IP → Kubernetes ingress → application Service/pods → NoSQL replica set.

## 2. Risk assessment — five migration-specific risks

| Risk | Impact | Mitigation |
|---|---|---|
| **OpenStack VM capacity or IaC provisioning failure** | The three VMs cannot launch, delaying Kubernetes | Check available vCPUs, memory, disk, quotas and Ubuntu image; validate Terraform/Heat before deployment; investigate failed Nova instances before retrying |
| **Kubernetes networking/CIDR or firewall errors** | Nodes stay NotReady, pods cannot communicate, or ports are overexposed | Compare OpenStack subnets with the pod CIDR; use Calico/Cilium; restrict security-group rules; verify node and CNI health |
| **Incorrect MySQL-to-NoSQL transformation** | Products or other records are lost or changed | Back up MySQL; capture the three UI-created items and table counts; reconcile migrated document counts and sampled records; block cutover if counts mismatch |
| **DNS, forwarding or TLS certificate failure** | Public app or Grafana becomes unavailable | Confirm static Azure IP with TA; test DNS and ports 80/443; preserve known-good proxy configs; use Let's Encrypt staging first and avoid repeated production requests |
| **Credentials exposed or conflicting team changes** | Unauthorized access, broken configuration or downtime | Use separate accounts, Git branches and peer reviews; keep credentials out of Git; restrict SSH and Horizon; coordinate major server changes and maintain recoverable configurations |

## 3. Rollback and recovery plan

**A. OpenStack / IaC failure — Aroma**
1. Stop further applies; save error logs and check `openstack server list`, networks, router, quotas and DevStack service health.
2. Identify only the resources belonging to the failed Terraform/Heat stack. **Do not delete DevStack, shared networks or working VMs.**
3. Revert to the last working reviewed template; inspect the Terraform plan/Heat changes before redeploying. Remove partial stack-owned resources only if approved and necessary.
4. Redeploy and confirm all three VMs, required networks, router, security groups and Floating IP.

**B. Kubernetes failure — Keza**
1. Capture `kubectl get nodes -o wide`, `kubectl get pods -A`, node events and kubelet/CNI logs.
2. Check pod CIDR, routes, firewall ports and runtime services. Repair the affected node/CNI first.
3. Rejoin a failed worker if needed. Reset/rebuild the control plane only with team approval and preserved backups.
4. Confirm all three nodes return to **Ready**.

**C. Database migration failure — later Phase 3**
1. Keep MySQL running with a verified backup, pre-migration counts and the three baseline product records.
2. If extraction/loading or reconciliation fails, **do not switch the application to NoSQL**; fix the script and rerun safely, then compare counts and data.
3. If failure occurs after cutover, pause writes, identify any new NoSQL-only records and reconcile them before routing traffic back to the legacy MySQL application.
4. Restore from backup only when required and verify records and app operations before reopening service.

**D. Public access / TLS failure — later Phase 4**
1. Save the last working Apache/HAProxy configuration and TLS resources.
2. Check DNS, forwarding, ingress and certificate status. Restore the last working host proxy configuration; validate syntax before reloading.
3. If needed, display a maintenance page **without exposing Horizon**. Retest Let's Encrypt using staging first, then production cautiously.
4. Verify both hostnames are accessible over HTTPS and HTTP redirects correctly.

## 4. Milestone 1 acceptance gates

| Owner | Required proof |
|---|---|
| **Denzel** | Written strategy covering **both** platform and database; five risks with impacts/mitigations; rollback for OpenStack, database and public access |
| **Aroma** | Working Terraform/Heat template; networks/subnets/router; security groups; 3 member-named VMs; Floating IP; deployment logs |
| **Keza** | kubeadm/equivalent procedure; three `Ready` nodes; working NetworkPolicy-capable CNI; nonoverlapping network CIDRs |

See [the evidence checklist](evidence_checklist.md) and [rubric mapping](rubric_traceability.md) for the detailed verification items.

**To confirm before final submission:** actual Terraform/Heat choice, exact OpenStack/CNI network settings, application/NoSQL choice, TA-assigned team number, and real deployment screenshots. The Azure public IP must be **static and submitted to the TA by 18 November 2026**.

**Sources:** *Fall26_04-646A_Final_Exam_Project-1.pdf* (Phases 1–5, checkpoints and deliverables); *Final Exam Project 2026.pdf* (detailed planning, IaC and Kubernetes rubric).
