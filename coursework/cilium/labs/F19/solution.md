# F19 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course expose deployment web --port=80 --target-port=80
kubectl -n ckne-course get svc web
```

Check again: `./coursework/cilium/lab.sh check F19`.
