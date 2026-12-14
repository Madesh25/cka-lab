# Runbook: upgrade a kubeadm cluster by one minor version

Rules: one minor version at a time (1.33 to 1.34, never 1.33 to 1.35). Control plane first, then workers one by one. Take an etcd backup before you start.

The Ansible way: `ansible-playbook playbooks/upgrade.yml -e target_version=1.34.1`

The manual way is what the CKA exam asks for. Learn this one.

## 0. Before you start
```bash
sudo ./scripts/etcd-backup.sh
kubectl get nodes -o wide
```

## 1. Control plane node
```bash
# point apt at the new minor repo (edit /etc/apt/sources.list.d/kubernetes.list: v1.33 -> v1.34)
sudo apt-get update
sudo apt-cache madison kubeadm | head
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm='1.34.1-*'
sudo apt-mark hold kubeadm

sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.34.1

kubectl drain <cp-node> --ignore-daemonsets      # optional on a lab cluster
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -y kubelet='1.34.1-*' kubectl='1.34.1-*'
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
kubectl uncordon <cp-node>
```

## 2. Each worker (one at a time)
```bash
# from the control plane
kubectl drain <worker> --ignore-daemonsets --delete-emptydir-data

# on the worker
sudo apt-mark unhold kubeadm kubelet kubectl
sudo apt-get update
sudo apt-get install -y kubeadm='1.34.1-*'
sudo kubeadm upgrade node
sudo apt-get install -y kubelet='1.34.1-*' kubectl='1.34.1-*'
sudo apt-mark hold kubeadm kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet

# from the control plane
kubectl uncordon <worker>
```

## 3. Check
```bash
kubectl get nodes          # all Ready, all on the new version
kubectl get pods -A        # nothing stuck
```

## If it goes wrong
- `kubeadm upgrade apply` failed before changing anything: fix the error and rerun it.
- The API server will not come back: see `runbooks/troubleshooting.md`, "API server down".
- Last resort: restore the etcd snapshot with `scripts/etcd-restore.sh`.
