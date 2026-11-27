# F50 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl explain ciliumnetworkpolicy.spec.egress.toFQDNs
kubectl explain ciliumnetworkpolicy.spec.egress.toPorts.rules.dns
```

Check again: `./coursework/cilium/lab.sh check F50`.
