# D01 — Inspect a pod's DNS settings

**Difficulty:** Very easy

## Start

```bash
./coursework/dns/lab.sh start D01 --yes
```

**Starting state:** Healthy web Service and a diagnostic Deployment called client and a peer Pod.

## Task

Inside client, inspect /etc/resolv.conf. Enter the first nameserver IP and then the first search domain when the checker prompts.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
```

## Check

```bash
./coursework/dns/lab.sh check D01
```

- Nameserver IP
- Search domain

If stuck: `./coursework/dns/lab.sh hint D01` or `./coursework/dns/lab.sh solution D01`.
