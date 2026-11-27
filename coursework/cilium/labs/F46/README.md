# F46 — Read Gateway route status

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F46 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Gateway and route are provided. Identify whether web-route is Accepted (True or False).

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course describe httproute web-route
```

## Check

```bash
./coursework/cilium/lab.sh check F46
```

- Route accepted
- Condition

If a check fails, inspect the output and retry. 
