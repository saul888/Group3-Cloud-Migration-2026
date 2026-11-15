# Milestone 1 — Seven Things We Are Doing

**Group 3 | Due: 16 November 2026**  
**Denzel:** Planning · **Aroma:** OpenStack · **Keza:** Kubernetes

*This is our plan. We will only mark a task complete when we have checked the real results.*

## 1. Plan the move — Denzel
We will move our **application** from an older setup to **Kubernetes on OpenStack**. OpenStack lets us create and control virtual computers. Kubernetes helps run the application and keep it working.

In a later phase, we will also change the database from **MySQL to NoSQL** (MongoDB or Cassandra). This means changing how the application saves and reads information, not just moving the same code. We chose this approach because it gives us a system we can build again using code, but our team must also manage it.

## 2. List five risks and solutions — Denzel

| What could go wrong? | What might happen? | What will we do? |
|---|---|---|
| The virtual computers do not start | Keza cannot install Kubernetes | Check CPU, memory, storage, VM limits and the Ubuntu image before trying again |
| Network settings are wrong | Kubernetes nodes cannot communicate | Check IP ranges, firewall rules and network connections |
| Data is lost when changing databases | Records may go missing | Back up MySQL, compare record counts and check the three team items before switching |
| Public access or security certificates fail | People cannot reach the application safely | Check DNS, ports and forwarding; save working settings and test certificates in staging first |
| Passwords leak or team changes clash | The system may become unsafe or stop working | Keep passwords out of GitHub, use separate accounts and review changes |

## 3. Prepare a backup plan if something fails — Denzel
A **rollback** means going back to a working setup.

- **OpenStack failure:** Stop, read the error, check the failed resources, restore the last good Terraform/Heat files, and try again. Do not delete shared DevStack resources.
- **Kubernetes failure:** Check which node or network is broken, fix it or rejoin the worker, then check that all three nodes say **Ready**.
- **Database move fails (later phase):** Keep a MySQL backup. If records do not match, do not switch to NoSQL. If we already switched, pause new changes, save new records and safely return to the old system.
- **Public access fails (later phase):** Check DNS and certificates, restore the last working Apache/HAProxy settings, and test again. Keep Horizon private and test Let's Encrypt certificates in **staging** before production.

## 4. Create the OpenStack network using code — Aroma
Use **Terraform or Heat** to create the networks, subnets, router and security groups (firewall rules). Only the connections we need should be allowed. Show that the code created these resources, not manual steps in Horizon.

## 5. Create three virtual computers and a Floating IP — Aroma
Use the same Terraform/Heat setup to create **three VMs named after team members** and a **Floating IP** for access. Show the successful deployment and that the VMs are working.

## 6. Set up Kubernetes — Keza
Use **kubeadm** or a similar tool to create **one control-plane node and two worker nodes**. Set up `kubectl` so we can check the cluster.

## 7. Check Kubernetes networking and health — Keza
Install **Calico or Cilium** so network safety rules (**NetworkPolicy**) can work. Make sure the Kubernetes pod network does **not overlap** OpenStack network addresses. Run `kubectl get nodes` and show **all three nodes as Ready**.

**What we will submit for checking:** Denzel's plan, risks and rollback steps; Aroma's Terraform/Heat files and real OpenStack results; Keza's Kubernetes setup files and real `Ready` results. We will keep the evidence in GitHub.

**Based on:** *Fall26_04-646A_Final_Exam_Project-1.pdf* and *Final Exam Project 2026.pdf*.
