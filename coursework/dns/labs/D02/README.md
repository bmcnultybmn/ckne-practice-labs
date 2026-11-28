# D02 — Resolve short and full Service names

**Difficulty:** Very easy

## Start

```bash
./coursework/dns/lab.sh start D02 --yes
```

**Starting state:** Healthy client and web Service in ckne-dns.

## Task

Resolve web using its short name and full DNS name. Enter the IPv4 address returned by DNS.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- dig +search +short web A
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
# Substitute the actual cluster domain if it is not cluster.local:
kubectl -n ckne-dns exec deploy/client -- dig +short web.ckne-dns.svc.cluster.local A
kubectl -n ckne-dns get svc web
```

## Check

```bash
./coursework/dns/lab.sh check D02
```

- Short name resolves to Service IP
- FQDN resolves to same IP
- Answer matches DNS

If stuck: `./coursework/dns/lab.sh hint D02` or `./coursework/dns/lab.sh solution D02`.
