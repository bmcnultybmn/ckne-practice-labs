# F41 — Repair policy using Hubble

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F41 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

The allowed client is blocked. Observe a drop, then fix web-access so only allowed succeeds.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl --max-time 5 http://web
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --verdict DROPPED --last 30
kubectl -n ckne-course edit cnp web-access
# Set the source role to allowed
```

## Check

```bash
./coursework/cilium/lab.sh check F41
```

- Allowed
- Denied
- Policy exists

If a check fails, inspect the output and retry. 
