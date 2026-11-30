# MongoDB backup and restore drill

Implementation and corrected tests: Uwimbabazi Keza. Repository synchronization and independent cross-check against the 30 November live terminal output: Denzel. The two committed workload specifications match Keza's supplied ZIP and the live last-applied configurations; their YAML formatting and comments are normalized. No workload was reapplied during synchronization.

- `00-backup-pvc.yaml`: 5 GiB persistent local backup storage (not off-site disaster recovery).
- `10-backup-cronjob.yaml`: daily replica-set dump at 02:00 UTC, SHA-256 sidecar, counts and three Team 3 products manifest; retains seven archives and accompanying files.
- `20-restore-drill-job.yaml`: restores application collections into reserved scratch database `restore_drill`, checks archive checksum, verifies recorded counts and three item names/prices/stock, exits nonzero on mismatch. The normal test flag is false.

## Corrected test — 30 November 2026 (UTC)

Manual backup `backup-manual-2` completed at 17:27:08; normal drill completed at 17:27:14; deliberate mismatch Job failed at 17:28:14 as intended. Archive `rs0-20261130T172703Z.archive.gz` verified. Both tests restored 11 products, 0 customers, 0 orders, with zero restore-tool document failures; all three item values matched. The deliberate test expected 12 products and restored 11, then returned a failure. Both logs record scratch cleanup. Restore command elapsed one second for the sample dataset (normal Job wall duration six seconds); not a production RTO guarantee.

Evidence: [backup log](../evidence/milestone3/backup-manual-2-20261130.log), [success log](../evidence/milestone3/restore-drill-success-20261130.log), [failure log](../evidence/milestone3/restore-drill-failure-20261130.log), [job status and provenance](../evidence/milestone3/restore-verification-20261130.md).

## Reproduce only with team authorization

Prerequisites: existing authenticated replica set; backup Secret `mongodb-backup-uri` (key `MONGO_BACKUP_URI`), authorized backup/restore user, matching NetworkPolicy, local-path-retain storage class, and no active restore job. Never commit Secret values or archive contents. For a deliberate drill, coordinate a quiet write window; the manifest is read after the dump using secondaryPreferred, not an atomic snapshot of the archive under concurrent writes. The drill does not replay the oplog or demonstrate full replica-set disaster recovery. Older archives may lack a manifest and must not be silently treated as verified. Reserve `restore_drill` exclusively for this test; verify it is disposable, and never run two drills concurrently.

```bash
kubectl apply -f kubernetes/backup/00-backup-pvc.yaml -f kubernetes/backup/10-backup-cronjob.yaml
JOB=backup-manual-$(date +%s)
kubectl -n flashtans-db create job --from=cronjob/mongodb-backup "$JOB"
kubectl -n flashtans-db wait --for=condition=complete job/"$JOB" --timeout=900s
kubectl -n flashtans-db logs job/"$JOB"
```

After saving previous completed Job logs, ensure no drill is running and no other user owns scratch data. Remove only an old completed drill Job if necessary, then apply `20-restore-drill-job.yaml`. Wait for Complete and inspect logs for RESTORE VERIFIED and all three item matches; verify scratch cleanup. For the intentional negative test use a separate Job name and set DRILL_FORCE_MISMATCH=true only in the copied test manifest; run sequentially after the first drill completes, check Failed condition and VERIFICATION FAILED, and retain logs. Do not overwrite the normal manifest or production data. Cleanup on ordinary verification mismatch is tested; cleanup after unexpected command failures is not guaranteed.

For actual production recovery, follow the team-approved runbook, select the exact archive and verify its checksum and manifest, make a protective backup, coordinate HPA/write freeze and authorized maintenance, and verify restored application data, replica health and HTTPS before reopening. A production restore was not executed by this drill.
