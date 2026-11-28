# D07 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- curl --max-time 5 http://web
kubectl -n ckne-dns get svc web -o yaml
kubectl -n ckne-dns get pods --show-labels
kubectl -n ckne-dns get endpointslice -l kubernetes.io/service-name=web
kubectl -n ckne-dns edit svc web
# Set spec.selector.app to web.
```

A successful lookup does not prove a working backend. Inspect EndpointSlices.

`./coursework/dns/lab.sh check D07`
