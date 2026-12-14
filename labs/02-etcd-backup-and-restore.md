# Lab 2: etcd backup and restore

Goal: take a snapshot, destroy something, and bring it back.

## Steps
1. On the control plane, install the client: `sudo apt-get install -y etcd-client`
2. Create a marker: `kubectl create namespace before-backup`
3. Take the backup: `sudo ./scripts/etcd-backup.sh`
4. Break the cluster state: `kubectl delete namespace before-backup && kubectl create namespace after-backup`
5. Restore: `sudo ./scripts/etcd-restore.sh /var/backups/etcd/<snapshot>.db`
6. Wait 1-2 minutes, then: `kubectl get ns`

## You pass when
- `before-backup` exists again and `after-backup` is gone.

## Then do it by hand (the exam asks for this)
Write out the `etcdctl snapshot save` and `snapshot restore` commands from memory, with all four certificate flags. Check them against `scripts/etcd-backup.sh`.

## Questions
- Why does the restore script move the static pod manifests out first?
- What would you change for a cluster with an external etcd or 3 control planes?
