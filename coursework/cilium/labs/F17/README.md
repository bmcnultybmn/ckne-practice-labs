# F17 — Inspect the Cilium service table

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F17 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the web Service frontend IP in the agent service table.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get svc web
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- cilium-dbg service list
```

## Check

```bash
./coursework/cilium/lab.sh check F17
```

- Service frontend present
- Frontend IP

If a check fails, inspect the output and retry. 
