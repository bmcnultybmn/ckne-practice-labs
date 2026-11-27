# F20 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course expose deployment web --name=alternate --port=8080 --target-port=80
```

Check again: `./coursework/cilium/lab.sh check F20`.
