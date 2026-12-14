# Lab 6: troubleshooting drills

Use `scripts/break.sh` to break the cluster, then fix it with `runbooks/troubleshooting.md`. Set a timer: the exam gives you about 6 minutes per task.

Try each drill before you read its solution.

| Drill | Run on | Command |
|---|---|---|
| Worker goes NotReady | worker | `sudo ./scripts/break.sh kubelet-stopped` |
| kubectl stops answering | control plane | `sudo ./scripts/break.sh apiserver-bad-flag` |
| New pods stay Pending | control plane | `sudo ./scripts/break.sh scheduler-bad-path` |
| New pods stay Pending (other cause) | control plane | `sudo ./scripts/break.sh node-tainted` |

## Solutions (spoilers)

**kubelet-stopped**: `sudo systemctl enable --now kubelet`. Node returns to Ready.

**apiserver-bad-flag**: the API server pod crash-loops, so use `crictl`. Run `sudo crictl ps -a | grep apiserver`, read `crictl logs`, then remove the bad flag from `/etc/kubernetes/manifests/kube-apiserver.yaml` (the original is saved at `/root/kube-apiserver.yaml.orig`). The kubelet restarts the pod by itself.

**scheduler-bad-path**: `kubectl -n kube-system describe pod kube-scheduler-<node>` and the logs show the missing file. Fix the path in `/etc/kubernetes/manifests/kube-scheduler.yaml`.

**node-tainted**: `kubectl describe pod <pending>` shows the taint in Events. Remove it with `kubectl taint nodes --all drill-`.

## Write down
For each drill: the symptom, the command that found the cause, and the fix. These notes are the proof of this lab.
