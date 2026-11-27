# F27 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get cnp web-access -o yaml
kubectl -n ckne-course edit cnp web-access
# Change the port to "80"
```

Check again: `./coursework/cilium/lab.sh check F27`.
