# cka-lab

[![lint](https://github.com/Madesh25/cka-lab/actions/workflows/lint.yml/badge.svg)](https://github.com/Madesh25/cka-lab/actions/workflows/lint.yml)

A kubeadm cluster built with Ansible, plus the labs I use to practise for the Certified Kubernetes Administrator (CKA) exam: etcd backup and restore, RBAC, network policies, cluster upgrades and troubleshooting drills.

## What is in here

| Path | What it does |
|---|---|
| `site.yml`, `roles/` | Ansible roles that prepare Ubuntu nodes, install containerd and kubeadm, run `kubeadm init`, install Calico and join the workers |
| `playbooks/upgrade.yml` | Rolling minor-version upgrade: control plane first, then each worker (drain, upgrade, uncordon) |
| `playbooks/reset.yml` | Wipes kubeadm state so the lab can be rebuilt |
| `scripts/etcd-backup.sh` | etcd snapshot with verification and retention |
| `scripts/etcd-restore.sh` | etcd restore for a stacked-etcd control-plane node |
| `scripts/break.sh` | Breaks the cluster on purpose for troubleshooting practice |
| `manifests/rbac/`, `manifests/networkpolicy/` | Example RBAC objects and a default-deny network policy set |
| `runbooks/` | Upgrade and troubleshooting checklists |
| `labs/` | Six step-by-step labs, each with a "you pass when" check |

## Cluster layout

```
control_plane:  cp1            kubeadm init, etcd, API server
workers:        w1, w2         kubeadm join
CNI:            Calico         enforces NetworkPolicy
Runtime:        containerd     systemd cgroup driver
OS:             Ubuntu 22.04 / 24.04
```

## Quick start

```bash
cp inventory/hosts.ini.example inventory/hosts.ini   # edit IPs and user
ansible all -m ping
ansible-playbook site.yml
```

Then work through `labs/` in order.

## Requirements

- Ansible 2.14 or newer on your machine (only built-in modules are used)
- 3 Ubuntu VMs with 2 vCPU and 2 GB RAM each, SSH key access and sudo
- Internet access from the VMs (apt, `pkgs.k8s.io`, the Calico manifest)

Set `k8s_minor` in `group_vars/all.yml` to the version you want to practise on.

## Labs

1. [Bootstrap the cluster](labs/01-bootstrap-the-cluster.md)
2. [etcd backup and restore](labs/02-etcd-backup-and-restore.md)
3. [RBAC](labs/03-rbac.md)
4. [Network policies](labs/04-network-policies.md)
5. [Cluster upgrade](labs/05-cluster-upgrade.md)
6. [Troubleshooting drills](labs/06-troubleshooting-drills.md)

## What this project demonstrates

- Building a kubeadm cluster from scratch with Ansible: node preparation, containerd, `kubeadm init`, Calico and worker joins, all repeatable from one playbook.
- etcd operations: snapshots with verification and retention, and a full restore.
- Access control with RBAC, and pod traffic control with network policies (default deny, then explicit allows).
- Rolling cluster upgrades without dropping the running workload.
- Troubleshooting under time pressure: scripted failures fixed with written runbooks.

## What a successful run looks like

| Lab | You pass when |
|---|---|
| 1 Bootstrap | All 3 nodes are `Ready`; Calico, CoreDNS and the control-plane pods are `Running` |
| 2 etcd backup and restore | After the restore, `before-backup` exists again and `after-backup` is gone |
| 3 RBAC | All five `kubectl auth can-i` answers match the comments in the lab |
| 4 Network policies | Only `frontend` can reach `backend`; `other` times out |
| 5 Cluster upgrade | All nodes are `Ready` on the new version and the workload never drops to zero replicas |
| 6 Troubleshooting | Each `break.sh` scenario is found and fixed with `runbooks/troubleshooting.md`, about 6 minutes each |

## CI

Every push runs yamllint, ansible-lint, shellcheck and kubeconform. CI checks syntax and style only. It does not build a cluster.

## Safety

`reset.yml`, `etcd-restore.sh` and `break.sh` are destructive. Run them on lab VMs only.
