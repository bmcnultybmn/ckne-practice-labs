# F36 — Observe forwarded flows

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F36 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Generate HTTP traffic from allowed and locate a FORWARDED flow.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --last 30 --verdict FORWARDED
```

## Check

```bash
./coursework/cilium/lab.sh check F36
```

- Real forwarded flow
- Verdict

If a check fails, inspect the output and retry. 
