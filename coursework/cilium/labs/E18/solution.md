# E18 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
# In a second terminal:
kubectl -n kube-system port-forward ds/cilium 19962:9962
# In the first terminal:
curl -fsS http://127.0.0.1:19962/metrics > coursework/cilium/.work/metrics.txt
grep '^# TYPE .* counter' coursework/cilium/.work/metrics.txt | head
```

Check again: `./coursework/cilium/lab.sh check E18`.
