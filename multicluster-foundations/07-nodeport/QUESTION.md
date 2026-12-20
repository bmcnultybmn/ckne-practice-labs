# Lab 07 — Expose only one cluster

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 07`.

Both clusters have an internal inventory Service in namespace `ckne-mc-07`.

1. Convert only B's Service into a NodePort. Let Kubernetes allocate the port.
2. Discover the InternalIP of the first node in B and the assigned NodePort.
3. Test that address from B's `probe` Pod. It must return B's response.
4. Verify A remains a ClusterIP Service and responds normally.
5. Save `B node=<InternalIP>` and `B nodeport=<port>` on separate lines.

Optionally test from your lab host if that node IP is routable. This does not imply it is public or reachable from A.

[Docs: Service types](https://kubernetes.io/docs/concepts/services-networking/service/#publishing-services-service-types).

Run `bash lab.sh setup 07` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 07`; use `bash lab.sh path 07` to locate the evidence file where requested.
