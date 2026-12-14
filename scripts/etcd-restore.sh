#!/usr/bin/env bash
# Restore a stacked-etcd kubeadm control-plane node from a snapshot.
# Usage: etcd-restore.sh /var/backups/etcd/etcd-snapshot-XXXX.db [--yes]
# This stops the API server, so it causes downtime. Run as root on the control-plane node.
set -euo pipefail

SNAPSHOT="${1:-}"
CONFIRM="${2:-}"
MANIFESTS=/etc/kubernetes/manifests
PARKED=/etc/kubernetes/manifests.parked
DATA_DIR=/var/lib/etcd

[[ $EUID -eq 0 ]] || { echo "Run as root" >&2; exit 1; }
[[ -f "$SNAPSHOT" ]] || { echo "Usage: $0 <snapshot.db> [--yes]" >&2; exit 1; }

if [[ "$CONFIRM" != "--yes" ]]; then
  read -r -p "Restore $SNAPSHOT and replace $DATA_DIR? Type 'restore' to continue: " answer
  [[ "$answer" == "restore" ]] || { echo "Cancelled"; exit 1; }
fi

if command -v etcdutl >/dev/null; then
  RESTORE=(etcdutl snapshot restore)
else
  RESTORE=(env ETCDCTL_API=3 etcdctl snapshot restore)
fi

echo "1/5 Parking static pod manifests (stops the control plane)"
mkdir -p "$PARKED"
mv "$MANIFESTS"/*.yaml "$PARKED"/

echo "2/5 Waiting for etcd and the API server to stop"
for _ in $(seq 1 30); do
  if ! crictl ps 2>/dev/null | grep -qE 'etcd|kube-apiserver'; then
    break
  fi
  sleep 2
done

echo "3/5 Moving the old data directory aside"
backup_dir="${DATA_DIR}.bak-$(date +%Y%m%d-%H%M%S)"
mv "$DATA_DIR" "$backup_dir"
echo "    old data kept in $backup_dir"

echo "4/5 Restoring the snapshot"
"${RESTORE[@]}" "$SNAPSHOT" --data-dir "$DATA_DIR"

echo "5/5 Restoring the static pod manifests"
mv "$PARKED"/*.yaml "$MANIFESTS"/
rmdir "$PARKED"

echo "Done. Wait 1-2 minutes, then run: kubectl get nodes && kubectl get pods -A"
