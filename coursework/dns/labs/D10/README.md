# D10 — Configure a custom CoreDNS alias

**Difficulty:** Intermediate

## Start

```bash
./coursework/dns/lab.sh start D10 --yes
```

**Starting state:** A separate, namespace-local CoreDNS instance called custom-dns forwards queries to the healthy cluster DNS. The real kube-system CoreDNS is untouched.

## Task

Add an alias web.practice.test pointing to the existing web Service IP. Retain forwarding of ordinary Kubernetes names. Use the local custom-dns resolver to verify the new alias and existing DNS.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns get svc web custom-dns
kubectl -n ckne-dns get cm custom-dns -o yaml
kubectl -n ckne-dns edit cm custom-dns
# Add a hosts block inside .:1053 using the actual web Service IP:
# hosts {
#     WEB_SERVICE_IP web.practice.test
#     fallthrough
# }
kubectl -n ckne-dns rollout restart deploy/custom-dns
kubectl -n ckne-dns rollout status deploy/custom-dns
# Substitute the actual custom-dns Service IP:
kubectl -n ckne-dns exec deploy/client -- dig @CUSTOM_DNS_IP web.practice.test A
```

## Check

```bash
./coursework/dns/lab.sh check D10
```

- Alias resolves to web Service IP
- Ordinary DNS forwarded

If stuck: `./coursework/dns/lab.sh hint D10` or `./coursework/dns/lab.sh solution D10`.

**Note:** This uses an isolated CoreDNS replica rather than modifying cluster-wide DNS. The same Corefile concepts apply to kube-system CoreDNS.
