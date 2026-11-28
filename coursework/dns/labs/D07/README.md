# D07 — DNS resolves but HTTP fails

**Difficulty:** Easy troubleshooting

## Start

```bash
./coursework/dns/lab.sh start D07 --yes
```

**Starting state:** The web Service has the wrong selector; the deployment is healthy.

## Task

Diagnose why client cannot reach web. Prove DNS is healthy, then repair the existing Service selector and restore ready endpoints. Do not change CoreDNS.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- nslookup web
kubectl -n ckne-dns exec deploy/client -- curl --max-time 5 http://web
kubectl -n ckne-dns get svc web -o yaml
kubectl -n ckne-dns get pods --show-labels
kubectl -n ckne-dns get endpointslice -l kubernetes.io/service-name=web
kubectl -n ckne-dns edit svc web
# Set spec.selector.app to web.
```

## Check

```bash
./coursework/dns/lab.sh check D07
```

- DNS still resolves
- Service selector corrected
- Ready endpoints
- HTTP works

If stuck: `./coursework/dns/lab.sh hint D07` or `./coursework/dns/lab.sh solution D07`.
