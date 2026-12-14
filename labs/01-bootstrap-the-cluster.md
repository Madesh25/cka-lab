# Lab 1: bootstrap the cluster with Ansible

Goal: three Ubuntu VMs (1 control plane, 2 workers) running a kubeadm cluster.

## Steps
1. Create 3 Ubuntu 22.04 or 24.04 VMs. Minimum 2 vCPU and 2 GB RAM each. They must reach each other and the internet.
2. Copy `inventory/hosts.ini.example` to `inventory/hosts.ini`. Set the IPs and the SSH user. The inventory names must equal the VM hostnames.
3. Check Ansible can reach them: `ansible all -m ping`
4. Run the playbook: `ansible-playbook site.yml`
5. SSH to the control plane and check: `kubectl get nodes -o wide`

## You pass when
- All 3 nodes show `Ready`.
- `kubectl get pods -A` shows Calico, CoreDNS, etcd, apiserver, scheduler and controller-manager Running.

## Questions to answer in your notes
- Why does kubeadm need swap off and the `br_netfilter` module?
- Why is `SystemdCgroup = true` set in containerd?
- Where do the static pod manifests live, and which pods are they?
- What does `kubeadm init` write to `/etc/kubernetes`?

## Reset
`ansible-playbook playbooks/reset.yml`, then run `site.yml` again.
