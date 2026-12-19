#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

BACKUP_DIR="/home/devops/backups/devops-production-platform"
KUBECONFIG="${KUBECONFIG:-$HOME/.kube/k3s.yaml}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"

mkdir -p "$BACKUP_DIR"

# Prevent concurrent executions.
exec 9>"$BACKUP_DIR/.backup-postgres.lock"
if ! flock -n 9; then
  echo "ERROR: Another backup process is running." >&2
  exit 1
fi

CURRENT_TMP=""
CURRENT_SUM_TMP=""

cleanup() {
  [[ -z "$CURRENT_TMP" || ! -e "$CURRENT_TMP" ]] || rm -f -- "$CURRENT_TMP"
  [[ -z "$CURRENT_SUM_TMP" || ! -e "$CURRENT_SUM_TMP" ]] || rm -f -- "$CURRENT_SUM_TMP"
}
trap cleanup EXIT

backup_one() {
  local name="$1"
  local source="$2"
  local final="$BACKUP_DIR/${name}-${TIMESTAMP}.dump"
  local checksum="${final}.sha256"
  local tmp sum_tmp hash

  if [[ -e "$final" || -e "$checksum" ]]; then
    echo "ERROR: Backup destination already exists: $final" >&2
    return 1
  fi

  tmp="$(mktemp "$BACKUP_DIR/.${name}.XXXXXX.partial")"
  sum_tmp="$(mktemp "$BACKUP_DIR/.${name}.XXXXXX.sha256.partial")"
  CURRENT_TMP="$tmp"
  CURRENT_SUM_TMP="$sum_tmp"

  echo "[$name] Creating backup..."

  if [[ "$source" == "docker" ]]; then
    docker exec devops-postgres \
      pg_dump -w -U devops -d devopsdb -Fc > "$tmp"

    echo "[$name] Validating archive..."
    docker exec -i devops-postgres \
      pg_restore --list < "$tmp" > /dev/null

  elif [[ "$source" == "kubernetes" ]]; then
    kubectl --kubeconfig "$KUBECONFIG" \
      exec -i -n default devops-platform-postgres-0 \
      -c postgres -- \
      pg_dump -w -U devops -d devopsdb -Fc > "$tmp"

    echo "[$name] Validating archive..."
    kubectl --kubeconfig "$KUBECONFIG" \
      exec -i -n default devops-platform-postgres-0 \
      -c postgres -- \
      pg_restore --list < "$tmp" > /dev/null
  else
    echo "ERROR: Unknown backup source: $source" >&2
    rm -f "$tmp" "$sum_tmp"
    return 1
  fi

  hash="$(sha256sum "$tmp" | awk '{print $1}')"
  printf '%s  %s\n' "$hash" "$(basename "$final")" > "$sum_tmp"

  mv -- "$tmp" "$final"
  CURRENT_TMP=""
  mv -- "$sum_tmp" "$checksum"
  CURRENT_SUM_TMP=""

  echo "[$name] Backup complete:"
  echo "  File:   $final"
  echo "  SHA256: $checksum"
  echo "  Size:   $(du -h "$final" | awk '{print $1}')"
}

backup_one "devopsdb-docker" "docker"
backup_one "devopsdb-kubernetes" "kubernetes"

echo "All PostgreSQL backups completed successfully."
