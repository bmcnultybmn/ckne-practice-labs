# F31 — Change HTTP path

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F31 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. Setup has prepared the scenario for you.

## Task

Change existing L7 policy to allow GET /index.html only.

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
kubectl -n ckne-course edit cnp web-access
# Change path from "/" to "/index.html"
```

## Check

```bash
./coursework/cilium/lab.sh check F31
```

- New path allowed
- Root denied

If a check fails, inspect the output and retry. 
