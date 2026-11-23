# Milestone 2 — MongoDB and application deployment evidence

| File | Shows |
|---|---|
| 01-storageclass-pvc | StorageClass and 3 bound volumes |
| 02-mongodb-pods-nodes | 3 MongoDB pods, one per node |
| 03-replicaset-healthy | 1 PRIMARY, 2 SECONDARY; replicated write read back |
| 04-mongodb-failover | Primary deleted, new primary elected, same volume reused |
| 05-migrated-counts | Migrated counts match the reconciliation (pending) |
| 06-app-deployment | App running (2 pods), connected to MongoDB |
| 07-app-floating-ip | App reachable through the Floating IP (pending) |
| 08-app-read-write | Product added in the app, saved in MongoDB (pending) |
| 09-app-self-healing | App pod deleted and replaced, app stayed up |

MongoDB runs 4.4.30