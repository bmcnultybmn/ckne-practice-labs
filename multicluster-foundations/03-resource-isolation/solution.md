# Solution — isolation

```bash
kubectl --context "$A" -n ckne-mc-03 get deploy,svc,cm
kubectl --context "$B" -n ckne-mc-03 get deploy,svc,cm
kubectl --context "$B" -n ckne-mc-03 create deployment inventory --image=nginx:1.27-alpine
kubectl --context "$B" -n ckne-mc-03 expose deploy inventory --port=80 --target-port=80
kubectl --context "$B" -n ckne-mc-03 create cm site --from-literal=region=west
kubectl --context "$B" -n ckne-mc-03 rollout status deploy/inventory
```

Two clusters have separate Kubernetes API servers and stores. Namespaces are scoped to one cluster, not global.

Run `bash lab.sh check 03` to validate your work, then `bash lab.sh cleanup 03 --yes`.
