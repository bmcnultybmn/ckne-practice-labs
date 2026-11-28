# D01 — Reference solution

Run from repository root; use actual live addresses where needed.

```bash
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
```

Nameserver is the DNS server address; search domains expand short names.

`./coursework/dns/lab.sh check D01`
