# Final live verification — December 6, 2026

Denzel ran the checks on the recovered existing deployment; this commit transcribes his terminal output. No infrastructure or database changes were made during verification.

- [Cluster health, app, certificates, backup status and probe audit](cluster-verification.txt): 3 Ready nodes, Calico healthy, 6 Bound PVCs, 2/2 app replicas, 3/3 MongoDB members Ready, 3 Ready certificates, HPA 8%/60%, metrics available, 27/27 resources, 22/27 both probes. Completed scheduled backup job mongodb-backup-29942040, 49 seconds.
- [Replica set, backup manifest, monitoring and image](database-monitoring-verification.txt): one PRIMARY and two SECONDARY members, all health=1; 1-second difference between reported optime dates; 11 products, 0 customers and 0 orders in the backup dump/manifest; all three team-item names, prices and stock match. Checksum sidecar exists (this check did not independently recompute it or restore this new archive). Both app image IDs match the previous Scout-scanned v2.0.3 deployment. MongoDB exporter reports 1, query operation rate 0.1333/s, 14 connections, successful HTTPS probe and 76.73 certificate days remaining.
- [External Windows verification](external-https-products.txt): both HTTP endpoints 301, HTTPS 200/302 respectively, TLS verification 0 for both, 11 products and all three team items present.
- [System container probe inspection](system-container-probe-inspection.txt): the five exceptions remain on cert-manager/controller, cainjector, Tigera operator and two Calico CSI containers. Do not claim full probe coverage or change vendor probes without validation.
- Original storefront screenshots uploaded and matched byte-for-byte to the supplied files: [top](01-storefront-top.webp), [three Team 3 products](02-three-team3-products.webp), [bottom](03-storefront-bottom.webp). The middle screenshot shows the three team products with their recorded prices and stock. The separate Windows transcript establishes HTTPS verification.

Important: 10/10 Blackbox samples available in the 24-hour lookback after restart do not constitute 24-hour uptime. Retain the historical November 29 result (1815/1823 = 99.5612%) as a bounded observed-sample statistic. The host was recently restarted and no uptime during the powered-off interval is established. The latest scheduled job ran after restart; missed daily jobs while the host was down are not claimed to have run. Historical restore and HPA tests remain separate; no fresh restore or load test was performed on December 6. Clean rebuild, TA feedback and final peer review remain open. No archive or secret values are committed.

Follow-up: [controller probe verification](controller-probe-followup.txt) records 23/27 fully configured after the successful cert-manager controller rollout. Four exceptions remain; the original 22/27 observation above is historical.

Second follow-up: [cainjector verification](cainjector-probe-followup.txt) records 24/27 configured templates, three exceptions remain. Liveness stability beyond its initial delay is not yet verified.

Third follow-up: [Tigera verification](tigera-probe-followup.txt) records 25/27 configured templates. Two operator-managed CSI exceptions remain; sustained Tigera liveness still to be verified.

Fourth follow-up: [Tigera stability and CSI registration](csi-stability-followup.txt) verifies operational health; last probe audit remains 25/27 with two vendor-managed exceptions. No CSI changes made.

[Terraform live verification](terraform-live-verification.txt): original state workspace validated, all three VMs ACTIVE, restricted ingress, network/subnet/router/FIP present and plan exit 0. No apply/destroy. Original creation transcript remains outstanding.

**Final CSI rollout (supersedes earlier probe gaps):** [Denzel canary](csi-canary-verification.txt) and [Keza/John rollout and final audit](csi-final-rollout.txt). All three CSI pods 3/3 Ready, zero restarts, both health endpoints ok on each node, CSI registered on all three nodes, Calico healthy, all three nodes/certificates Ready and application readiness passed. 28/28 effective workload container types and 47/47 active instances have probes and resource fields. Scope excludes static pods, init containers and Jobs. Operator template remains unchanged; see hardening README for admission configuration, scope, risks and rollback.

**Final live health and policy comparison:** [14:41:47 UTC verification](final-live-health-and-policy.txt). The live CSI policy and binding match the checked-in configuration after API-default/format normalization; checked-in specs updated to actual exports. All 47 regular workload instances configured; separate audit found 17 init containers and four static control-plane containers with missing fields. Both HTTPS hosts verified, 11 products and healthy app, MongoDB, monitoring, backups and PVCs. No claim of universal cluster-container coverage.

[Terraform source identity and DevStack revision](terraform-source-identity.txt): 8/8 live files match GitHub, no extra .tf files listed, exact DevStack revision and selected safe settings recovered. Limited log search returned no original apply record. No infrastructure changes.
