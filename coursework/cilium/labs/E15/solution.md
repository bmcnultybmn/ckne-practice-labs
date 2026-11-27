# E15 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 2 -subj /CN=web.ckne.test -addext subjectAltName=DNS:web.ckne.test -keyout /tmp/ckne-course.key -out /tmp/ckne-course.crt
kubectl -n ckne-course create secret tls web-tls --cert=/tmp/ckne-course.crt --key=/tmp/ckne-course.key
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: secure
  namespace: ckne-course
spec:
  gatewayClassName: cilium
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: web.ckne.test
    tls:
      mode: Terminate
      certificateRefs:
      - name: web-tls
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: web-route
  namespace: ckne-course
spec:
  parentRefs:
  - name: secure
  hostnames: [web.ckne.test]
  rules:
  - backendRefs:
    - name: web
      port: 80
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
# Remove temporary key and certificate after verification.
```

Check again: `./coursework/cilium/lab.sh check E15`.
