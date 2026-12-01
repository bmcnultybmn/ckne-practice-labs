# E05 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: web-deny
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      app: web
  ingress:
  - fromEntities:
    - all
  ingressDeny:
  - fromEndpoints:
    - matchLabels:
        role: denied
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

Check again: `./coursework/cilium/lab.sh check E05`.
