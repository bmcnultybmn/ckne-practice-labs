# Reference solution

From the lab directory, with the lab environment selected:

```bash
k expose deployment web --port=80; kubectl -n kube-system exec ds/cilium -- cilium-dbg status > status.txt
```

Run the checker again after resources converge.
Verification exercise, not a live migration from kube-proxy.
