# Reference solution

From the lab directory, with the lab environment selected:

```bash
k apply -f solution.yaml; k wait --for=condition=Ready pod/dual --timeout=180s
```

Run the checker again after resources converge.
Multus thick installation and secondary plugin binaries need live validation; if bridge/host-local are absent install the standard CNI plugins on the lab nodes.
