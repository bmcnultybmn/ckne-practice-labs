# D04 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n kube-system get svc kube-dns
kubectl -n kube-system get endpointslice -l kubernetes.io/service-name=kube-dns -o wide
kubectl -n kube-system get pods -l k8s-app=kube-dns -o wide
kubectl -n kube-system get cm coredns -o yaml
kubectl -n kube-system logs deployment/coredns --tail=20
kubectl -n ckne-dns exec deploy/client -- dig +search web A
kubectl -n ckne-dns exec deploy/client -- dig +tcp +search web A
```

Read the kube-dns Service and endpoint output. Do not edit kube-system resources.

`./coursework/dns/lab.sh check D04`

Some clusters use NodeLocal DNSCache, so the pod's nameserver can differ from the kube-dns Service IP.
