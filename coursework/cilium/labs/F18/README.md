# F18 — Inspect BPF load balancing

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F18 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Locate the web Service IP in the agent's BPF load-balancer map.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get svc web
./coursework/cilium/lab.sh agent allowed cilium-dbg bpf lb list
```

## Check

```bash
./coursework/cilium/lab.sh check F18
```

- BPF service entry
- Service IP

If a check fails, inspect the output and retry. 
