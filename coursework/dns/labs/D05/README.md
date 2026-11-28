# D05 — Understand headless Service DNS

**Difficulty:** Easy

## Start

```bash
./coursework/dns/lab.sh start D05 --yes
```

**Starting state:** Web is a healthy Deployment. The ordinary web Service exists.

## Task

Create an additional headless Service called web-headless, selecting web on TCP 80. Verify its DNS answer is the actual pod IP rather than a virtual Service IP.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns expose deployment web --name=web-headless --cluster-ip=None --port=80
kubectl -n ckne-dns get svc web-headless
kubectl -n ckne-dns get pods -l app=web -o wide
kubectl -n ckne-dns exec deploy/client -- dig +search +short web-headless A
```

## Check

```bash
./coursework/dns/lab.sh check D05
```

- Headless Service configured
- DNS returns backend pod IP

If stuck: `./coursework/dns/lab.sh hint D05` or `./coursework/dns/lab.sh solution D05`.
