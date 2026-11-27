# Reference solution

From the lab directory, with the lab environment selected:

```bash
for c in kind-ckne-mesh1 kind-ckne-mesh2; do cilium clustermesh enable --context "$c" --service-type NodePort; done
for c in kind-ckne-mesh1 kind-ckne-mesh2; do cilium clustermesh status --context "$c" --wait; done
cilium clustermesh connect --context kind-ckne-mesh1 --destination-context kind-ckne-mesh2
for c in kind-ckne-mesh1 kind-ckne-mesh2; do kubectl --context "$c" -n "$ns" annotate svc web service.cilium.io/global=true --overwrite; done
```

Run the checker again after resources converge.
This uses Cilium global Services; the Kubernetes MCS API is a related but separate topic. Two clusters require substantial memory. The mesh remains enabled after cleanup for reuse.
