# Reference solution

From the lab directory, with the lab environment selected:

```bash
sed "s/LAB_NAMESPACE/$ns/g" auth.yaml | k apply -f -
```

Run the checker again after resources converge.
Use sidecar-mode Istio playground with automatic injection; ambient mode requires a different setup. Some playgrounds use a different trust domain.
