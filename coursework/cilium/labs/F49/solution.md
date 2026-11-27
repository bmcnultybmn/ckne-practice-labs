# F49 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl api-resources | grep -Ei 'ciliumbgp|ciliumegressgateway'
kubectl get crd | grep -Ei 'ciliumbgp|ciliumegressgateway'
```

Check again: `./coursework/cilium/lab.sh check F49`.
