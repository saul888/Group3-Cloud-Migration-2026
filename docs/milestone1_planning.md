# Milestone 1 — Our Plan, Risks, and Backup Plan

**Course:** Cloud Computing (04-646A) · **Group 3**  
**Due:** 16 November 2026  
**Denzel:** Planning · **Aroma:** OpenStack · **Keza:** Kubernetes

*This document explains what we plan to do. It does not mean everything has already been built.*

## 1. Our migration plan

**Our goal:** Move a shopping website from an older setup to a new cloud setup. We plan to use **Flash Tans**, as the assignment recommends, but the team still needs to confirm this.

We are making **two big changes**:

1. **Change where the website runs.** Aroma will use **OpenStack** to create three virtual machines (VMs). A VM is a computer created inside another computer. Keza will use **Kubernetes** to manage the website on those machines.
2. **Change how the website stores data.** Later, we plan to move from **MySQL** (a database with tables) to **MongoDB** (a NoSQL database that stores documents). We must also change the website's code so it can use the new database. MongoDB is our proposed choice; Cassandra is also allowed.

**Why do this?** OpenStack lets us control our computers and network. **Terraform or Heat** lets us create them using one reusable set of instructions. Kubernetes helps keep the website running and can support more users. MongoDB meets the assignment's requirement to move to NoSQL. Our team will be responsible for keeping the new system safe and working.

### What we need for Milestone 1

**Aroma — OpenStack**
- Use Terraform or Heat to create the networks, subnets, router, security groups, **three VMs named after team members**, and one Floating IP (an IP address used to reach the system).
- Allow only the network connections we need.
- Show that the setup was created **by code**, not by clicking to create resources in Horizon.

**Keza — Kubernetes**
- Set up **one control plane** (the main node) and **two worker nodes**.
- Use `kubeadm` or an equivalent tool, and set up `kubectl` to check the cluster.
- Install **Calico or Cilium** so network safety rules (NetworkPolicy) can work. The pod network must not overlap the OpenStack networks.
- Run `kubectl get nodes` and show that **all three nodes say Ready**.

### What comes later (not part of Milestone 1)

For the database move, we will first keep the old MySQL version and make a backup. We must add **three items through the website**, each with our team number, a price, description, and stock amount. We will save screenshots and count the old records. Then a script will copy and change the data into a **three-member MongoDB replica set** using Kubernetes storage. We will check that no records are missing before switching the website over.

Later, we will also make the website and Grafana available through two team web addresses using HTTPS. We will test Let's Encrypt certificates in **staging** before using real production certificates. Horizon will stay protected behind an SSH tunnel.

## 2. Five risks and how we will prevent them

| What could go wrong? | Why is it a problem? | What will we do? |
|---|---|---|
| **1. The three VMs fail to start.** | Keza cannot install Kubernetes. | Aroma checks CPU, RAM, storage, VM limits and the Ubuntu image; fixes any errors before trying again. |
| **2. Kubernetes nodes cannot connect.** | The website may not work. | Keza checks network addresses and Calico/Cilium; Aroma checks firewall rules; we make sure the networks do not overlap. |
| **3. Data is lost when moving from MySQL.** | Products or other records may disappear. | Keep a MySQL backup, count records before and after, check the three team items, and do not switch until the numbers match. |
| **4. The website or HTTPS stops working.** | People cannot open the website safely. | Check the public IP, DNS, ports and forwarding; save working settings; test Let's Encrypt staging first. |
| **5. A password leaks or someone breaks the shared setup.** | Others could get access, or the project may stop working. | Keep passwords out of GitHub, use separate accounts, review changes and save working configurations. |

## 3. Our backup plan if something fails

A **rollback** means returning to the last setup that worked.

**A. If OpenStack fails (Aroma):**
1. Stop making changes. Read the error messages and check the VMs and networks.
2. Use the last working Terraform/Heat files. Only fix or remove resources that belong to our failed setup; **do not delete the shared DevStack installation**.
3. Run the setup again and check the three VMs, router, security groups and Floating IP.

**B. If Kubernetes fails (Keza):**
1. Check the node status using `kubectl get nodes` and look at network and node errors.
2. Fix the broken node or network. Rejoin a worker if needed; do not rebuild the whole cluster without checking with the team.
3. Confirm that all three nodes say **Ready**.

**C. If the database move fails (later phase):**
1. **Do not switch** the website to MongoDB if data is missing.
2. Keep the original MySQL website and backup. Fix the copying script and compare record counts again.
3. If the website has already switched, pause new changes and save any new MongoDB data before moving back to MySQL.
4. Check the products and records before opening the website again.

**D. If public access or HTTPS fails (later phase):**
1. Check DNS, certificates and traffic forwarding.
2. Put back the last working Apache/HAProxy settings and test them before restarting those services.
3. If needed, show a temporary maintenance page; **do not make Horizon public**.
4. Test certificates with Let's Encrypt staging first, then check that both web addresses work over HTTPS.

## 4. How we will know Milestone 1 is finished

- **Denzel:** A clear migration plan, five risks with solutions, and steps for returning to a working setup.
- **Aroma:** Proof that Terraform/Heat created the networks, router, security groups, three named VMs and Floating IP.
- **Keza:** Proof that Kubernetes has **three Ready nodes**, working Calico/Cilium networking, and no overlapping network addresses.

We will keep the real screenshots and command results in GitHub. We still need to confirm our app/database choices and the exact network settings with the team. The **static Azure public IP** must be sent to the TA by **18 November 2026**.

**Based on:** *Fall26_04-646A_Final_Exam_Project-1.pdf* and *Final Exam Project 2026.pdf*.
