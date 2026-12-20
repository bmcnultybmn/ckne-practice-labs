# Reference solution

## Enable first

```bash
kubectl -n kube-system edit cm cilium-config
# Set enable-egress-gateway: "true" (retain enable-bpf-masquerade and kube-proxy-replacement)
kubectl -n kube-system rollout restart ds/cilium deploy/cilium-operator
kubectl -n kube-system rollout status ds/cilium
kubectl -n kube-system rollout status deploy/cilium-operator
```

Read environment.json and substitute the named values below with the actual values. The resource is cluster-scoped; do not include metadata.namespace. Apply with kubectl apply -f policy.yaml.

```yaml
apiVersion: cilium.io/v2
kind: CiliumEgressGatewayPolicy
metadata:
  name: ckne-egress-revision-main
spec:
  selectors:
  - podSelector:
      matchLabels:
        io.kubernetes.pod.namespace: ckne-egress-revision
        app: exporter
  destinationCIDRs: [0.0.0.0/0]
  excludedCIDRs: [POD_CIDR, SERVICE_CIDR]
  egressGateway:
    nodeSelector:
      matchLabels:
        kubernetes.io/hostname: GATEWAY_HOST
    egressIP: SECONDARY
```

Run `bash maps.sh > evidence.txt` and `bash check.sh`. Compare the source and gateway IPs in the BPF output with live pod IPs (kubectl get pods -o wide -n ckne-egress-revision). The external HTTP access logs are the data-plane proof; policy YAML or BPF entries alone are not.
