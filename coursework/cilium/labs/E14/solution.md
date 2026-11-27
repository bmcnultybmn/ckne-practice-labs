# E14 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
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
        value: /index.html
    backendRefs:
    - name: web
      port: 80
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

Check again: `./coursework/cilium/lab.sh check E14`.
