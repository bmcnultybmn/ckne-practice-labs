# F16 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get endpointslice -l kubernetes.io/service-name=web -o wide
```

Check again: `./coursework/cilium/lab.sh check F16`.
