# F40 — Find a dropped flow

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F40 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

A policy blocks denied. Generate a denied request and find the DROPPED verdict.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec denied -- curl --max-time 5 http://web
# Find the denied pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod denied -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- hubble observe --from-pod ckne-course/denied --verdict DROPPED --last 30
```

## Check

```bash
./coursework/cilium/lab.sh check F40
```

- Blocked request
- Drop observed

If a check fails, inspect the output and retry. 
