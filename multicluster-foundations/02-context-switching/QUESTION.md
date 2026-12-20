# Lab 02 — Scale the correct cluster

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 02`.

Both clusters have a Deployment named `inventory` in namespace `ckne-mc-02`, initially at one replica.

1. Make context A current.
2. Scale the Deployment in cluster B to three replicas without switching the current context.
3. Verify A still has one replica, B has three ready replicas, and the current context is still A.
4. Explain why `--cluster cluster1` is not a safe substitute for `--context`.

Do not change the Deployment in A.

Run `bash lab.sh setup 02` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 02`; use `bash lab.sh path 02` to locate the evidence file where requested.
