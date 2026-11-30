# Group 3 — Phase 5: Infrastructure Security, TCO, and Power Efficiency

**Course:** 04-646A Cloud Computing Systems, Fall 2026  
**Project:** Enterprise Cloud Migration (Flash Tans)  
**Prepared for:** Milestone 3 (November 30, 2026) and final report (December 6, 2026)  
**Scope:** Group 3's independently owned infrastructure-security, Kubernetes NetworkPolicy, cost/TCO, and PUE analysis. Includes the team's verified backup, restore, MongoDB monitoring, Grafana security and measured availability results. Original infrastructure-security, TCO and PUE analysis by John Akech; follow-up evidence integration by Denzel Mboya, with monitoring and backup implementation/tests by Uwimbabazi Keza.

## 1. Infrastructure context and architectural scope

The project implements an educational private-cloud migration using DevStack/OpenStack running inside the TA-recommended Azure **Standard_D8s_v5 Linux VM** in **South Africa North** (8 vCPUs, 32 GiB RAM). OpenStack hosts three nested virtual machines forming a Kubernetes cluster: `john` (control plane), `denzel` (worker), and `keza` (worker). The Flash Tans application runs in the `flashtans` namespace. MongoDB uses a three-member replica set (`rs0`) in the `flashtans-db` namespace. Public HTTPS access is provided through the Azure VM, with Apache/HAProxy forwarding to the OpenStack floating-IP and Kubernetes ingress path.

**Availability caveat:** Three nested OpenStack VMs are *not* three independent physical hosts. If the single Azure VM is deallocated, unavailable, or undergoing host-level recovery, the Kubernetes control plane, workers, and database can all become unavailable. Pod rescheduling and database replication help with certain software/pod/node failures but cannot eliminate this shared physical-host failure domain. The deployment demonstrates the required cloud technologies; it should not be described as fully infrastructure-level highly available.

## 2. Implemented infrastructure security

| Control | Implementation and purpose | Validation / evidence |
|---|---|---|
| Kubernetes Secrets | The application reads its MongoDB connection URI via a `secretKeyRef`; database credentials and the MongoDB replica-set keyfile are supplied through Kubernetes Secrets rather than embedded directly in application manifests. Secret contents are not disclosed in the report. | `evidence/milestone3/security/04-kubernetes-secrets-configured.png` |
| MongoDB NetworkPolicy | `mongodb-restricted-ingress` in `flashtans-db` restricts TCP/27017 ingress to: (a) MongoDB-labeled peers for replica-set operation; (b) application-labeled pods in namespace `flashtans`; (c) MongoDB backup-labeled pods in `flashtans-db`; and (d) MongoDB exporter-labeled pods in `flashtans-db`. This uses Calico's enforcement of Kubernetes NetworkPolicy. | Policy manifest: `infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml`; evidence files `01-mongodb-networkpolicy-enforced.png`, `02-authorized-mongodb-access.png`, `03-mongodb-replication-healthy.png` |
| OpenStack security groups | Kubernetes/internal service ports are scoped to the necessary internal networks and/or DevStack host. SSH access through the floating-IP path was narrowed to the DevStack-side source (`172.24.4.1/32`); database port 27017 is not exposed by a public ingress rule. Ingress NodePorts are restricted to the DevStack host path. | `05-openstack-security-group-rules.png`, `06-openstack-ssh-restricted.png` |
| Azure network security group | Internet-facing TCP/80 and TCP/443 stay accessible for the application, Grafana, and certificate validation; SSH TCP/22 is restricted to explicitly approved public `/32` addresses; other unsolicited inbound internet traffic is denied by the default rule. | `07-azure-nsg-inbound-rules.png` |
| Horizon dashboard | The Apache `/dashboard` location uses `Require local`. Direct external requests were denied (HTTP 403); administrative access was demonstrated through SSH local port forwarding, where Horizon responded with a login redirect. | `08-horizon-access-restricted.png` |

**Security validation outcome:** An unauthorized pod was blocked from the MongoDB listener while an authorized application-labeled pod was allowed. The MongoDB replica set retained one primary and two secondary members after policy enforcement. The externally served HTTPS application remained reachable. These checks support the security implementation without claiming that every possible attack path has been eliminated.

**Limits and coordination:** The backup and restore Job templates use `app.kubernetes.io/name=mongodb-backup` in `flashtans-db`, and successful recorded executions verify database access under the deployed policy. The exporter uses `app.kubernetes.io/name=mongodb-exporter`; the canonical NetworkPolicy permits that label, and subsequent recorded Prometheus/Grafana results confirm successful collection. This demonstrates authorized access, not exhaustive policy testing. MongoDB pods currently mount a Kubernetes service-account token by default; disabling automatic token mounting is a proposed future hardening change requiring team coordination because changing the StatefulSet may restart database pods. Grafana administrator authentication, a nondefault administrator password, disabled anonymous access and disabled sign-up were verified on 29 November (see Section 7). Avoid applying additional potentially disruptive changes before the final demonstration.

## 3. Total cost of ownership (TCO) comparison

### 3.1 Method and assumptions

This is a **simple hypothetical retail-price comparison**, as required by Phase 5, **not** the institution's actual invoice. Pricing inputs were retrieved from the Azure Retail Prices API and the MongoDB Atlas pricing calculator on **November 27, 2026**. Calculations assume **730 operating hours per month**, Linux on-demand compute, no reservations, no educational credits or contractual discounts, and USD before applicable taxes. Where the public rates or usage quantities have not been established, they are called out rather than fabricated. The selected Azure VM and disk reflect TA guidance for this academic lab.

The architecture comparison is between:

- **Self-managed:** the actual Azure D8s_v5 host with DevStack/OpenStack, three nested Kubernetes VMs, and the self-operated MongoDB replica set.
- **Managed alternative:** an AKS Standard-tier cluster with **two D4s_v5 workers** (8 vCPUs / 32 GiB combined), MongoDB Atlas **M10, three nodes**, 8-GB disk configuration, and managed backups enabled, all modeled in Azure South Africa North / Atlas Johannesburg. The proposed managed Kubernetes deployment uses an internet-facing endpoint.

Matching aggregate vCPU and RAM does **not** establish equivalent performance, storage capacity, high availability, or application throughput. AKS reserves resources for system components, and the managed Atlas database uses separate resources. A production design might require more than two AKS workers or a larger database tier.

### 3.2 Verified and modeled monthly subtotal

| Monthly component | Self-managed OpenStack | Managed AKS + Atlas | Basis |
|---|---:|---:|---|
| VM / worker compute | $370.84 | $370.84 | One D8s_v5 at $0.508/h vs two D4s_v5 at $0.254/h each, 730 h |
| AKS Standard management fee | — | $73.00 | $0.10/h × 730 h |
| MongoDB Atlas M10 incl. modeled backup | Self-managed, no managed DB fee | $81.18 | Atlas calculator total: three nodes, 8-GB disk, backup enabled; includes its 7% modeled network-cost setting |
| Azure Premium SSD OS disk(s) | $46.31 | $48.03 | Self-managed P15 LRS 256-GiB disk vs assumed 2 AKS P10 LRS 128-GiB OS disks at $24.013 each |
| Public static IPv4 | $3.65 | $3.65 assumed | Standard regional static IPv4 at $0.005/h × 730 h; one public IP assumed for AKS ingress |
| **Subtotal of priced components** | **$420.80** | **$576.70** | **Not a complete all-in TCO** |

The managed alternative's **priced-component subtotal is $155.90/month higher**, after including two modeled P10 OS disks, but before any applicable load-balancer charges and unpriced expenses of either deployment. This difference must **not** be interpreted as a complete TCO gap or as proof that one architecture is cheaper under equal service levels.

### 3.3 Known omissions and cost sensitivity

**Self-managed model:** A full ZRS Azure snapshot of the 256-GiB source OS disk is retained (`group3-devstack-pre-resize-20261117`). Its relevant regional snapshot meter was **$0.05 per billable GB-month**, but the *stored snapshot GB-month quantity is unknown*. As a sensitivity example only, 256 billable GB held for a full month would cost $12.80; it is **not** an actual charge estimate, and the snapshot was created partway through November. Other potentially chargeable items include data egress, storage used by scheduled database backups, monitoring data retention, and human operational time. The 30-GiB DevStack Cinder loopback pool is a file on the existing Azure root disk and is **not** a separately provisioned Azure managed disk.

**Managed model:** The hypothetical AKS design assumes two managed **P10 LRS (128-GiB) OS disks**, one for each four-vCPU worker. The verified South Africa North P10 LRS disk meter is **$24.013 per disk-month** (two disks = $48.026, displayed as **$48.03**). The separate **P10 LRS Disk Mount ($1.329/month)** meter is not included because this design does not assume shared disks with extra mounts. P10 is a modeled OS-disk choice based on AKS defaults, **not an observed AKS deployment**. A Standard Load Balancer and its chargeable rules/data processing may be required for ingress, plus applicable egress, monitoring, and other service usage. The Atlas calculator already includes a modeled 7% networking allowance in its displayed total; **do not add another 7% to Atlas**. Actual networking could vary with transfer volumes.

For an explicit model:

- `Self-managed monthly TCO = $420.80 + billed snapshot GB-months × $0.05 + additional backup/egress/monitoring + self-management labor`.
- `Managed monthly TCO = $576.70 + applicable load-balancer/egress/monitoring + managed-service operations labor`.

A full labor comparison would require stated assumptions about engineering hours and cost per hour; none were measured. The self-managed model requires the team to maintain OpenStack, the Kubernetes control plane and nodes, MongoDB, networking, security rules, patching, disaster recovery, backups and restores. Managed services shift some of those responsibilities to providers, but the team still owns application behavior, access configuration, data modeling, security policies, and incident response. Consequently, lower listed infrastructure spend does **not automatically** mean lower total ownership cost.

### 3.4 TCO interpretation

At the measured price points, the TA-recommended self-managed educational stack has a lower **known-component** monthly retail subtotal. It also concentrates the entire stack on one Azure host and places substantial operational responsibility on Group 3. The AKS-plus-Atlas model adds management fees and managed database costs, while removing some cluster- and database-administration workload and offering different platform-level support/SLA capabilities. The proper conclusion is conditional: the best architecture depends on required uptime, application load, comparable storage/performance, risk tolerance, and the value of engineering time, not on the displayed subtotal alone.

## 3.5 Illustrative TCO including DNS, certificates and labor (29 November follow-up)

The rubric requires these additional components. To make the comparison explicit without treating unmeasured prices or hours as facts, use the following scenario for both architectures. Let’s Encrypt charges no certificate issuance fee ([official FAQ](https://letsencrypt.org/docs/faq/)); certificate renewal and troubleshooting still consume staff time. Assume both use the same DNS/domain allocation of USD 2 per month (illustrative, not a quote or actual bill). Model engineering time at USD 30 per hour, with 8 hours/month for self-managed platform operations versus 3 hours/month for managed services. These hours and rate are deliberately hypothetical, not time records or local salary estimates; application work common to both is excluded.

| Monthly cost | Self-managed | Managed |
|---|---:|---:|
| Previously priced components | $420.80 | $576.70 |
| Let's Encrypt certificate issuance | $0.00 | $0.00 |
| DNS/domain allocation (assumption) | $2.00 | $2.00 |
| Platform staff time (assumption) | $240.00 | $90.00 |
| **Illustrative subtotal including labor** | **$662.80** | **$668.70** |

In this scenario, the self-managed subtotal is $5.90 lower. With the same DNS and certificate assumptions and before other unpriced items, the break-even labor saving is $155.90 / $30 = approximately 5.20 hours per month. A six-hour saving would instead favor managed services by $24.10/month. Snapshot, additional backup/storage, egress, load-balancer and monitoring charges remain conditional on usage and design and are not assumed to be zero. The numbers illustrate the decision sensitivity, not a measured all-in cost or equal-service-level comparison. The actual team does not have a verified DNS invoice or paid staff-time record.

## 4. Power Usage Effectiveness (PUE) and resource efficiency

**Power Usage Effectiveness (PUE)** measures data-center facility efficiency:

`PUE = total data-center energy / IT equipment energy`.

The numerator includes both IT energy and facility overhead such as cooling, power conversion and distribution. A PUE closer to 1.0 indicates less facility overhead per unit of IT energy, but it does not directly quantify application energy per transaction, carbon intensity, or software efficiency.

Both compared architectures ultimately run in public-cloud facilities. The OpenStack environment is a **logically self-managed private cloud on Azure**, not a separately powered, team-operated physical data center. Therefore we cannot assign it a different *measured facility PUE* based on Kubernetes node counts, VM CPU utilization, or the number of virtualization layers. Proper PUE measurement requires energy instrumentation at the data-center boundary and the IT-equipment boundary, which Group 3 does not control.

Microsoft publishes **FY2025 EMEA PUE = 1.16** for the eligible Microsoft-owned and controlled data centers covered by its sustainability reporting. This is context only; it is **not** a measurement for Group 3's VM, the Johannesburg Azure region specifically, or MongoDB Atlas. We must not present it as the application's achieved PUE.

From a resource-efficiency perspective, nesting Kubernetes inside OpenStack adds control-plane and hypervisor overhead and may reduce the fraction of the Azure host's compute capacity available to the application. Managed AKS and Atlas may increase automation and enable scale/placement decisions that improve utilization, but managed control planes, replicas, and network services also consume resources. Actual workload energy efficiency depends on utilization, idle capacity, workload intensity, fault tolerance, and provider operations; no comparative power draw was measured. A defensible future study would compare equivalent application transactions, allocated resources, and measured energy over the same workload, while reporting facility PUE separately.

**PUE conclusion:** We can analyze the expected efficiency trade-offs and cite a provider-level reference, but we cannot establish that either of these particular deployments has a lower physical PUE. The team should distinguish **facility PUE** from **software/resource utilization** and avoid fabricated energy claims.

## 5. Verified shared results, measured availability and report handoff

### 5.1 Backup and restore integration

Keza's daily backup CronJob runs at 02:00 UTC, with a 5 GiB persistent local PVC, retention of seven archives and SHA-256 sidecars. Scheduled backup evidence on 29 and 30 November and a manual backup on 30 November confirm access using the authorized MongoDB backup pod label. The corrected manual backup generated an accompanying verification manifest.

The 30 November corrected drill restored the application collections into the reserved scratch database `restore_drill`: 11 products, 0 customers, 0 orders; all three Team 3 products' names, prices and stock quantities matched the manifest; archive checksum passed and the restore tool reported zero failed documents. The normal Job was Complete; a deliberate expected-count mismatch (12 expected vs 11 restored) correctly failed verification and the Kubernetes Job was Failed. Both tests logged scratch collection cleanup. The restore command took 1 second for the small test dataset; the normal Job wall duration was 6 seconds. These are not general recovery-time objectives or proof of full production recovery. The manifest is read immediately after the dump, not an atomic snapshot under concurrent writes. Local backup storage is not off-site disaster recovery; no full production restore or concurrent-write consistency test was conducted.

Evidence: [scheduled backup log](../../evidence/milestone3/monitoring-backup/backup-scheduled.txt), [corrected test record and original log excerpts in PR #24](https://github.com/saul888/Group3-Cloud-Migration-2026/blob/523bf13cf30fddfec1a0b7e23ffacbf14e9027fd/kubernetes/evidence/milestone3/restore-verification-20261130.md). PRs #22 and #24 are merged into `main`; the corrected monitoring, backup and restore manifests and logs are now in the repository's integrated history.

### 5.2 MongoDB monitoring and alert verification

The MongoDB exporter was deployed with Keza's existing Secret and John's exporter NetworkPolicy allowance. Recorded Prometheus queries returned `mongodb_up = 1`, approximately 0.07166 query operations/s and the Grafana dashboard showed approximately 29 current connections and operation rates by type. These measurements describe database-wide activity at the recorded checks, not customer-only traffic or a sustained rate. Initial URI parsing errors preceded successful scrapes; do not claim error-free startup. Blackbox probes monitor HTTPS response and certificate expiry; the recorded certificate remaining lifetime was 83.6306 days at the earlier capture. Historical firing of `FlashTansAppUnreachable` was verified, not external notification delivery.

Evidence: [monitoring evidence index](../../evidence/milestone3/monitoring-backup/README.md), [MongoDB operation/connection panels](../../evidence/milestone3/monitoring-backup/grafana-mongodb-operations-connections.png), [alert firing query](../../evidence/milestone3/monitoring-backup/alert-firing-proof.json), [canonical exporter](../../kubernetes/monitoring/milestone3/mongodb-exporter.yaml).

### 5.3 Measured application availability (SLA discussion)

The recorded Prometheus queries used a 24-hour lookback ending 29 November 2026 at approximately 14:01:57 UTC (16:01:57 Rwanda time), with the Blackbox target `https://app.team3.group9.xyz` configured for 30-second probes. The nominal lookback began 28 November at approximately 14:01:57 UTC; this is the query window, not a verified start time for monitoring coverage.

| Recorded measure | Result |
|---|---:|
| Available samples in returned exporter series | 1,823 |
| Successful samples | 1,815 |
| Failed samples | 8 |
| Observed sample availability | **99.5612%** |

`Observed sample availability (%) = 100 × successful samples / total available samples = 100 × 1815 / 1823 = 99.5612%`.

Source: [original count, sum and average Prometheus query results](../../evidence/milestone3/monitoring-backup/sla-measurements.txt). The three queries were recorded within milliseconds of one another. Actual first/last unique sample timestamps and complete time-grid coverage have not been established. The result describes the available samples from a single returned exporter series, not a verified complete 24-hour uptime interval, a continuous downtime duration, or a contractual SLA. Missing scrapes and monitoring restarts are not counted as success. The eight failed samples do not independently establish exact outage duration or cause. The earlier 99.5551% snapshot is historical; the bounded self-healing test's 120/120 HTTP successes are a separate experiment, not a substitute for this availability measure.

### 5.4 Self-managed versus managed service responsibilities

| Responsibility | Actual self-managed OpenStack/Kubernetes/MongoDB | Hypothetical AKS + Atlas |
|---|---|---|
| Underlying hosting | Azure supplies the VM infrastructure; Group 3 operates nested OpenStack | Cloud providers supply underlying platform infrastructure under their service terms |
| Kubernetes | Group 3 installs, operates, upgrades and recovers the control plane and nodes | AKS manages the Kubernetes control plane; customer retains workload, node-pool configuration, access and network responsibilities |
| Database | Group 3 operates replica set, authentication, patching, backups and restore | Atlas manages specified database platform operations and backup capabilities; customer retains data, access policy, recovery configuration and application integration responsibilities |
| Application availability | Group 3 operates ingress, application, monitoring and incident recovery | Customer still owns application availability, ingress configuration, observability and incident response |
| SLA scope | Recorded sample availability above; all nested VMs share one Azure host failure domain | Provider commitments apply to particular managed services and configurations, not automatically to end-to-end application availability |

No managed deployment was tested. The application observation cannot be equated with an Azure, AKS or Atlas contractual guarantee. The priced-component comparison and PUE limitations in Sections 3–4 remain unchanged.

### 5.5 Report handoff

Use the [final recorded results](final-recorded-results.md), original linked evidence, and approved final PR revisions when producing the consolidated report. The known security, monitoring, backup and SLA evidence has been integrated in this document. Remaining independent reviews and merges, the combined clean-install validation limitation, and final rubric checks must be handled separately; this update does not claim the entire project is complete.

## 6. Sources and evidence

**Project source:** *04-646A Cloud Computing Systems: Fall 2026 — Final Exam Project: Enterprise Cloud Migration*, Phase 5, pp. 5–7; final deliverables, pp. 7–8; rubric, p. 9.

**Verified pricing data (retrieved by Group 3 on Nov. 27, 2026):** Azure Retail Prices API (`https://prices.azure.com/api/retail/prices`) for `Standard_D8s_v5`, `Standard_D4s_v5`, AKS Standard Uptime SLA, P15 LRS disk, **P10 LRS disk** ($24.013 per disk-month), Standard static IPv4, and Premium SSD ZRS snapshot meter, in `southafricanorth`. MongoDB Atlas pricing calculator (`https://www.mongodb.com/pricing/calculator`) for Azure Johannesburg M10, three nodes, 8-GB storage, backup enabled, with total $81.18/month. These are calculator/list-price inputs, not invoices.

**Technical and PUE sources:**

- Microsoft Learn, *Storage in Azure Kubernetes Service*: https://learn.microsoft.com/en-us/azure/aks/concepts-storage
- Microsoft Learn, *AKS pricing tiers*: https://learn.microsoft.com/en-us/azure/aks/free-standard-pricing-tiers
- Microsoft Azure, *Load Balancer pricing*: https://azure.microsoft.com/en-us/pricing/details/load-balancer/
- Microsoft Datacenters, *Measuring energy and water efficiency*: https://datacenters.microsoft.com/sustainability/efficiency/
- The Green Grid, *Water Usage Effectiveness (WUE): A Green Grid Data Center Sustainability Metric* (facility vs. IT-energy definitions also describe PUE): https://www.thegreengrid.org/system/files/store/WUE_v1.pdf

**Repository evidence:** `evidence/milestone3/security/01-...png` through `08-horizon-access-restricted.png`, plus `infrastructure/kubernetes/networkpolicy/mongodb-restricted-ingress.yaml`, committed on branch `feature/openstack-iac`.

## 7. Follow-up verification (29 November 2026)

Denzel's live Grafana verification authenticated the administrator through the configured Kubernetes Secret, confirmed the password is not the default, and verified anonymous access and sign-up are disabled. See `evidence/milestone3/cluster-hardening/grafana-security-verification.txt`. This does not prove that the entire Git history contains no secrets. The monitoring, backup and SLA evidence is integrated in Section 5. Original ownership of the security/TCO/PUE analysis remains John; the illustrative TCO extension, Grafana verification and 30 November evidence integration are follow-up group contributions by Denzel. Keza retains attribution for the monitoring and backup/restore implementation and experiments.
