# F29 — Remove policy restriction

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F29 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Delete the existing web-access policy and prove both clients can connect.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course delete cnp web-access
```

## Check

```bash
./coursework/cilium/lab.sh check F29
```

- Policy absent
- Allowed
- Denied

If a check fails, inspect the output and retry. 
