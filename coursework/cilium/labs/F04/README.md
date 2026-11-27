# F04 — Find the Helm release

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F04 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the installed Helm release name for Cilium.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
helm list -n kube-system
```

## Check

```bash
./coursework/cilium/lab.sh check F04
```

- Helm release

If a check fails, inspect the output and retry. 
