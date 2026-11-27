# F13 — Read security identity

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F13 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the numeric security identity of allowed.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get ciliumendpoint allowed -o yaml
```

## Check

```bash
./coursework/cilium/lab.sh check F13
```

- Endpoint security identity

If a check fails, inspect the output and retry. 
