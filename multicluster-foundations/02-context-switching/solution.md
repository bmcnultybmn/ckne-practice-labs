# Solution — switching

```bash
kubectl config get-contexts
kubectl config use-context "$A"
kubectl --context "$B" -n ckne-mc-02 scale deploy/inventory --replicas=3
kubectl --context "$B" -n ckne-mc-02 rollout status deploy/inventory
kubectl --context "$A" -n ckne-mc-02 get deploy,pods
kubectl --context "$B" -n ckne-mc-02 get deploy,pods
kubectl config current-context
```

Use the actual context names from the NAME column. Avoid relying on a guessed name or an implicit context during changes.

Run `bash lab.sh check 02` to validate your work, then `bash lab.sh cleanup 02 --yes`.
