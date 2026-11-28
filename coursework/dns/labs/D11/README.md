# D11 — Diagnose broken CoreDNS forwarding

**Difficulty:** Exam-style

## Start

```bash
./coursework/dns/lab.sh start D11 --yes
```

**Starting state:** A local CoreDNS resolver named custom-dns is running. Requests to this resolver for Kubernetes names fail; cluster DNS and the web Service are otherwise healthy.

## Task

Restore ordinary Kubernetes name resolution through custom-dns. Keep the local resolver and its ConfigMap, and do not modify kube-system DNS. Inspect CoreDNS logs, ConfigMap and Service.

## Check

```bash
./coursework/dns/lab.sh check D11
```

- Custom resolver retained
- Custom resolver forwards Service DNS
- Default DNS still healthy

If stuck: `./coursework/dns/lab.sh hint D11` or `./coursework/dns/lab.sh solution D11`.

**Note:** This fault is intentionally isolated from shared CoreDNS.
