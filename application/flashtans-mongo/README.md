# Flash Tans - MongoDB Application

CMU Africa | 04-646A Cloud Computing Systems | Group 3

## Purpose

This application is the MongoDB-refactored version of
the legacy Flash Tans MySQL e-commerce application.

The application supports products, customers, orders,
product management and shopping-cart functionality.

## Repository Layout

- Dockerfile: secure MongoDB application image
- server.js: Express web application
- config/database.js: MongoDB connection configuration
- models/: database access and business logic
- migration/mysql-to-mongo.js: data migration script
- tests/: automated transformation tests
- views/: EJS application pages
- public/: client-side assets

## Requirements

- Node.js 22 and npm for development
- Access to the legacy MySQL database for migration
- A reachable MongoDB instance or replica set
- Docker for container builds

## Configuration

Set the following variables securely in your runtime
environment. Never commit real credentials.

Application variables:

- MONGO_URI: MongoDB connection string
- MONGO_DB_NAME: destination database name
- PORT: optional HTTP port, default 3000

Migration variables:

- MYSQL_HOST: source MySQL hostname
- MYSQL_PORT: source MySQL port, default 3306
- MYSQL_USER: source MySQL username
- MYSQL_PASSWORD: source MySQL password
- MYSQL_DATABASE: source database, default flash_tans_db
- MONGO_URI: destination MongoDB connection string
- MONGO_DB_NAME: destination database, default flash_tans_db
- MIGRATION_REPORT_PATH: optional local JSON report path

For Kubernetes, use Secrets for sensitive values.
Do not store passwords in manifests or Git.

## Install and Validate

From this application directory:

    npm ci
    npm run check
    npm test

## MySQL-to-MongoDB Migration

Before migrating:

1. Confirm that the original MySQL app is operational.
2. Verify the three Team 3 products exist in MySQL.
3. Record source table counts and capture evidence.
4. Back up the legacy database.
5. Verify access to the intended destination database.
6. Confirm the destination collections are empty.

Read-only migration preview:

    npm run migrate:dry

After checking the preview, run the migration only
against the approved destination:

    npm run migrate:write

The write operation is designed to stop when target
collections are not empty. Do not bypass this safeguard
without reviewing existing data and agreeing on a
recovery plan.

The script extracts MySQL products, customers, orders,
and order items. Order items become embedded documents
within MongoDB orders.

Reconciliation checks include source counts,
destination counts, migrated IDs and the three Team 3
products.

## Start the Application

With MongoDB settings configured:

    npm start

Health endpoints:

- GET /health : process liveness
- GET /ready : MongoDB connectivity/readiness

Application routes:

- GET /
- GET /admin
- GET /cart
- GET /api/products
- GET /api/orders

## Docker Image

Published image:

    renzel001/team3-flashtans-mongo:v2.0.3

Build locally from this application directory:

    docker build -t team3-flashtans-mongo:local .

The production Dockerfile uses a multi-stage build
and runs as a non-root user with a Distroless Node.js
runtime.

## Verification Scope

The application and migration were verified against
a local Docker-hosted MongoDB replica set.

The local legacy migration included 8 products,
including exactly 3 Team 3 products. The original
legacy data remained preserved.

These local tests do not prove completion of the
OpenStack Kubernetes deployment.

The team must separately verify:

- Keza's three-node MongoDB replica set
- Migration and reconciliation on that cluster
- Kubernetes application deployment and Service
- Actual reads and writes against the cluster
- Pod recovery and end-to-end application operation
- John's production ingress and HTTPS configuration

## Security

Docker Scout baseline, final scan and comparison
records are stored under the team's evidence folder.

The published image was reported with zero detected
critical, high, medium and low vulnerabilities in
the final Docker Scout CVE scan.

The overall Docker Scout policy still requires
follow-up on license and supply-chain attestations.
A zero-CVE scan does not mean all policies passed.

## Ownership and Integration

Application refactoring, migration script, data
reconciliation and container image: Renzel.

MongoDB replica set, persistent storage and
Kubernetes deployment: Keza.

Public access, traffic routing, ingress and TLS:
John.

All team members participate in integration,
pull-request reviews and end-to-end verification.
