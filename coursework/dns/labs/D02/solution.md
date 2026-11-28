# D02 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- dig +search +short web A
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
# Substitute the actual cluster domain if it is not cluster.local:
kubectl -n ckne-dns exec deploy/client -- dig +short web.ckne-dns.svc.cluster.local A
kubectl -n ckne-dns get svc web
```

A ClusterIP Service resolves to its Service IP, not the backend pod IP.

`./coursework/dns/lab.sh check D02`
