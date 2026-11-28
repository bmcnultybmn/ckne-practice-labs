# D03 — Resolve a Service in another namespace

**Difficulty:** Very easy

## Start

```bash
./coursework/dns/lab.sh start D03 --yes
```

**Starting state:** An additional Service remote exists in ckne-dns-other.

## Task

From client, resolve remote in the other namespace. Enter its Service IP. Compare a bare short name with a namespace-qualified name.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns-other get svc remote
kubectl -n ckne-dns exec deploy/client -- nslookup remote
kubectl -n ckne-dns exec deploy/client -- nslookup remote.ckne-dns-other
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
```

## Check

```bash
./coursework/dns/lab.sh check D03
```

- Namespace-qualified lookup works
- Answer matches remote Service IP

If stuck: `./coursework/dns/lab.sh hint D03` or `./coursework/dns/lab.sh solution D03`.
