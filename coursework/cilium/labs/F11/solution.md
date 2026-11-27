# F11 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get pods -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
```

Check again: `./coursework/cilium/lab.sh check F11`.
