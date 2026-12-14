# Runbook: troubleshooting a kubeadm cluster

Work from the outside in: `kubectl` first, then the node, then the component.

## Node NotReady
```bash
kubectl describe node <node>        # look at Conditions and Events
ssh <node>
systemctl status kubelet
journalctl -u kubelet -n 100 --no-pager
systemctl status containerd
```
Common causes: kubelet stopped, wrong cgroup driver, swap turned back on, CNI not installed, disk full.

## Pod stuck in Pending
```bash
kubectl describe pod <pod>          # read the Events at the bottom
kubectl get nodes                   # any Ready nodes?
kubectl describe node <node> | grep -A5 Taints
kubectl -n kube-system get pods | grep scheduler
```
Common causes: no schedulable node (taints, cordon), not enough CPU or memory, PVC not bound, scheduler down.

## Pod in CrashLoopBackOff or ImagePullBackOff
```bash
kubectl logs <pod> --previous
kubectl describe pod <pod>
kubectl get events --sort-by=.lastTimestamp
```

## API server down (kubectl hangs or refuses)
`kubectl` cannot help you here. Go to the control-plane node.
```bash
sudo crictl ps -a | grep kube-apiserver
sudo crictl logs <container-id>
sudo journalctl -u kubelet -n 100 --no-pager
sudo cat /etc/kubernetes/manifests/kube-apiserver.yaml
```
Common causes: a typo or bad flag in the static pod manifest, an expired or wrong certificate, etcd down.
Static pod manifests live in `/etc/kubernetes/manifests`. The kubelet reapplies them within seconds of a change.

## Control plane component down (scheduler, controller-manager)
```bash
kubectl -n kube-system get pods
sudo crictl ps -a
sudo cat /etc/kubernetes/manifests/kube-scheduler.yaml
ls /etc/kubernetes/*.conf           # does every referenced file exist?
```

## etcd problems
```bash
sudo crictl ps -a | grep etcd
sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key endpoint health
```
If the data is damaged, restore with `scripts/etcd-restore.sh`.

## Certificates
```bash
sudo kubeadm certs check-expiration
sudo kubeadm certs renew all        # then restart the control-plane static pods
```

## DNS
```bash
kubectl -n kube-system get pods -l k8s-app=kube-dns
kubectl run dnstest --rm -it --image=busybox:1.36 --restart=Never -- nslookup kubernetes.default
kubectl -n kube-system logs -l k8s-app=kube-dns
```

## Service has no endpoints
```bash
kubectl get svc,endpoints <svc>
kubectl get pods --show-labels      # do the pod labels match the service selector?
```
