# F37 — Filter flows by namespace

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F37 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Observe traffic only involving ckne-course; enter the namespace.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
./coursework/cilium/lab.sh agent allowed hubble observe --namespace ckne-course --last 30
```

## Check

```bash
./coursework/cilium/lab.sh check F37
```

- Namespace flow
- Namespace

If a check fails, inspect the output and retry. 
