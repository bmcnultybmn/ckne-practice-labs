# Reference solution

From the lab directory, with the lab environment selected:

```bash
k patch svc web --type=merge -p '{"spec":{"selector":{"app":"web"},"ports":[{"port":80,"targetPort":80,"protocol":"TCP"}]}}'
```

Run the checker again after resources converge.
