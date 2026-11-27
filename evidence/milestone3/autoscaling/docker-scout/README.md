# Milestone 3 — Docker Scout and live image verification

Owner: Denzel Ogero Mboya (dmboya). Evidence date: 27 November 2026. Docker Scout CLI 1.24.0; linux/amd64.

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

The comparison records 31 vulnerabilities removed, including all 16 fixable critical/high findings. Scout reports a runtime base change from `node:22-alpine` to `distroless/cc-debian13:latest`, and a change from non-root `appuser` to non-root UID `65532`. The initial baseline CVE progress message says 30; the final tally and comparison both report 31. These findings apply to the scanned image at the scan date, not the entire cluster.

## Production identity chain

- Registry index / scanned image: `sha256:57ffb73c364b74053646b7ce88f08adc2678f8640bba8c77e5f84590ddf1fb9f`
- Linux AMD64 manifest: `sha256:096f2e877e5708069bb533e57754373f58615e26c750063078f63cd6126baa16`
- Manifest configuration digest: `sha256:ec6378ed4e226fdc1a73f70421c081aee5ef8d38aa843b548fbdfbfefeb59af8`
- Both live `flashtans-app` pods reported that exact configuration digest and `renzel001/team3-flashtans-mongo:v2.0.3` tag. No redeployment was performed for the identity verification.

## Remaining policy findings

Scout reports 31 copyleft-licensed packages (up from 20) and two missing supply-chain-attestation policy requirements. These are not CVEs. License compliance and attestation requirements need separate evaluation. The registry contains an attestation manifest, but its presence does not establish policy compliance. No remaining CVEs were detected in the scanned application image.

## Evidence provenance and scope

The results above were verified against the user-uploaded Docker Scout logs, registry manifest and pasted Kubernetes terminal output. The original scan logs, normalized text copies, original screenshots, and manifest JSON are in the locally prepared `Milestone3_GitHub_Ready_Evidence.zip` package; their repository upload is pending. Metrics API availability, HPA deployment, HTTPS load testing, simultaneous Grafana evidence and teammate review remain outstanding. Worker SSH access is being retested after John's authorization update.
