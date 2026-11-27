# F21 — Repair a selector

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F21 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Service web has the wrong selector. Restore HTTP.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get pods --show-labels
kubectl -n ckne-course edit svc web
# Change spec.selector.app to web
```

## Check

```bash
./coursework/cilium/lab.sh check F21
```

- Correct selector
- HTTP works

If a check fails, inspect the output and retry. 
