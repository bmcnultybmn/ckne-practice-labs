# D06 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- dig +search web A
kubectl -n ckne-dns get svc
kubectl -n ckne-dns get deploy,pods --show-labels
kubectl -n ckne-dns expose deploy web --port=80 --target-port=80
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- curl -I --max-time 5 http://web
```

NXDOMAIN means the queried name does not exist. Check Service existence and namespace before touching CoreDNS.

`./coursework/dns/lab.sh check D06`
