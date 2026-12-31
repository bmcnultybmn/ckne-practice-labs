# Solution — Maglev 01

Use the existing release and chart version printed by setup. Upgrade it with `--reuse-values --set loadBalancer.algorithm=maglev`, then roll the Cilium agents if necessary. Run the checker and inspect the map output.


Exact commands from the lab directory (setup has cached the current chart):

```bash
read -r uid q revision version < .maglev-state
helm upgrade cilium ".chart/cilium-$version.tgz" -n kube-system --reuse-values --set loadBalancer.algorithm=maglev
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
```

```bash
bash lab.sh check 01
bash lab.sh maps 01
```

Compare NodePort frontend IDs in the service list with Maglev lookup table IDs. A normal in-cluster or host curl does not prove consistent hashing.
