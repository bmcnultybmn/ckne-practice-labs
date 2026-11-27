# F42 — Find GatewayClass

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F42 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Identify the Cilium GatewayClass name.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl get gatewayclass
```

## Check

```bash
./coursework/cilium/lab.sh check F42
```

- GatewayClass

If a check fails, inspect the output and retry. 
