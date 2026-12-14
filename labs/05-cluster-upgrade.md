# Lab 5: cluster upgrade

Goal: upgrade the cluster by one minor version, first with Ansible, later by hand.

## Steps
1. Set `k8s_minor` in `group_vars/all.yml` to a version that is one minor behind the newest, then build the cluster (Lab 1).
2. Take a backup: `sudo ./scripts/etcd-backup.sh`
3. Deploy a workload with 3 replicas so you can watch the drain.
4. Run `ansible-playbook playbooks/upgrade.yml -e target_version=<next minor, full x.y.z>`
5. While it runs: `watch kubectl get nodes,pods -A`

## You pass when
- All nodes are `Ready` on the new version.
- The workload never dropped to zero replicas.

## Then repeat by hand
Reset the lab, rebuild it, and follow `runbooks/upgrade.md` command by command without the playbook.
