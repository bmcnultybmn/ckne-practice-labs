# E18 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
# Find the agent on the allowed client's node:
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Terminal for port-forward (replace with the matching agent name):
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system port-forward "pod/$CILIUM_POD" 19962:9962
# In the first terminal:
curl -fsS http://127.0.0.1:19962/metrics > coursework/cilium/.work/metrics.txt
grep '^# TYPE .* counter' coursework/cilium/.work/metrics.txt | head
```

Check again: `./coursework/cilium/lab.sh check E18`.
