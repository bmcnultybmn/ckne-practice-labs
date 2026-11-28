# D09 — Reference solution

Run from repository root; use actual live addresses where needed.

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

Check the policy's egress destinations and both DNS protocols.

`./coursework/dns/lab.sh check D09`

Requires a NetworkPolicy-enforcing CNI. DNS Service DNAT or NodeLocal DNSCache can alter which destination rules are needed. On those clusters, inspect the actual resolver address and allow its /32 on TCP/UDP 53 as needed, retaining the web rule.
