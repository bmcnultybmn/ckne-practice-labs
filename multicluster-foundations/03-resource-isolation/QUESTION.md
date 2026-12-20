# Lab 03 — Same namespace, different resources

Namespace `ckne-mc-03` exists in both clusters. Only cluster A has `inventory` and ConfigMap `site`.

1. Discover resources in each cluster.
2. Create a separate Deployment `inventory` in B using image `nginx:1.27-alpine`, one replica.
3. Expose it with a ClusterIP Service `inventory` on port 80 to target port 80.
4. In B, create ConfigMap `site` containing `region=west`. In A, preserve `region=east` and all resources.
5. Explain why creating or changing a resource in B does not change A even with identical names.

Do not change anything in A.

Run `bash lab.sh setup 03` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 03`; use `bash lab.sh path 03` to locate the evidence file where requested.
