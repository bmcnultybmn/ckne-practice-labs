# F45 — Repair HTTPRoute backend

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F45 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Route web-route has target port 81. Fix it to 80.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course describe httproute web-route
kubectl -n ckne-course edit httproute web-route
# Change backendRefs port to 80
```

## Check

```bash
./coursework/cilium/lab.sh check F45
```

- Backend port
- Gateway class and listener
- HTTPRoute accepted
- Gateway serves HTTP

If a check fails, inspect the output and retry. 
