# E10 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --verdict DROPPED --last 30
kubectl -n ckne-course edit cnp web-access
# set role: allowed
```

Check again: `./coursework/cilium/lab.sh check E10`.
