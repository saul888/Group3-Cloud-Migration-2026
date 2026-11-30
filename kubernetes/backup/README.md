# MongoDB backup and restore drill

- `00-backup-pvc.yaml`: persistent volume for backups
- `10-backup-cronjob.yaml`: daily `mongodump` at 02:00 UTC
- `20-restore-drill-job.yaml`: restore drill

## Run
```bash
kubectl apply -f kubernetes/backup/00-backup-pvc.yaml -f kubernetes/backup/10-backup-cronjob.yaml
kubectl -n flashtans-db create job --from=cronjob/mongodb-backup backup-manual-1
kubectl apply -f kubernetes/backup/20-restore-drill-job.yaml
kubectl -n flashtans-db logs job/mongodb-restore-drill
```

## Restore drill — 28 Nov 2026

Steps:
1. Ran the backup job, which wrote an archive to the backup volume.
2. Restored the archive into a separate database, `restore_drill` (live data untouched).
3. Compared document counts with the live database, then deleted `restore_drill`.

Result:
- Time taken: **1 second** (11 documents).
- Counts match: products 11, customers 0, orders 0.
- All 3 Team 3 items restored.