# Lab 10 — Simulate a multi-cluster outage

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 10`.

A is the primary cluster, B is the backup. Both independently serve `inventory` in `ckne-mc-10`. No shared discovery or failover controller is installed.

1. Verify the responses from both probes.
2. Simulate an outage in A by scaling inventory to zero. Wait for A's backend Pods to disappear.
3. Verify that A's probe cannot reach its local inventory Service, even though B remains working.
4. Access the backup explicitly using B's probe. Does the original local DNS name in A automatically use B?
5. Restore A to one replica and verify the original service recovers. B remains at one replica.
6. Write your observations to the evidence file:

```text
primary-before=<body>
primary-during=<unavailable or body>
backup=<body>
automatic-failover=<yes or no>
primary-after=<body>
```

Finally, name the additional abilities a real multi-cluster networking system needs: discovery of remote services, inter-cluster routing, and an explicit traffic/failover policy.

Run `bash lab.sh setup 10` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 10`; use `bash lab.sh path 10` to locate the evidence file where requested.
