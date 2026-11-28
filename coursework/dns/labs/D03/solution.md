# D03 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns-other get svc remote
kubectl -n ckne-dns exec deploy/client -- nslookup remote
kubectl -n ckne-dns exec deploy/client -- nslookup remote.ckne-dns-other
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
```

Short names default to the client's own namespace. Use service.namespace or a full DNS name.

`./coursework/dns/lab.sh check D03`
