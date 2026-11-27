# F47 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
./coursework/cilium/lab.sh agent allowed curl -fsS http://127.0.0.1:9962/metrics | head -30
# If curl is not installed inside the agent, forward its metrics port:
# kubectl -n kube-system port-forward ds/cilium 19962:9962
# curl -fsS http://127.0.0.1:19962/metrics | head -30
```

Check again: `./coursework/cilium/lab.sh check F47`.
