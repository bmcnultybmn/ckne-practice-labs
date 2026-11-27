# F27 — Fix an ingress port

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F27 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Existing Cilium policy permits TCP 81. Fix it to TCP 80.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get cnp web-access -o yaml
kubectl -n ckne-course edit cnp web-access
# Change the port to "80"
```

## Check

```bash
./coursework/cilium/lab.sh check F27
```

- Port 80
- Allowed
- Denied

If a check fails, inspect the output and retry. 
