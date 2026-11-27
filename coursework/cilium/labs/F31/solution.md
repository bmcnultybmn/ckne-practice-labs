# F31 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course edit cnp web-access
# Change path from "/" to "/index.html"
```

Check again: `./coursework/cilium/lab.sh check F31`.
