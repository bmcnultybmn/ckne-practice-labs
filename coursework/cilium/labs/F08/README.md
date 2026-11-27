# F08 — Find the web pod IP

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F08 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the current web pod IP.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get pods -o wide
```

## Check

```bash
./coursework/cilium/lab.sh check F08
```

- Web pod IP

If a check fails, inspect the output and retry. 
