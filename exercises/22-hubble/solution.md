# Reference solution

From the lab directory, with the lab environment selected:

```bash
http allowed http://web >/dev/null
blocked_http denied http://web || true
for pod in $(kubectl -n kube-system get pod -l k8s-app=cilium -o name); do kubectl -n kube-system exec "$pod" -- hubble observe --namespace "$ns" --last 100 || true; done > flows.txt
```

Run the checker again after resources converge.
Hubble text evidence checks are pattern-based; they do not establish provenance. Review actual source/destination identities and verdicts.
