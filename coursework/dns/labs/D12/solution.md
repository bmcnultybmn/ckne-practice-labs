# D12 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- nslookup web
kubectl -n ckne-dns exec peer -- curl --max-time 5 http://web
kubectl -n ckne-dns get svc web -o yaml
kubectl -n ckne-dns get endpointslice -l kubernetes.io/service-name=web
kubectl -n ckne-dns edit deploy client
# Set dnsPolicy: ClusterFirst and remove dnsConfig.
kubectl -n ckne-dns edit svc web
# Set selector app: web and targetPort: 80.
kubectl -n ckne-dns rollout status deploy/client
```

Test DNS from both clients; then separate Service lookup from endpoint connectivity.

`./coursework/dns/lab.sh check D12`
