# Milestone 3 — Docker Scout and live image verification

**Owner:** Denzel Ogero Mboya (dmboya)  
**Evidence date:** 27 November 2026  
**Scanner:** Docker Scout CLI 1.24.0; linux/amd64.

## Verified results

| Metric | Baseline `test-v2.0.0` | Production `v2.0.3` |
|---|---:|---:|
| Critical | 1 | 0 |
| High | 15 | 0 |
| Medium | 14 | 0 |
| Low | 1 | 0 |
| Total reported findings | 31 | 0 |
| Packages | 312 | 123 |
| Image size (rounded, Scout) | 65 MB | 58 MB |
| Health score | C (56%) | B (78%) |
| Policies met | 4/7 | 5/7 |

The comparison records 31 vulnerabilities removed, including all 16 fixable critical/high findings. The runtime base changes from `node:22-alpine` to `distroless/cc-debian13:latest` as reported by Scout, with the runtime user changed from `appuser` to numeric UID `65532` (both non-root). The scan applies to the specific image and vulnerability database at the time of execution, not to the entire cluster. The baseline CVE log has an initial progress message of 30 vulnerabilities, while the final overview, detailed tally, and comparison consistently report 31; the table uses the final counts.

## Production identity chain

- Registry index / scanned image: `sha256:57ffb73c364b74053646b7ce88f08adc2678f8640bba8c77e5f84590ddf1fb9f`
- Linux AMD64 manifest: `sha256:096f2e877e5708069bb533e57754373f58615e26c750063078f63cd6126baa16`
- Manifest configuration digest: `sha256:ec6378ed4e226fdc1a73f70421c081aee5ef8d38aa843b548fbdfbfefeb59af8`
- Both live `flashtans-app` pods reported the identical configuration digest and the `renzel001/team3-flashtans-mongo:v2.0.3` image tag. No redeployment was performed for the identity verification.

## Remaining policy findings and limitations

Scout reports 31 copyleft-licensed packages (up from 20) and two missing supply-chain-attestation policy requirements. These are policy findings, not CVEs. License compliance and required attestations need separate evaluation; do not claim that all Scout policies passed. An attestation manifest is present in the index, but this alone does not establish compliance with the Scout attestation policy. No remaining CVEs were detected in the scanned application image.

## Evidence files

- `scout_quickview_baseline.txt`, `scout_cves_baseline.txt`: baseline.
- `scout_quickview_production.txt`, `scout_cves_production.txt`: secured image scan.
- `scout_compare_baseline_vs_production.txt`: full before/after comparison.
- `scout_registry_manifest.txt`, `scout_image_manifest.json`: index and platform manifest evidence. JSON is the PowerShell reserialized manifest, not the original registry bytes.
- `kubectl_live_image_identity.txt`: user-pasted live pod command output, transcribed; not independently rerun.
- `scout_baseline_vs_production.png`, `scout_digest_verification.png`: original user screenshots. A separate screenshot of the live pod output is not included.
- `original-powershell-evidence.zip`: unmodified uploaded archive. The seven standalone logs are normalized from UTF-16 to UTF-8 with reversible console mojibake correction; the original archive preserves the exact input bytes.

## Scope

This evidence covers application-image security and deployment identity only. Secure Metrics Server and preliminary HPA tests were subsequently verified; see ../preliminary-autoscaling/README.md. Simultaneous Grafana evidence was subsequently collected on 29 November; see [final coordinated test](../final-autoscaling/README.md). PR #21 was subsequently merged; see the [final repository audit](../../../../docs/final-repository-audit.md) and GitHub review history for review provenance.
