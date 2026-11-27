# F21 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get pods --show-labels
kubectl -n ckne-course edit svc web
# Change spec.selector.app to web
```

Check again: `./coursework/cilium/lab.sh check F21`.
