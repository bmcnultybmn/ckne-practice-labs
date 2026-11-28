# D08 — Repair pod-specific DNS configuration

**Difficulty:** Intermediate

## Start

```bash
./coursework/dns/lab.sh start D08 --yes
```

**Starting state:** The client Deployment has a deliberately invalid DNS configuration. The peer debug pod and web Service remain healthy.

## Task

Compare DNS from client and peer. Repair client so it uses normal cluster DNS. Remove the incorrect explicit DNS settings and verify HTTP. Keep the Deployment.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- cat /etc/resolv.conf
kubectl -n ckne-dns exec peer -- nslookup web
kubectl -n ckne-dns get deploy client -o yaml
kubectl -n ckne-dns edit deploy client
# Under spec.template.spec: set dnsPolicy: ClusterFirst and remove dnsConfig.
kubectl -n ckne-dns rollout status deploy/client
kubectl -n ckne-dns exec deploy/client -- nslookup web
```

## Check

```bash
./coursework/dns/lab.sh check D08
```

- ClusterFirst restored
- Explicit DNS config removed
- DNS works
- HTTP works

If stuck: `./coursework/dns/lab.sh hint D08` or `./coursework/dns/lab.sh solution D08`.
