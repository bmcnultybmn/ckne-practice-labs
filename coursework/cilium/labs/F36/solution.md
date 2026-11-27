# F36 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
./coursework/cilium/lab.sh agent allowed hubble observe --from-pod ckne-course/allowed --last 30 --verdict FORWARDED
```

Check again: `./coursework/cilium/lab.sh check F36`.
