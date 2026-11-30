# F36 — Observe forwarded flows

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F36 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Generate HTTP traffic from allowed and locate a FORWARDED flow.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- hubble observe --from-pod ckne-course/allowed --last 30 --verdict FORWARDED
```

## Check

```bash
./coursework/cilium/lab.sh check F36
```

- Real forwarded flow
- Verdict

If a check fails, inspect the output and retry. 
