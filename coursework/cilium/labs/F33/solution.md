# F33 — reference solution

Run commands one at a time. For observation tasks enter the actual live value, not a memorised sample.

```bash
kubectl -n ckne-course get cnp client-egress -o yaml
kubectl -n ckne-course edit cnp client-egress
# Add the DNS rule below under spec.egress:
# - toEndpoints:
#     - matchLabels:
#         "k8s:io.kubernetes.pod.namespace": kube-system
#         "k8s:k8s-app": kube-dns
#     toPorts:
#     - ports:
#       - port: "53"
#         protocol: ANY
```

Check again: `./coursework/cilium/lab.sh check F33`.
