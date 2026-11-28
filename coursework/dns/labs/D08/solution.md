# D08 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- nslookup web
kubectl -n ckne-dns get deploy client -o yaml
kubectl -n ckne-dns edit deploy client
# Under spec.template.spec: set dnsPolicy: ClusterFirst and remove dnsConfig.
kubectl -n ckne-dns rollout status deploy/client
kubectl -n ckne-dns exec deploy/client -- nslookup web
```

If another pod resolves the same name, compare their resolver settings before blaming CoreDNS.

`./coursework/dns/lab.sh check D08`
