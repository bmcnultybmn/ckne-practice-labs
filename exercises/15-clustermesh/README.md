# Lab 15: Connect two clusters and discover a remote service

Environment: `multicluster` | Tutorial, not timed.

Enable ClusterMesh between ckne-mesh1 and ckne-mesh2. Make web globally shared so a client in cluster 1 reaches the backend in cluster 2 (cluster 1 has no local web pods).

## Completion checklist
- Global service in both clusters
- No local web pods in cluster one
- Remote service serves HTTP

Run `./lab.sh check 15` from the repository root.
This uses Cilium global Services; the Kubernetes MCS API is a related but separate topic. Two clusters require substantial memory. The mesh remains enabled after cleanup for reuse.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `multicluster`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Allow enough memory for two Kind clusters. Both contexts must exist; bootstrap builds separate CIDRs and cluster IDs, but connecting the mesh is your task.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env multicluster --yes
./lab.sh setup 15 --yes
./lab.sh question 15
./lab.sh check 15
./lab.sh shell 15
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl config get-contexts
kubectl --context kind-ckne-mesh1 get nodes -o wide
kubectl --context kind-ckne-mesh2 get nodes -o wide
cilium clustermesh status --context kind-ckne-mesh1
kubectl --context kind-ckne-mesh1 -n ckne-15 get pods,svc
kubectl --context kind-ckne-mesh2 -n ckne-15 get pods,svc
```

Compare service annotations and local/remote endpoints. Keep context explicit for each command; inspect mesh health and verify an HTTP request from the cluster-one client reaches cluster two. See the [ClusterMesh guide](https://docs.cilium.io/en/stable/network/clustermesh/setup/).

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 15 --verbose
./lab.sh hint 15
# Only if stuck, reveal the reference answer:
./lab.sh solution 15
# After completion, on the same disposable context:
./lab.sh cleanup 15 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 15 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
