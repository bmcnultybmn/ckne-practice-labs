# F19 — Create a ClusterIP Service

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F19 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Create Service web on TCP 80 to target 80.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course expose deployment web --port=80 --target-port=80
kubectl -n ckne-course get svc web
```

## Check

```bash
./coursework/cilium/lab.sh check F19
```

- Service configuration
- HTTP works

If a check fails, inspect the output and retry. 
