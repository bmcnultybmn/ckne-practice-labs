# Reference solution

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
  destinationCIDRs: [BRIDGE_CIDR]
  excludedCIDRs: [TARGET_B/32]
  egressGateway:
    nodeSelector:
      matchLabels:
        kubernetes.io/hostname: GATEWAY_HOST
```

Run `bash maps.sh > evidence.txt` and `bash check.sh`. Compare the source and gateway IPs in the BPF output with live pod IPs (kubectl get pods -o wide -n ckne-egress-revision). The external HTTP access logs are the data-plane proof; policy YAML or BPF entries alone are not.
