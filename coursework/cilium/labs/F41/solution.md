# F41 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course exec allowed -- curl --max-time 5 http://web
# Find the allowed pod's node and the Cilium agent on that node.
kubectl -n ckne-course get pod allowed -o wide
kubectl -n kube-system get pods -l k8s-app=cilium -o wide
# Replace the value with the Cilium pod name from the matching node.
CILIUM_POD=REPLACE_WITH_CILIUM_POD_NAME
kubectl -n kube-system exec "$CILIUM_POD" -c cilium-agent -- hubble observe --from-pod ckne-course/allowed --verdict DROPPED --last 30
kubectl -n ckne-course edit cnp web-access
# Set the source role to allowed
```

Check again: `./coursework/cilium/lab.sh check F41`.
