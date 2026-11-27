# F48 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n kube-system get cm cilium-config -o yaml | grep -i wireguard || true
```

Check again: `./coursework/cilium/lab.sh check F48`.
