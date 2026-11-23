# Milestone 2 Phase 4 — HTTPS, Floating IP, and evidence chronology

**Contributor:** John Akech · [PR #17 reviewed and merged](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/17).

## Completed checks (23 Nov 2026)

1. DNS for both `app.team3.group9.xyz` and `monitor.team3.group9.xyz` resolved to the Azure public IP `102.133.163.20`.
2. Apache forwarded HTTP requests by hostname to Traefik NodePort `30080` on OpenStack Floating IP `172.24.4.107`. HAProxy forwarded HTTPS without terminating TLS to Traefik NodePort `30443`.
3. Let's Encrypt **staging** challenge/certificate succeeded before **production** certificates; both production host certificates were Ready.
4. Trusted HTTPS check: app HTTP `200`, Grafana HTTP `302` (login redirect), TLS verification `0` on both. Both public HTTP hostnames redirected with `301` to HTTPS.
5. Public Horizon `/dashboard` returned HTTP `403` from an independent Windows check.
6. **Original DevStack-to-Floating-IP terminal screenshot:** [`19-floating-ip-30443-terminal.png`](19-floating-ip-30443-terminal.png) shows this command and observed output:

   ```bash
   curl -sS --max-time 15 \
     --connect-to app.team3.group9.xyz:443:172.24.4.107:30443 \
     -o /dev/null \
     -w 'Floating IP HTTPS status: %{http_code}\n' \
     https://app.team3.group9.xyz/
   # Observed: Floating IP HTTPS status: 200
   ```

   The request preserves the hostname for certificate validation while explicitly using the OpenStack Floating IP. It confirms the **existing HTTPS ingress** works; it does **not** demonstrate raw app NodePort `30300`.

## Important screenshot timing — do not mislabel pre-migration evidence

- [`16a-application-production-endpoint.png`](16a-application-production-endpoint.png) shows the **earlier HTTPS public storefront with an empty product listing** before final migration. It is useful for demonstrating initial HTTPS reachability but **not** for proving the 11 migrated products.
- [`16b-application-production-endpoint.png`](16b-application-production-endpoint.png) shows the public application certificate details.
- [`17a-grafana-production-endpoint.png`](17a-grafana-production-endpoint.png) shows the Grafana HTTPS endpoint.
- After the migration, the team independently verified 11 products, including all three Team 3 items, using the actual Kubernetes application/DB path: [production reconciliation screenshot](../application-migration/screenshots/06_production_migration_reconciliation.png), [read/write test screenshot](../application-migration/screenshots/07_live_application_write_read_delete.png), [post-recovery product list](../application-migration/screenshots/08b_postrecovery_products_excerpt.png). These are not a new **external public-browser** capture; do not claim otherwise.
- A fresh browser screenshot of `https://app.team3.group9.xyz/` showing the three Team 3 products **after migration** would further improve presentation evidence. It has **not** been invented or simulated in this repository cleanup.

## Evidence map

| Requirement | Files |
| --- | --- |
| DNS | `01-dns-verification.png` |
| Traefik Ingress | `02-ingress-controller.png` |
| Terraform / NodePort restrictions | `03-terraform-nodeport-apply.png`, `04-nodeport-security.png` |
| Apache + HAProxy | `06-apache-http-forwarding.png`, `07-haproxy-https-forwarding.png` |
| Horizon + Azure NSG | `08-apache-security-verification.png`, `09-azure-nsg-public-web.png` |
| cert-manager staging | `11-cert-manager-install.png`, `14-staging-certificate-ready.png` |
| Staging/prod issuers | `15-clusterissuers-ready.png` |
| Public HTTPS app | `16a-application-production-endpoint.png`, `16b-application-production-endpoint.png` |
| Public HTTPS Grafana | `17a-grafana-production-endpoint.png` |
| Trusted TLS and redirects transcript | [`18-both-domains-https-verification.txt`](18-both-domains-https-verification.txt) |
| **Direct Floating IP HTTPS 200** | **[`19-floating-ip-30443-terminal.png`](19-floating-ip-30443-terminal.png)** |

Optional [PR #18](https://github.com/saul888/Group3-Cloud-Migration-2026/pull/18) for direct raw NodePort `30300` was **closed without merging**. No additional rule or public Azure port was opened. The proven and intended HTTPS route remains `30443`. See [complete Milestone 2 submission index](../../../docs/milestone2_submission_index.md).
