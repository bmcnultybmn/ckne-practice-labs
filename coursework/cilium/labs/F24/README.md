# F24 — Kubernetes ingress policy

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F24 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create NetworkPolicy web-access allowing role=allowed to web:80 only.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
cat > /tmp/ckne-course-policy.yaml <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: web-access
  namespace: ckne-course
spec:
  podSelector:
    matchLabels:
      app: web
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels:
          role: allowed
    ports:
    - protocol: TCP
      port: 80
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

## Check

```bash
./coursework/cilium/lab.sh check F24
```

- Policy exists
- Allowed
- Denied

If a check fails, inspect the output and retry. 
