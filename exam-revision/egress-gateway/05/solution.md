# Reference solution

## Diagnose

Inspect `kubectl get ciliumegressgatewaypolicy ckne-egress-revision-main -o yaml`, `kubectl get nodes --show-labels`, and the pod labels. The installed policy selects the wrong namespace/app combination and a node label that matches no node. Replace precisely those values. Do not change the already assigned egress IP.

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
  destinationCIDRs: [TARGET_A/32]
  egressGateway:
    nodeSelector:
      matchLabels:
        kubernetes.io/hostname: GATEWAY_HOST
    egressIP: SECONDARY
```

Run `bash maps.sh > evidence.txt` and `bash check.sh`. Compare the source and gateway IPs in the BPF output with live pod IPs (kubectl get pods -o wide -n ckne-egress-revision). The external HTTP access logs are the data-plane proof; policy YAML or BPF entries alone are not.
