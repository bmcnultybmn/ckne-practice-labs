# F02 — Count the ready agents

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F02 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the number of Ready Cilium agents.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n kube-system get ds cilium
```

## Check

```bash
./coursework/cilium/lab.sh check F02
```

- Ready agent count

If a check fails, inspect the output and retry. 
