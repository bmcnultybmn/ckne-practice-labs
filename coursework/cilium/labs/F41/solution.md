# F41 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course exec allowed -- curl --max-time 5 http://web
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --verdict DROPPED --last 30
kubectl -n ckne-course edit cnp web-access
# Set the source role to allowed
```

Check again: `./coursework/cilium/lab.sh check F41`.
