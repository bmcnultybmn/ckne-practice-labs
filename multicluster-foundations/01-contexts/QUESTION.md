# Lab 01 — Which cluster am I talking to?

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 01`.

Two independent clusters are available. The lab has already selected contexts A and B in the shell variables `$A` and `$B`.

1. Display the current context and all contexts. Identify the difference between the NAME, CLUSTER and AUTHINFO columns.
2. Find the API server address and node list for each context without changing the current context.
3. Prove these are distinct clusters by comparing the UID of the `kube-system` namespace on each.
4. Save six lines to the evidence file (replace the angle-bracketed placeholders):

```text
A context=<context NAME>
A cluster=<CLUSTER entry>
A uid=<kube-system UID>
B context=<context NAME>
B cluster=<CLUSTER entry>
B uid=<kube-system UID>
```

[Docs: kubeconfig contexts](https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/).

Run `bash lab.sh setup 01` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 01`; use `bash lab.sh path 01` to locate the evidence file where requested.
