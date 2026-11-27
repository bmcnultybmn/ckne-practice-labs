# F30 — HTTP method and path policy

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F30 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Allow GET / from allowed using Cilium L7 policy web-access. GET /index.html must return 403.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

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

## Check

```bash
./coursework/cilium/lab.sh check F30
```

- Policy exists
- GET / allowed
- Other path denied

If a check fails, inspect the output and retry. 
