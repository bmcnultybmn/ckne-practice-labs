# F22 — Repair a target port

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F22 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Service web sends traffic to the wrong port. Restore HTTP.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course describe svc web
kubectl -n ckne-course edit svc web
# Set targetPort to 80
```

## Check

```bash
./coursework/cilium/lab.sh check F22
```

- Correct port
- HTTP works

If a check fails, inspect the output and retry. 
