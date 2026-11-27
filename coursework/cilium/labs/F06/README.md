# F06 — Read IPAM mode

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F06 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the configured Cilium IPAM mode.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n kube-system get cm cilium-config -o yaml | grep 'ipam:'
```

## Check

```bash
./coursework/cilium/lab.sh check F06
```

- IPAM mode

If a check fails, inspect the output and retry. 
