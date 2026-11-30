# F35 — Hubble status

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F35 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Inspect the Hubble server on the allowed client's node. Enter the last word on the Healthcheck line (Ok on healthy versions); if output differs, use the actual value.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- hubble status
```

## Check

```bash
./coursework/cilium/lab.sh check F35
```

- Hubble status succeeds
- Healthcheck value

If a check fails, inspect the output and retry. 
