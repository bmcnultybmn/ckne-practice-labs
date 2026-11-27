# F22 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course describe svc web
kubectl -n ckne-course edit svc web
# Set targetPort to 80
```

Check again: `./coursework/cilium/lab.sh check F22`.
