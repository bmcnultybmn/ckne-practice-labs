# Solution — outage and recovery

```bash
kubectl --context "$A" -n ckne-mc-10 exec probe -- wget -T 3 -qO- http://inventory
kubectl --context "$B" -n ckne-mc-10 exec probe -- wget -T 3 -qO- http://inventory
kubectl --context "$A" -n ckne-mc-10 scale deploy/inventory --replicas=0
# Wait for no inventory Pods to remain; if they are already gone, continue.
kubectl --context "$A" -n ckne-mc-10 get pods -l app=inventory
# Repeat until no Pods remain, then inspect EndpointSlices.
kubectl --context "$A" -n ckne-mc-10 get endpointslice -l kubernetes.io/service-name=inventory
kubectl --context "$A" -n ckne-mc-10 exec probe -- wget -T 3 -qO- http://inventory
# Expected failure above. B still works:
kubectl --context "$B" -n ckne-mc-10 exec probe -- wget -T 3 -qO- http://inventory
kubectl --context "$A" -n ckne-mc-10 scale deploy/inventory --replicas=1
kubectl --context "$A" -n ckne-mc-10 rollout status deploy/inventory
kubectl --context "$A" -n ckne-mc-10 exec probe -- wget -T 5 -qO- http://inventory
```

After observing the results, record east, unavailable, west, no, east respectively in the requested format. Making a request using B's context does not transparently reroute A's application. Ordinary Kubernetes does not automatically discover B's endpoints in A. A mesh can provide shared discovery and connectivity, but actual failover behaviour depends on its configuration.

**Next step:** revisit Cluster Mesh once you can explain each boundary without looking at the solutions.

Run `bash lab.sh check 10` to validate your work, then `bash lab.sh cleanup 10 --yes`.
