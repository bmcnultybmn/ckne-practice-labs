# E08 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: client-egress
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      role: allowed
  egress:
  - toEndpoints:
    - matchLabels:
        "k8s:io.kubernetes.pod.namespace": kube-system
        "k8s:k8s-app": kube-dns
    toPorts:
    - ports:
      - port: "53"
        protocol: ANY
  - toEndpoints:
    - matchLabels:
        app: web
    toPorts:
    - ports:
      - port: "80"
        protocol: TCP
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

Check again: `./coursework/cilium/lab.sh check E08`.
