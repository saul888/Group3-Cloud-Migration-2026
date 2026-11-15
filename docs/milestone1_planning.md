# Milestone 1 — Our Plan and What We Will Do if Things Go Wrong

**Group 3 | Due: 16 November 2026**  
**Denzel:** Planning · **Aroma:** OpenStack · **Keza:** Kubernetes

*This is our plan. It does not mean the work is already finished.*

## 1. Our plan

We want to move a shopping website to a new cloud system. We plan to use **Flash Tans**, but our team still needs to confirm this.

We will make **two changes**:

1. **Move the website.** **OpenStack** will create three virtual computers (VMs). **Kubernetes** will help run and manage the website on them. This should make it easier to keep the website working and handle more users.
2. **Change the database.** Later, we will move from **MySQL**, which stores information in tables, to **MongoDB**, which stores it in documents. We must change the website's code to use the new database. MongoDB is our proposed choice; the assignment also allows Cassandra.

We chose this plan because it gives us more control and lets us build the same system again. The downside is that **our team must manage and protect it ourselves**.

### Who will do what for Milestone 1?

**Aroma — OpenStack:** Use **Terraform or Heat** (code that builds cloud resources) to create networks, subnets, a router, security groups (firewall rules), **three VMs named after team members**, and a Floating IP. Show that the code created them, not manual steps in Horizon.

**Keza — Kubernetes:** Use **kubeadm** or a similar tool to set up **one main control-plane node and two worker nodes**. Install **Calico or Cilium** for network safety rules (NetworkPolicy). Make sure the Kubernetes pod network does not overlap the OpenStack networks. Show that `kubectl get nodes` reports **three Ready nodes**.

**Denzel — Planning:** Write the migration plan, list risks, prepare the rollback plan, and check the team's evidence.

### What will happen in later milestones?

First, we will keep a backup of MySQL. We will add **three items through the old website**, each with our team number, price, description and stock. We will take screenshots and count the records. Then a script will move the data into **three linked MongoDB database members** on Kubernetes (using a StatefulSet and persistent storage). We will check that nothing is missing before switching over.

Later, the website and Grafana will use two public HTTPS names. We will keep Horizon private and test **Let's Encrypt staging certificates before production certificates**.

## 2. Five things that could go wrong

| Problem | What could happen? | How we will prevent it |
|---|---|---|
| **1. VMs do not start** | Kubernetes cannot be installed. | Aroma checks memory, storage, CPU, VM limits and the Ubuntu image before running Terraform/Heat again. |
| **2. Network settings are wrong** | Kubernetes nodes or pods cannot talk to each other. | Check IP address ranges, firewall rules and Calico/Cilium; make sure networks do not overlap. |
| **3. Data goes missing** | Products may disappear when we change databases. | Save a MySQL backup, compare record counts and check the three team items. Do not switch if data is missing. |
| **4. HTTPS or the public website fails** | People cannot open the website safely. | Check DNS, the public IP, forwarding and certificates; save old settings and test certificates in staging first. |
| **5. Passwords leak or changes clash** | The system could be hacked or stop working. | Use separate accounts, keep passwords out of GitHub, review changes and save working copies. |

## 3. Our backup plan (rollback)

**Rollback means going back to the last setup that worked.**

**If OpenStack fails (Aroma):**
1. Stop the setup and read the errors. Check the VMs and networks.
2. Go back to the last working Terraform/Heat files. Only fix or remove resources from our failed setup. **Do not delete DevStack or shared resources.**
3. Try again. Check that all three VMs, networks, router, security groups and Floating IP work.

**If Kubernetes fails (Keza):**
1. Check `kubectl get nodes`, network settings and error messages.
2. Fix the broken node or network. Rejoin a worker if needed; do not rebuild everything without team approval.
3. Check that all three nodes show **Ready**.

**If the database move fails (later):**
1. **Do not switch** to MongoDB if records are missing.
2. Keep the old MySQL website and its backup. Fix the moving script and check the record counts again.
3. If we already switched, pause new changes and save any new MongoDB records **before** returning to MySQL. Test the website before reopening it.

**If public access or HTTPS fails (later):**
1. Check the website names (DNS), forwarding and certificates.
2. Restore the last working Apache/HAProxy settings and test them before restarting.
3. Use a maintenance page if needed. **Do not expose Horizon publicly.**
4. Test Let's Encrypt in staging first, then confirm both HTTPS website names work.

## 4. What we must show for Milestone 1

- **Denzel:** This plan, five risks with solutions, and rollback steps for OpenStack, the database and public access.
- **Aroma:** Terraform/Heat code and proof of working networks, router, security groups, three named VMs and Floating IP.
- **Keza:** Three **Ready** Kubernetes nodes, working Calico/Cilium and network ranges that do not overlap.

We will save **real screenshots and command results** in GitHub. We still need to confirm the app, database and final network settings. The **static Azure public IP must reach the TA by 18 November 2026**.

**Sources:** *Fall26_04-646A_Final_Exam_Project-1.pdf* and *Final Exam Project 2026.pdf*.
