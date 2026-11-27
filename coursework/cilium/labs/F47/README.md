# F47 — Read agent metrics

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F47 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Scrape Cilium metrics from the agent hosting allowed. Enter a real Cilium metric name from the scrape (without labels).

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
./coursework/cilium/lab.sh agent allowed curl -fsS http://127.0.0.1:9962/metrics | head -30
# If curl is not installed inside the agent, forward its metrics port:
# kubectl -n kube-system port-forward ds/cilium 19962:9962
# curl -fsS http://127.0.0.1:19962/metrics | head -30
```

## Check

```bash
./coursework/cilium/lab.sh check F47
```

- Metric exists in live scrape

If a check fails, inspect the output and retry. 
