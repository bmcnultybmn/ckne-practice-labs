# Reference solution

From the lab directory, with the lab environment selected:

```bash
k patch networkpolicy web-ingress --type=merge -p '{"spec":{"ingress":[{"from":[{"podSelector":{"matchLabels":{"role":"allowed"}}}]}]}}'
```

Run the checker again after resources converge.
