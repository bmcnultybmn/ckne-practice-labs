# D05 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns expose deployment web --name=web-headless --cluster-ip=None --port=80
kubectl -n ckne-dns get svc web-headless
kubectl -n ckne-dns get pods -l app=web -o wide
kubectl -n ckne-dns exec deploy/client -- dig +search +short web-headless A
```

A headless Service has clusterIP: None. Its DNS answers are ready backend addresses.

`./coursework/dns/lab.sh check D05`
