# F40 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course exec denied -- curl --max-time 5 http://web
./coursework/cilium/lab.sh agent denied hubble observe --from-pod ckne-course/denied --verdict DROPPED --last 30
```

Check again: `./coursework/cilium/lab.sh check F40`.
