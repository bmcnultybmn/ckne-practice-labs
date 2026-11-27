# F20 — Create an alternate Service port

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F20 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Expose web as Service alternate on 8080 targeting TCP 80.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course expose deployment web --name=alternate --port=8080 --target-port=80
```

## Check

```bash
./coursework/cilium/lab.sh check F20
```

- Alternate service
- HTTP works

If a check fails, inspect the output and retry. 
