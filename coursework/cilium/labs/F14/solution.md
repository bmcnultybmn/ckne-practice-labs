# F14 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get ciliumendpoint allowed -o yaml
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- cilium-dbg endpoint list
```

Check again: `./coursework/cilium/lab.sh check F14`.
