# Milestone 2 — MongoDB and application deployment evidence

| File | Shows |
|---|---|
| storageclass-pvc | StorageClass and 3 bound volumes |
| mongodb-pods-nodes | 3 MongoDB pods, one per node |
| replicaset-healthy | 1 PRIMARY, 2 SECONDARY; replicated write read back |
| mongodb-failover | Primary deleted, new primary elected, same volume reused |
| migrated-counts | Migrated counts match the reconciliation (pending) |
| app-deployment | App running (2 pods), connected to MongoDB |
| app-self-healing | App pod deleted and replaced, app stayed up |
| 10-grafana-deployment | Grafana running in namespace monitoring with a persistent volume, exposed through Service grafana:80 for the monitor.team3.group9.xyz Ingress |

MongoDB runs 4.4.30