# F01 — Find Cilium

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F01 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the namespace of the Cilium DaemonSet.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl get ds -A
```

## Check

```bash
./coursework/cilium/lab.sh check F01
```

- Cilium namespace

If a check fails, inspect the output and retry. 
