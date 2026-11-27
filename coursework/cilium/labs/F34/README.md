# F34 — DNS-only egress

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F34 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Allow DNS but block HTTP from allowed. Create client-egress.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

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
        app: nonexistent
YAML
kubectl -n ckne-course apply -f /tmp/ckne-course-policy.yaml
```

## Check

```bash
./coursework/cilium/lab.sh check F34
```

- Policy exists
- DNS resolves
- HTTP blocked

If a check fails, inspect the output and retry. 
