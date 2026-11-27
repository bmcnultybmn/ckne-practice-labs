# F17 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get svc web
./coursework/cilium/lab.sh agent allowed cilium-dbg service list
```

Check again: `./coursework/cilium/lab.sh check F17`.
