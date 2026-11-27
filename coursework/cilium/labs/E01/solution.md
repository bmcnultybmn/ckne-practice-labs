# E01 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course edit svc web
# selector app: web; targetPort: 80
```

Check again: `./coursework/cilium/lab.sh check E01`.
