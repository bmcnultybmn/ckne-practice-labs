# E12 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: public
  namespace: ckne-course
spec:
  gatewayClassName: cilium
  listeners:
  - name: http
    protocol: HTTP
    port: 80
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: ckne-course
spec:
  parentRefs:
  - name: public
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: web
      port: 80
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

Check again: `./coursework/cilium/lab.sh check E12`.
