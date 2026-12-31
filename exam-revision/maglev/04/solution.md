# Solution — Maglev 04

```bash
kubectl -n ckne-maglev get pods --show-labels
kubectl -n ckne-maglev get svc web -o yaml
kubectl -n ckne-maglev get endpointslice -l kubernetes.io/service-name=web
bash lab.sh maps 04
kubectl -n ckne-maglev patch svc web --type=json -p '[{"op":"replace","path":"/spec/selector","value":{"app":"web"}}]'
```

Wait until three ready endpoints appear and check NodePort connectivity. Then:

```bash
bash lab.sh maps 04 > before.txt
kubectl -n ckne-maglev scale deployment/web --replicas=2
kubectl -n ckne-maglev rollout status deployment/web
kubectl -n ckne-maglev get endpointslice -l kubernetes.io/service-name=web -o wide
# Wait for two ready endpoints, then:
bash lab.sh maps 04 > after.txt
echo 'Maglev deterministically rebuilds the lookup table after backend removal, minimizing reassignments of buckets associated with surviving backends.' > answer.txt
bash lab.sh check 04
```

Inspect the service IDs and Maglev entries on each agent. Snapshot evidence is qualitative; do not infer a quantitative remapping rate from normal curl requests.
