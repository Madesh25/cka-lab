#!/usr/bin/env bash
# Troubleshooting drills. Breaks something on purpose so you can practise fixing it.
# Run as root on the node named in each scenario. Lab VMs only.
# Solutions are in labs/06-troubleshooting-drills.md (read them AFTER you try).
set -euo pipefail

scenario="${1:-}"

case "$scenario" in
  kubelet-stopped) # run on a worker
    systemctl stop kubelet
    systemctl disable kubelet
    echo "Broken: kubelet stopped and disabled. Node will go NotReady."
    ;;
  apiserver-bad-flag) # run on the control plane
    cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.orig
    sed -i 's|- kube-apiserver|- kube-apiserver\n    - --this-flag-does-not-exist=true|' /etc/kubernetes/manifests/kube-apiserver.yaml
    echo "Broken: bad flag added to kube-apiserver. kubectl will stop answering."
    ;;
  scheduler-bad-path) # run on the control plane
    sed -i 's|/etc/kubernetes/scheduler.conf|/etc/kubernetes/scheduler-missing.conf|g' /etc/kubernetes/manifests/kube-scheduler.yaml
    echo "Broken: scheduler points at a missing kubeconfig. New pods will stay Pending."
    ;;
  node-tainted) # run on the control plane
    kubectl --kubeconfig /etc/kubernetes/admin.conf taint nodes --all drill=broken:NoSchedule --overwrite
    echo "Broken: every node tainted drill=broken:NoSchedule. New pods will stay Pending."
    ;;
  *)
    echo "Usage: $0 {kubelet-stopped|apiserver-bad-flag|scheduler-bad-path|node-tainted}" >&2
    exit 1
    ;;
esac
