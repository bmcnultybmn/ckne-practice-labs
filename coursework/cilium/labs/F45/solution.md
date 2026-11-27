# F45 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course describe httproute web-route
kubectl -n ckne-course edit httproute web-route
# Change backendRefs port to 80
```

Check again: `./coursework/cilium/lab.sh check F45`.
