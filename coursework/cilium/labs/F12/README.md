# F12 — Find a CiliumEndpoint

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F12 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Find the CiliumEndpoint name for the allowed client.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course get ciliumendpoints
```

## Check

```bash
./coursework/cilium/lab.sh check F12
```

- Endpoint name

If a check fails, inspect the output and retry. 
