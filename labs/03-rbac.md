# Lab 3: RBAC

Goal: give a service account read-only access to pods in one namespace and to nodes cluster-wide, and prove it.

## Steps
```bash
kubectl apply -f manifests/rbac/
SA=system:serviceaccount:rbac-lab:app-reader

kubectl auth can-i list pods   -n rbac-lab --as=$SA     # yes
kubectl auth can-i delete pods -n rbac-lab --as=$SA     # no
kubectl auth can-i list pods   -n default  --as=$SA     # no
kubectl auth can-i list nodes              --as=$SA     # yes
kubectl auth can-i list secrets -n rbac-lab --as=$SA    # no
```

## You pass when
All five answers match the comments.

## Do it the imperative way (exam speed)
Delete the objects and recreate them with only `kubectl create`:
```bash
kubectl create role pod-reader --verb=get,list,watch --resource=pods,pods/log -n rbac-lab
kubectl create rolebinding app-reader-pods --role=pod-reader --serviceaccount=rbac-lab:app-reader -n rbac-lab
kubectl create clusterrole node-reader --verb=get,list,watch --resource=nodes
kubectl create clusterrolebinding app-reader-nodes --clusterrole=node-reader --serviceaccount=rbac-lab:app-reader
```

## Extra
- Create a user certificate with the CSR API and bind it to the same role.
- Find who can delete pods cluster-wide: `kubectl get clusterrolebindings -o wide`.
