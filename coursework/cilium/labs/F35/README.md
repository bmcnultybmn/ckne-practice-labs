# F35 — Hubble status

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F35 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Inspect the Hubble server on the allowed client's node. Enter the word status printed after Healthcheck (Ok on healthy versions); if output differs, use the actual value.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
./coursework/cilium/lab.sh agent allowed hubble status
```

## Check

```bash
./coursework/cilium/lab.sh check F35
```

- Hubble status succeeds
- Healthcheck value

If a check fails, inspect the output and retry. 
