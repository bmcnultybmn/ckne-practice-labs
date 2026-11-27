# F47 — Read agent metrics

**Guided practice**

## Start

From the repository root:
```bash
./coursework/cilium/lab.sh start F47 --yes
```

The fixture contains web, Service web and clients allowed/denied in ckne-course, except for changes explicitly described in the question. 

## Task

Scrape Cilium metrics from the agent hosting allowed. Save the scrape to coursework/cilium/.work/metrics.txt and enter a real Cilium metric name (without labels).

## Follow along

Run each command separately and inspect its output. For a YAML heredoc, paste the whole block; alternatively create the YAML in an editor and apply it.

```bash
# Terminal 1 (leave running):
kubectl -n kube-system port-forward ds/cilium 19962:9962
# Terminal 2 (repository root):
curl -fsS http://127.0.0.1:19962/metrics > coursework/cilium/.work/metrics.txt
head -30 coursework/cilium/.work/metrics.txt
```

## Check

```bash
./coursework/cilium/lab.sh check F47
```

- Metric exists in saved agent scrape

If a check fails, inspect the output and retry. 

Stop the port-forward with Ctrl+C when finished. The checker validates a saved metric sample, not its provenance.
