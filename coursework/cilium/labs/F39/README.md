# F39 — Filter by destination pod

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F39 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the web pod name and use it as a Hubble destination filter.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get pods -l app=web
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
# Replace WEB_POD with the actual name:
./coursework/cilium/lab.sh agent allowed hubble observe --to-pod ckne-course/WEB_POD --last 30
```

## Check

```bash
./coursework/cilium/lab.sh check F39
```

- Destination flow
- Destination

If a check fails, inspect the output and retry. 
