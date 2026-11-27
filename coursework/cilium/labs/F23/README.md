# F23 — Test HTTP

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F23 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Make a request from allowed to web and enter the status code.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl -I --max-time 5 http://web
```

## Check

```bash
./coursework/cilium/lab.sh check F23
```

- HTTP status

If a check fails, inspect the output and retry. 
