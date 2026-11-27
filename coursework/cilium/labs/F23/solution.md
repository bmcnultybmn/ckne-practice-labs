# F23 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course exec allowed -- curl -I --max-time 5 http://web
```

Check again: `./coursework/cilium/lab.sh check F23`.
