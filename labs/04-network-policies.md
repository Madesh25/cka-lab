# Lab 4: network policies

Goal: default deny, then allow only frontend to backend on port 80.
This needs a CNI that enforces policy. The playbook installs Calico for that reason.

## Steps
```bash
kubectl apply -f manifests/networkpolicy/00-namespace-and-workloads.yaml
kubectl -n np-lab wait --for=condition=Ready pod --all --timeout=120s

# 1. Before any policy: everything works
kubectl -n np-lab exec frontend -- curl -s -m 3 -o /dev/null -w '%{http_code}\n' backend   # 200
kubectl -n np-lab exec other    -- curl -s -m 3 -o /dev/null -w '%{http_code}\n' backend   # 200

# 2. Default deny: everything breaks
kubectl apply -f manifests/networkpolicy/01-default-deny.yaml
kubectl -n np-lab exec frontend -- curl -s -m 3 backend || echo blocked

# 3. Allow DNS, then frontend to backend
kubectl apply -f manifests/networkpolicy/02-allow-dns-egress.yaml
kubectl apply -f manifests/networkpolicy/03-frontend-to-backend.yaml
kubectl -n np-lab exec frontend -- curl -s -m 3 -o /dev/null -w '%{http_code}\n' backend   # 200
kubectl -n np-lab exec other    -- curl -s -m 3 -o /dev/null -w '%{http_code}\n' backend   # blocked
```

## You pass when
Only `frontend` can reach `backend`. `other` times out.

## Questions
- Why did step 3 need a DNS egress rule?
- What is the difference between `podSelector` and `namespaceSelector` inside one `from` entry vs two entries?
- What does an empty `podSelector: {}` match?
