# F26 — Invert a source selector

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F26 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Allow denied instead of allowed by editing the existing Cilium policy.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course edit cnp web-access
# Change role: allowed to role: denied
```

## Check

```bash
./coursework/cilium/lab.sh check F26
```

- Denied client now allowed
- Allowed client now blocked

If a check fails, inspect the output and retry. 
