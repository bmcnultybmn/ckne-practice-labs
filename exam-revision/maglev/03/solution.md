# Solution — Maglev 03

100 × 40 = 4000; the smallest supported value above that is 4093. Upgrade with `--reuse-values --set loadBalancer.algorithm=maglev --set maglev.tableSize=4093 --set-string maglev.hashSeed=Y2tuZS1tYWdsZXYh`. Restart agents if necessary and wait for readiness. This is a fixed practice seed, not a production recommendation.


Exact commands from the lab directory (setup has cached the current chart):

```bash
read -r uid q revision version < .maglev-state
helm upgrade cilium ".chart/cilium-$version.tgz" -n kube-system --reuse-values --set loadBalancer.algorithm=maglev --set maglev.tableSize=4093 --set-string maglev.hashSeed=Y2tuZS1tYWdsZXYh
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
```

```bash
bash lab.sh check 03
bash lab.sh maps 03
```

Compare NodePort frontend IDs in the service list with Maglev lookup table IDs. A normal in-cluster or host curl does not prove consistent hashing.
