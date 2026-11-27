# F38 — Filter by source pod

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F38 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Generate HTTP from allowed and filter Hubble by the source pod; enter the source pod name.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --last 30
```

## Check

```bash
./coursework/cilium/lab.sh check F38
```

- Source flow
- Source

If a check fails, inspect the output and retry. 
