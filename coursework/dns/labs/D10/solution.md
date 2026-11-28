# D10 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns get svc web custom-dns
kubectl -n ckne-dns get cm custom-dns -o yaml
kubectl -n ckne-dns edit cm custom-dns
# Add a hosts block inside .:1053 using the actual web Service IP:
# hosts {
#     WEB_SERVICE_IP web.practice.test
#     fallthrough
# }
kubectl -n ckne-dns rollout restart deploy/custom-dns
kubectl -n ckne-dns rollout status deploy/custom-dns
# Substitute the actual custom-dns Service IP:
kubectl -n ckne-dns exec deploy/client -- dig @CUSTOM_DNS_IP web.practice.test A
```

CoreDNS hosts maps names to IPs; fallthrough allows the next plugin to handle other names. Use the custom resolver's Service IP explicitly.

`./coursework/dns/lab.sh check D10`

This uses an isolated CoreDNS replica rather than modifying cluster-wide DNS. The same Corefile concepts apply to kube-system CoreDNS.
