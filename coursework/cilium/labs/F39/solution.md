# F39 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get pods -l app=web
kubectl -n ckne-course exec allowed -- curl -s http://web >/dev/null
# Replace WEB_POD with the actual name:
./coursework/cilium/lab.sh agent allowed hubble observe --to-pod ckne-course/WEB_POD --last 30
```

Check again: `./coursework/cilium/lab.sh check F39`.
