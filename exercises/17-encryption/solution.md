# Reference solution

From the lab directory, with the lab environment selected:

```bash
helm upgrade cilium cilium/cilium -n kube-system --version 1.20.0 --reuse-values --set encryption.enabled=true --set encryption.type=wireguard --wait --timeout 8m
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
```

Run the checker again after resources converge.
Cluster-wide change. Checker validates configuration, agent state and service reachability; it does not prove all packets are encrypted or node-level encryption. Use cross-node tcpdump/WireGuard counters as follow-up. Run on a disposable dedicated cluster.
