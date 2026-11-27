# F10 — Find its node CIDR

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F10 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the pod CIDR of the node hosting web.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get pods -o wide
kubectl get nodes -o custom-columns=NAME:.metadata.name,CIDR:.spec.podCIDR
```

## Check

```bash
./coursework/cilium/lab.sh check F10
```

- Node pod CIDR

If a check fails, inspect the output and retry. 
