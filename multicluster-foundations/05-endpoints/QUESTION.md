# Lab 05 — Troubleshoot only the broken cluster

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 05`.

The app is healthy in A, but `inventory` requests fail in B. Both use namespace `ckne-mc-05` and have a probe.

1. Establish which cluster is broken by making requests from each probe.
2. Check the Service and DNS resolution in B, then inspect EndpointSlices and Pod labels.
3. Fix the issue by changing only the Service in B.
4. Verify A is still working and B returns its local response.

Do not recreate the Deployments or manually create endpoints.

[Docs: EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/).

Run `bash lab.sh setup 05` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 05`; use `bash lab.sh path 05` to locate the evidence file where requested.
