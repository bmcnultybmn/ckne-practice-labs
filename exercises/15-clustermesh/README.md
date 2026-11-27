# Lab 15: Connect two clusters and discover a remote service

Environment: `multicluster` | Tutorial, not timed.

Enable ClusterMesh between ckne-mesh1 and ckne-mesh2. Make web globally shared so a client in cluster 1 reaches the backend in cluster 2 (cluster 1 has no local web pods).

## Completion checklist
- Global service in both clusters
- No local web pods in cluster one
- Remote service serves HTTP

Run `./lab.sh check 15` from the repository root.
This uses Cilium global Services; the Kubernetes MCS API is a related but separate topic. Two clusters require substantial memory. The mesh remains enabled after cleanup for reuse.
