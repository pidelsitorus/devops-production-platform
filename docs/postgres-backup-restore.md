# PostgreSQL Backup and Restore Runbook

## 1. Overview

This runbook covers two independent PostgreSQL 16 instances:

| Instance | Runtime | Database |
|---|---|---|
| Docker | devops-postgres | devopsdb |
| Kubernetes | devops-platform-postgres-0 | devopsdb |

The databases contain independent data and must be backed up separately.

## 2. Backup Execution

Run from the repository root:

    ./scripts/backup-postgres.sh

Backup location:

    /home/devops/backups/devops-production-platform/

The script creates PostgreSQL custom-format backups using pg_dump -Fc. It uses UTC timestamps, prevents concurrent execution with flock, validates archives with pg_restore --list, generates SHA256 checksums, and removes incomplete temporary files.

Example filenames:

    devopsdb-docker-20261219T084757Z.dump
    devopsdb-docker-20261219T084757Z.dump.sha256
    devopsdb-kubernetes-20261219T084757Z.dump
    devopsdb-kubernetes-20261219T084757Z.dump.sha256

If one source succeeds and the other fails, the completed backup remains available. A non-zero exit status means the overall backup operation failed.

## 3. Backup Integrity Verification

Verify checksums:

    cd /home/devops/backups/devops-production-platform
    sha256sum -c devopsdb-*.dump.sha256

Validate a Docker archive:

    docker exec -i devops-postgres pg_restore --list < /path/to/backup.dump

Validate a Kubernetes archive:

    export KUBECONFIG="$HOME/.kube/k3s.yaml"
    kubectl exec -i -n default devops-platform-postgres-0 -c postgres -- pg_restore --list < /path/to/backup.dump

Replace the example path with the actual backup filename.

## 4. Restore Procedure

Before restoring:

- Verify the backup checksum.
- Confirm the destination instance and database.
- Ensure required PostgreSQL roles exist.
- Restore into an empty database.
- Quiesce application writes before production recovery.
- Preserve the original backup files.

A pg_dump database backup does not include cluster-wide roles or tablespaces. Provision these separately.

### 4.1 Docker PostgreSQL

Set the backup path:

    BACKUP="/home/devops/backups/devops-production-platform/devopsdb-docker-YYYYMMDDTHHMMSSZ.dump"

Verify its checksum:

    cd "$(dirname "$BACKUP")"
    sha256sum -c "$(basename "$BACKUP").sha256"

Create an empty restore database:

    docker exec devops-postgres createdb -U devops -T template0 devopsdb_restore

Restore:

    docker exec -i devops-postgres pg_restore -U devops -d devopsdb_restore --exit-on-error < "$BACKUP"

### 4.2 Kubernetes PostgreSQL

Set the Kubernetes context and backup path:

    export KUBECONFIG="$HOME/.kube/k3s.yaml"
    BACKUP="/home/devops/backups/devops-production-platform/devopsdb-kubernetes-YYYYMMDDTHHMMSSZ.dump"

Verify its checksum:

    cd "$(dirname "$BACKUP")"
    sha256sum -c "$(basename "$BACKUP").sha256"

Create an empty restore database:

    kubectl exec -n default devops-platform-postgres-0 -c postgres -- createdb -U devops -T template0 devopsdb_restore

Restore:

    kubectl exec -i -n default devops-platform-postgres-0 -c postgres -- pg_restore -U devops -d devopsdb_restore --exit-on-error < "$BACKUP"

These examples restore into a separate database and do not overwrite the active devopsdb. Required roles must exist before restoring ownership and privileges.

## 5. Post-Restore Validation

Check table contents:

    SELECT COUNT(*) AS row_count, MAX(id) AS max_id FROM public.tasks;

Check sequence state:

    SELECT last_value, is_called FROM public.tasks_id_seq;

For a non-empty table, the sequence must not be behind MAX(id).

Also verify table schema, defaults, indexes, ownership, privileges, application connectivity, and API read/write operations.

## 6. Recovery Test Results

Tested on 2026-12-19 using an isolated PostgreSQL 16 container.

| Source | Restored rows | MAX(id) | Sequence | Result |
|---|---:|---:|---:|---|
| Docker | 2 | 2 | 2 | PASS |
| Kubernetes | 1 | 1 | 1 | PASS |

Both latest automated backups restored successfully with pg_restore --exit-on-error. Row counts, schema, indexes, ownership, and sequence positions matched their respective sources. Archive validation and SHA256 verification also passed.

## 7. Operational Limitations

The current implementation provides logical database backups, not a complete disaster recovery solution.

Not yet implemented:

- Scheduled backup execution.
- Backup retention and automatic pruning.
- Off-host or object-storage replication.
- Global PostgreSQL roles and tablespace backup.
- Kubernetes Secret backup and recovery.
- Persistent Volume snapshots.
- Point-in-time recovery (PITR).

Backups currently reside on the same VM as the workloads. A VM or disk failure could destroy both application data and backups.

Production readiness requires off-host storage, retention policies, access controls, monitoring, and recurring restore tests.
