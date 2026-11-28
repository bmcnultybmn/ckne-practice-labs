# D11 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns get svc custom-dns
kubectl -n ckne-dns get pods -l app=custom-dns
kubectl -n ckne-dns logs deploy/custom-dns --tail=30
kubectl -n ckne-dns get cm custom-dns -o yaml
kubectl -n kube-system get svc kube-dns
kubectl -n ckne-dns edit cm custom-dns
# In the forward . directive use the actual kube-dns ClusterIP on port 53.
kubectl -n ckne-dns rollout restart deploy/custom-dns
kubectl -n ckne-dns rollout status deploy/custom-dns
```

Compare the local Corefile's forward target with the real kube-dns Service. Query both resolvers explicitly using dig @IP.

`./coursework/dns/lab.sh check D11`

This fault is intentionally isolated from shared CoreDNS.
