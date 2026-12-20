# Multi-cluster Kubernetes foundations (10 hands-on labs)

Start here if kubeconfig, contexts, and cross-cluster troubleshooting are unfamiliar. These original labs use ordinary Kubernetes operations, **not Cilium Cluster Mesh** (the recommended environment already has Cilium installed). You build the mental model first, then move to mesh.

## START HERE — Killercoda (recommended)

**Environment:** [Killercoda CKNE course](https://killercoda.com/course/ckne) → **Playgrounds and Introduction → Playground ClusterMesh**. This is the two-cluster Cilium playground, not Playground Two Nodes (which is one cluster with two nodes). Use a fresh disposable session with course access. The two Kubernetes API servers already exist; there is no need to install Docker, Kind, Kubernetes or Cilium. Do not follow the playground's mesh connection exercise yet: the foundational labs require independent clusters and will create only their own namespaces, ordinary Deployments, Services and probes.

### 1. Download, initialise, and display lab 01

Paste the whole block into the playground's main terminal:

```bash
REPO="$HOME/ckne-practice-labs"
if [ -d "$REPO/.git" ]; then
  git -C "$REPO" pull --ff-only
else
  git clone https://github.com/bmcnultybmn/ckne-practice-labs.git "$REPO"
fi &&
cd "$REPO/multicluster-foundations" &&
bash setup-killercoda.sh --yes &&
source ./activate.sh &&
bash lab.sh setup 01 &&
bash lab.sh question 01
```

The setup detects the two contexts (the actual names from `kubectl config get-contexts`), verifies access and distinct cluster identities, and creates a private training kubeconfig. It sets shell variables `A` and `B` to the two context names, without assuming that they are called cluster1 or cluster2. No mesh is enabled or connected by this setup. Stop and read the diagnostic if it says BLOCKED; don't try to install Kind in this playground.

### 2. Check your answer, then start the next lab

```bash
bash lab.sh check 01
bash lab.sh cleanup 01 --yes
bash lab.sh setup 02
bash lab.sh question 02
```

Repeat with IDs 03–10. To see the solution for a lab only after attempting it: `bash lab.sh solution 02`.

### 3. If both clusters are not visible in the terminal

```bash
kubectl config get-contexts
```

If there are more than two contexts, explicitly choose the two training context **NAME** values:

```bash
bash setup-killercoda.sh --yes "actual-context-A" "actual-context-B"
source ./activate.sh
```

If there is only one context, use the playground's own instructions to locate the other kubeconfig or obtain both contexts in one terminal. Do not assume a node name, cluster entry or second terminal is a context. The setup stops rather than guessing, merging unrelated credentials or creating a second cluster. If both clusters are reachable but have overlapping kubeconfig entry names, resolve the conflicting entries before adoption. If the playground's underlying network blocks a NodePort test, see lab 07's solution and report the restriction; lab 08 explicitly accommodates differing cross-cluster reachability.

### Alternative — local disposable Ubuntu VM

Use this only if you cannot access the two-cluster playground. Start with a Linux VM (roughly 4 vCPU, 8 GB RAM, enough disk and image pull access). Root access and a working Docker daemon with privileged container support are required; these estimates do not guarantee readiness. A one-cluster Kubernetes playground is **not** sufficient. The repo's existing Ubuntu installer installs Docker, Kind, kubectl and some additional CLI tools, but does not install a CNI into the clusters. The foundation bootstrap creates two one-node Kubernetes clusters using default Kind networking, without Cilium.

On the fresh disposable Ubuntu VM:

```bash
sudo -i
apt-get update
apt-get install -y git
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs
bash environments/install-ubuntu.sh
cd multicluster-foundations
bash bootstrap.sh kind --yes
source ./activate.sh
bash lab.sh setup 01
bash lab.sh question 01
```

The two Kind clusters are named `ckne-found-east` and `ckne-found-west`. For another existing pair of disposable clusters use `bash setup-killercoda.sh --yes` after confirming the context list, or explicitly select both contexts. [Kind installation guide](https://kind.sigs.k8s.io/docs/user/quick-start/) · [Kubeconfig documentation](https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/).

Both approaches use a separate kubeconfig stored at `$HOME/.cache/ckne-multicluster` (or absolute path `$MC_STATE`); the original config is not modified. Keep that state private; it contains training credentials. Each lab uses one disposable namespace named `ckne-mc-NN` on each cluster. Use a separate shell for these labs; exiting that shell restores your original shell environment. Killercoda sessions are ephemeral; rerun the download and setup recipe in a fresh session.

## How to practise

```bash
bash lab.sh setup 01
bash lab.sh question 01
# Solve the question using kubectl. Avoid looking at solution.md first.
bash lab.sh check 01
bash lab.sh cleanup 01 --yes
# For the next lab:
bash lab.sh setup 02
```

Read each question and solve it before opening its solution. If a lab is partially set up, clean up its owned namespaces and rerun setup. The helper validates the two cluster identities and refuses to delete namespaces without the lab ownership label. Do not edit the lab scripts to make a check pass; fix the resources or collect the evidence.

| Lab | Topic | Goal |
|---|---|---|
| [01](01-contexts/QUESTION.md) | Kubeconfig and contexts | Identify the real API servers and cluster entries |
| [02](02-context-switching/QUESTION.md) | Switching and scaling | Change only the intended cluster |
| [03](03-resource-isolation/QUESTION.md) | Resource isolation | Same namespace, separate resources |
| [04](04-local-dns/QUESTION.md) | DNS and services | Same DNS name, independent backends |
| [05](05-endpoints/QUESTION.md) | EndpointSlice troubleshooting | Repair the service in only one cluster |
| [06](06-declarative-sync/QUESTION.md) | Desired state | Use the same clean manifest across clusters |
| [07](07-nodeport/QUESTION.md) | External service exposure | Reach the correct cluster's NodePort |
| [08](08-cross-cluster-diagnostics/QUESTION.md) | Cross-cluster traffic | Separate API access from data-plane access |
| [09](09-cidr-planning/QUESTION.md) | Network topology | Inspect Pod CIDRs and identify address overlap |
| [10](10-failover/QUESTION.md) | Failover and recovery | Prove local DNS does not automatically fail over |

Suggested first pass: 75–110 minutes excluding installation/image pulls; take as long as needed for understanding. Repeat 01–05 until you can do them without hints. The goal is to reason about cluster boundaries, not memorise a long script.

Each question includes a separate solution and a checker. Where a question requests written evidence, `bash lab.sh path NN` gives the answer file path. Checkers validate live state where practical; they cannot independently prove previously recorded events or learner-reported network observations.

### When you are finished

For adopted clusters, clean up only the exercise namespaces with the lab helper. **Never delete adopted clusters.**

For clusters created by `bootstrap.sh kind --yes`, and only if you are certain these two names are your disposable clusters:

```bash
kind delete cluster --name ckne-found-east
kind delete cluster --name ckne-found-west
```

Then remove your own lab state directory if you no longer need its evidence/config. To create a fresh pair after removal you will need to rerun bootstrap; if cluster creation failed halfway through, check the dedicated Kind names with `kind get clusters` before retrying.

### After these labs

You should be able to explain that Kubernetes API access, Pod IP routing, Service discovery, and failover are separate concerns. In real Cilium Cluster Mesh, consult the [version-specific setup requirements](https://docs.cilium.io/en/stable/network/clustermesh/clustermesh/) (including non-overlapping Pod CIDRs and network reachability). Then revisit the separate mesh exercise.
