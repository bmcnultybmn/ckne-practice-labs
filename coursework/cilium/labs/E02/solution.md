# E02 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course expose deploy web --name=internal --port=8080 --target-port=80
kubectl -n ckne-course expose deploy web --name=external --type=NodePort --port=80 --target-port=80
kubectl -n ckne-course edit svc external
# set nodePort: 30081
```

Check again: `./coursework/cilium/lab.sh check E02`.
