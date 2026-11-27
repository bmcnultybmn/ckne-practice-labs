# E20 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course edit svc web
# app: web and targetPort: 80
kubectl -n ckne-course edit cnp web-access
# role: allowed and port: "80"
```

Check again: `./coursework/cilium/lab.sh check E20`.
