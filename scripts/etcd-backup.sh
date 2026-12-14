#!/usr/bin/env bash
# Take an etcd snapshot on a kubeadm control-plane node and keep the newest N.
# Run as root on the control-plane node.
set -euo pipefail

BACKUP_DIR="${BACKUP_DIR:-/var/backups/etcd}"
ETCD_ENDPOINT="${ETCD_ENDPOINT:-https://127.0.0.1:2379}"
PKI_DIR="${PKI_DIR:-/etc/kubernetes/pki/etcd}"
KEEP="${KEEP:-7}"

if [[ $EUID -ne 0 ]]; then
  echo "Run as root" >&2
  exit 1
fi
command -v etcdctl >/dev/null || { echo "etcdctl not found (apt install etcd-client)" >&2; exit 1; }

mkdir -p "$BACKUP_DIR"
snapshot="$BACKUP_DIR/etcd-snapshot-$(date +%Y%m%d-%H%M%S).db"

ETCDCTL_API=3 etcdctl \
  --endpoints="$ETCD_ENDPOINT" \
  --cacert="$PKI_DIR/ca.crt" \
  --cert="$PKI_DIR/server.crt" \
  --key="$PKI_DIR/server.key" \
  snapshot save "$snapshot"

# Verify the snapshot. etcdutl is the current tool, etcdctl is the older fallback.
if command -v etcdutl >/dev/null; then
  etcdutl snapshot status "$snapshot" -w table
else
  ETCDCTL_API=3 etcdctl snapshot status "$snapshot" -w table
fi

# Keep only the newest $KEEP snapshots.
mapfile -t old < <(find "$BACKUP_DIR" -maxdepth 1 -name 'etcd-snapshot-*.db' -printf '%T@ %p\n' | sort -rn | tail -n +"$((KEEP + 1))" | cut -d' ' -f2-)
if ((${#old[@]} > 0)); then
  rm -f -- "${old[@]}"
fi

echo "Saved $snapshot"
