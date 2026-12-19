# Kubernetes Deployment with Helm

## Overview

This deployment runs the DevOps Production Platform on a single-node K3s cluster using Helm.

Components:

- FastAPI application managed by a Kubernetes Deployment.
- PostgreSQL managed by a StatefulSet.
- ClusterIP Services for internal communication.
- Traefik Ingress for HTTP access.
- PersistentVolumeClaim for PostgreSQL data.
- Kubernetes Secret for database credentials.

## Prerequisites

- Kubernetes cluster with a working StorageClass.
- `kubectl` configured for the target cluster.
- Helm installed.
- Access to the application image in GHCR.
- An Ingress controller.

## Database Secret

Create the Secret before installing the chart. The Secret must contain:

- `POSTGRES_PASSWORD`
- `DATABASE_URL`

The `DATABASE_URL` must use the PostgreSQL Service hostname `devops-platform-postgres` and port `5432`.

Example:

```bash
kubectl create secret generic devops-platform-db \
  --namespace default \
  --from-literal=POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  --from-literal=DATABASE_URL="$DATABASE_URL" \
  --dry-run=client -o yaml | kubectl apply -f -
```

Do not commit credentials or generated Secret manifests to Git.

## Install or Upgrade

Validate the chart:

```bash
helm lint helm/devops-platform
```

Install or upgrade:

```bash
helm upgrade --install devops-platform helm/devops-platform \
  --namespace default \
  --wait \
  --timeout 5m
```

## Verify

```bash
kubectl get pods,pvc,services,ingress -n default
helm status devops-platform -n default
helm test devops-platform -n default --logs
```

Test API readiness through the Ingress:

```bash
curl -H 'Host: devops-platform.local' \
  http://<NODE-IP>/health/ready
```

## Storage and Security Notes

- PostgreSQL uses a 5Gi PersistentVolumeClaim.
- The default StorageClass is `local-path`.
- `local-path` provides node-local storage, not replicated or highly available storage.
- PostgreSQL runs as a non-root user.
- A volume-permissions init container runs as root with limited `CHOWN` and `FOWNER` capabilities.
- Database credentials are supplied through an existing Kubernetes Secret.
- Ingress TLS is not enabled by default.
- Backup and restore procedures must be implemented and tested separately.

This configuration is intended for a single-node lab environment. A Bound PVC is not a substitute for a database backup.
