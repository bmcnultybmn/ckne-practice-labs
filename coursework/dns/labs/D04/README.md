# D04 — Trace a DNS request to CoreDNS

**Difficulty:** Easy

## Start

```bash
./coursework/dns/lab.sh start D04 --yes
```

**Starting state:** Cluster DNS is healthy. No cluster-wide configuration changes are needed.

## Task

Find the cluster DNS Service, its backend endpoints, the CoreDNS pods and ConfigMap. Compare DNS over UDP and TCP. Enter the kube-dns Service IP.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n kube-system get svc kube-dns
kubectl -n kube-system get endpointslice -l kubernetes.io/service-name=kube-dns -o wide
kubectl -n kube-system get pods -l k8s-app=kube-dns -o wide
kubectl -n kube-system get cm coredns -o yaml
kubectl -n kube-system logs deployment/coredns --tail=20
kubectl -n ckne-dns exec deploy/client -- dig +search web A
kubectl -n ckne-dns exec deploy/client -- dig +tcp +search web A
```

## Check

```bash
./coursework/dns/lab.sh check D04
```

- CoreDNS Service exists
- UDP query works
- TCP query works
- Answer matches DNS Service IP

If stuck: `./coursework/dns/lab.sh hint D04` or `./coursework/dns/lab.sh solution D04`.

**Note:** Some clusters use NodeLocal DNSCache, so the pod's nameserver can differ from the kube-dns Service IP.
