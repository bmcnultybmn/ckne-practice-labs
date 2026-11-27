# F05 — Read the chart version

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F05 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Read the deployed chart version, without the cilium- prefix.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
helm list -n kube-system
```

## Check

```bash
./coursework/cilium/lab.sh check F05
```

- Chart version

If a check fails, inspect the output and retry. 
