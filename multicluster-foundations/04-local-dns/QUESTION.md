# Lab 04 — Same Service name, different backend

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 04`.

Both clusters have a Service `inventory` and Pod `probe` in `ckne-mc-04`. The two inventory instances produce different HTTP response bodies.

1. From each probe, resolve `inventory` with nslookup and call `http://inventory`.
2. Compare the returned Service IP with the ClusterIP in that cluster.
3. Save four lines in the evidence file:

```text
A ip=<A Service ClusterIP>
B ip=<B Service ClusterIP>
A response=<body from A>
B response=<body from B>
```

Explain whether the identical DNS name provides multi-cluster discovery automatically. The two IPs might even be identical in an adopted environment.

[Docs: DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/).

Run `bash lab.sh setup 04` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 04`; use `bash lab.sh path 04` to locate the evidence file where requested.
