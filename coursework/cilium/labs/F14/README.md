# F14 — Inspect endpoint state

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F14 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Enter the state of the allowed CiliumEndpoint.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get ciliumendpoint allowed -o yaml
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- cilium-dbg endpoint list
```

## Check

```bash
./coursework/cilium/lab.sh check F14
```

- Endpoint state

If a check fails, inspect the output and retry. 
