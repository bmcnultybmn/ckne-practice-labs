# Reference solution

From the lab directory, with the lab environment selected:

```bash
helm repo add cilium https://helm.cilium.io/ --force-update
helm upgrade --install cilium cilium/cilium -n kube-system --version 1.20.0 --set ipam.mode=kubernetes --set operator.replicas=1 --set kubeProxyReplacement=false --wait --timeout 8m
kubectl wait --for=condition=Ready node --all --timeout=180s
ready web
```

Run the checker again after resources converge.
Use only the dedicated bare cluster. Removing its CNI breaks connectivity until reinstalled.
