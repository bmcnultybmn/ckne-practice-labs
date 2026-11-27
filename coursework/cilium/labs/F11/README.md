# F11 — Find the Cilium agent for a node

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F11 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the Cilium agent pod running on the same node as web.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get pods -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
```

## Check

```bash
./coursework/cilium/lab.sh check F11
```

- Agent pod name

If a check fails, inspect the output and retry. 
