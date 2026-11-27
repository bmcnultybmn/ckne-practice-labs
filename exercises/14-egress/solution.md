# Reference solution

From the lab directory, with the lab environment selected:

```bash
node=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$node" ckne-egress=true --overwrite
sed "s/TARGET_IP/$(cat target.txt)/g; s/LAB_NAMESPACE/$ns/g" policy.yaml | kubectl apply -f -
```

Run the checker again after resources converge.
Requires Docker access and external target reachability on Kind network; feature may depend on kernel capabilities. The policy is scoped to this lab namespace.
