# Solution — Maglev 02

Upgrade the existing release with `--reuse-values --set loadBalancer.algorithm=random --set bpf.lbAlgorithmAnnotation=true`. Ensure agents have restarted. Export or reconstruct the web Service manifest, remove server-generated fields, add annotation `service.cilium.io/lb-algorithm: maglev`, delete the old Service and create the new one. Do not merely annotate the running Service: the annotation is evaluated at creation time. Keep catalog unchanged.


Exact commands from the lab directory (setup has cached the current chart):

```bash
read -r uid q revision version < .maglev-state
helm upgrade cilium ".chart/cilium-$version.tgz" -n kube-system --reuse-values --set loadBalancer.algorithm=random --set bpf.lbAlgorithmAnnotation=true
kubectl -n kube-system rollout restart ds/cilium
kubectl -n kube-system rollout status ds/cilium --timeout=300s
```

Recreate only the web Service:

```bash
kubectl -n ckne-maglev delete svc web
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: ckne-maglev
  annotations:
    service.cilium.io/lb-algorithm: maglev
spec:
  type: NodePort
  externalTrafficPolicy: Cluster
  selector:
    app: web
  ports:
  - name: http
    port: 80
    targetPort: 80
    nodePort: 31081
    protocol: TCP
YAML
```

```bash
bash lab.sh check 02
bash lab.sh maps 02
```

Compare NodePort frontend IDs in the service list with Maglev lookup table IDs. A normal in-cluster or host curl does not prove consistent hashing.
