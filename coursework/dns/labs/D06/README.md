# D06 — Repair a missing Service (NXDOMAIN)

**Difficulty:** Easy troubleshooting

## Start

```bash
./coursework/dns/lab.sh start D06 --yes
```

**Starting state:** The web deployment and client exist but Service web has been deleted.

## Task

Find why web cannot be resolved. Restore Service web on TCP 80 targeting TCP 80 and verify DNS and HTTP from client.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- dig +search web A
kubectl -n ckne-dns get svc
kubectl -n ckne-dns get deploy,pods --show-labels
kubectl -n ckne-dns expose deploy web --port=80 --target-port=80
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- curl -I --max-time 5 http://web
```

## Check

```bash
./coursework/dns/lab.sh check D06
```

- Service selector and port correct
- DNS resolves
- HTTP works

If stuck: `./coursework/dns/lab.sh hint D06` or `./coursework/dns/lab.sh solution D06`.
