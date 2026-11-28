# D09 — Repair DNS blocked by NetworkPolicy

**Difficulty:** Intermediate

## Start

```bash
./coursework/dns/lab.sh start D09 --yes
```

**Starting state:** A client egress NetworkPolicy allows web TCP 80 but omits DNS. Peer is unaffected.

## Task

Retain client-egress and the web TCP 80 rule. Permit client to contact cluster DNS over UDP and TCP port 53. Verify name resolution and HTTP. Do not remove the policy or change the client labels.

## Guided commands

Run each command separately and inspect the output. Substitute actual IPs wherever placeholders occur.

```bash
kubectl -n ckne-dns exec deploy/client -- dig +search +time=2 +tries=1 web A
kubectl -n ckne-dns exec peer -- nslookup web
kubectl -n ckne-dns get networkpolicy client-egress -o yaml
# Edit client-egress or apply the following equivalent complete YAML:
cat <<'YAML' | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: client-egress
  namespace: ckne-dns
spec:
  podSelector:
    matchLabels:
      role: client
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: web
    ports:
    - protocol: TCP
      port: 80
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML
kubectl -n ckne-dns exec deploy/client -- dig +tcp +search web A
kubectl -n ckne-dns exec deploy/client -- curl -I --max-time 5 http://web
```

## Check

```bash
./coursework/dns/lab.sh check D09
```

- Policy retained
- UDP DNS resolves
- TCP DNS resolves
- HTTP works

If stuck: `./coursework/dns/lab.sh hint D09` or `./coursework/dns/lab.sh solution D09`.

**Note:** Requires a NetworkPolicy-enforcing CNI. DNS Service DNAT or NodeLocal DNSCache can alter which destination rules are needed. On those clusters, inspect the actual resolver address and allow its /32 on TCP/UDP 53 as needed, retaining the web rule.
