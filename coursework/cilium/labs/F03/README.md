# F03 — Find the operator

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F03 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Identify the name of the Cilium operator Deployment.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n kube-system get deploy
```

## Check

```bash
./coursework/cilium/lab.sh check F03
```

- Operator deployment

If a check fails, inspect the output and retry. 
