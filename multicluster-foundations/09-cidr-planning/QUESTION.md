# Lab 09 — Address space and routes

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 09`.

No application changes are required.

1. Inspect nodes and record each cluster's assigned node Pod CIDRs as comma-separated strings sorted lexically (if the CNI does not populate spec.podCIDR, record the empty values as returned).
2. Inspect the built-in Kubernetes Service ClusterIP in each cluster. Explain why a single ClusterIP does not reveal the whole Service CIDR.
3. Consider two hypothetical topology plans, independent of the actual lab addresses:

| Plan | A pod network | B pod network | A service network | B service network |
|---|---|---|---|---|
| 1 | 10.40.0.0/16 | 10.40.5.0/24 | 10.50.0.0/16 | 10.51.0.0/16 |
| 2 | 10.40.0.0/16 | 10.41.0.0/16 | 10.50.0.0/16 | 10.51.0.0/16 |

Pick the plan where all four ranges are non-overlapping. Explain why overlapping Pod CIDRs can cause ambiguous cross-cluster routing.

Evidence:

```text
A podCIDRs=<sorted comma-separated node Pod CIDRs>
B podCIDRs=<sorted comma-separated node Pod CIDRs>
plan=<1 or 2>
reason=<non-overlapping or overlapping>
```

[Docs: Cilium Cluster Mesh prerequisites](https://docs.cilium.io/en/stable/network/clustermesh/clustermesh/).

Run `bash lab.sh setup 09` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 09`; use `bash lab.sh path 09` to locate the evidence file where requested.
