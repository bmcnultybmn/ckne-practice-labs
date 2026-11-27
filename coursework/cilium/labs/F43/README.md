# F43 — Create a Gateway listener

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F43 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Create Gateway public, class cilium, HTTP listener on port 80.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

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
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

## Check

```bash
./coursework/cilium/lab.sh check F43
```

- Gateway configured

If a check fails, inspect the output and retry. 
