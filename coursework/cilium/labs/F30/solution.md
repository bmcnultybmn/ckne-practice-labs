# F30 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: web-access
  namespace: ckne-course
spec:
  endpointSelector:
    matchLabels:
      app: web
  ingress:
  - fromEndpoints:
    - matchLabels:
        role: allowed
    toPorts:
    - ports:
      - port: "80"
        protocol: TCP
      rules:
        http:
        - method: "GET"
          path: "/"
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
kubectl -n ckne-course exec allowed -- curl -i http://web/
kubectl -n ckne-course exec allowed -- curl -i http://web/index.html
```

Check again: `./coursework/cilium/lab.sh check F30`.
