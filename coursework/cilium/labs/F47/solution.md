# F47 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
# Terminal 1 (leave running):
kubectl -n kube-system port-forward ds/cilium 19962:9962
# Terminal 2 (repository root):
curl -fsS http://127.0.0.1:19962/metrics > coursework/cilium/.work/metrics.txt
head -30 coursework/cilium/.work/metrics.txt
```

Check again: `./coursework/cilium/lab.sh check F47`.

Stop the port-forward with Ctrl+C when finished. The checker validates a saved metric sample, not its provenance.
