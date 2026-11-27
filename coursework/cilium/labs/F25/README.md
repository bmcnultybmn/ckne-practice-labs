# F25 — Cilium ingress policy

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F25 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create the equivalent CiliumNetworkPolicy web-access.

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
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

## Check

```bash
./coursework/cilium/lab.sh check F25
```

- Cilium policy exists
- Allowed
- Denied

If a check fails, inspect the output and retry. 
