# F16 — Find Service backend

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F16 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the backend IP in the web EndpointSlice.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get endpointslice -l kubernetes.io/service-name=web -o wide
```

## Check

```bash
./coursework/cilium/lab.sh check F16
```

- Backend IP

If a check fails, inspect the output and retry. 
