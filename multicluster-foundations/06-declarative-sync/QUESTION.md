# Lab 06 — Synchronise desired state

**Environment:** [Killercoda CKNE → Playground ClusterMesh](https://killercoda.com/course/ckne). Use the [one-time setup instructions](../README.md#start-here--killercoda-recommended) first; then run `bash lab.sh setup 06`.

Both clusters have a ConfigMap `settings` in `ckne-mc-06`, but values differ.

1. Inspect both existing ConfigMaps.
2. Write a clean manifest that sets `mode=active` and `version=v2`, without copying server-generated resource metadata.
3. Apply the same manifest to A and B using explicit contexts.
4. Verify the values in both, then record `contexts=A,B` in your evidence file.

Do not copy a live YAML dump including UID, resourceVersion, or managedFields. This models manual multi-cluster reconciliation, not GitOps automation.

Run `bash lab.sh setup 06` from the course directory before attempting this lab (after activating the training kubeconfig). When done, run `bash lab.sh check 06`; use `bash lab.sh path 06` to locate the evidence file where requested.
