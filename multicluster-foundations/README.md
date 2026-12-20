# Multi-cluster Kubernetes foundations (10 hands-on labs)

Start here if kubeconfig, contexts, and cross-cluster troubleshooting are unfamiliar. These original labs use ordinary Kubernetes, **not Cilium Cluster Mesh**. You build the mental model first, then move to mesh.

## Setup once

You need a Linux Docker host with `docker`, `kind`, `kubectl`, and `curl`, enough disk/memory for two small single-node Kind clusters, and access to pull container images. A disposable VM with roughly 4 vCPU and 8 GB RAM is a reasonable starting point, not a guarantee. Don't run these on production clusters. This lightweight pair does not install Cilium.

From your lab host:

```bash
git clone https://github.com/bmcnultybmn/ckne-practice-labs.git
cd ckne-practice-labs/multicluster-foundations
bash bootstrap.sh kind --yes
source ./activate.sh
kubectl config get-contexts
```

If you already cloned the repo, run `git pull --ff-only` from its root instead. If you already have two **disposable** Kubernetes clusters, you can reuse them instead of Kind:

```bash
kubectl config get-contexts
# Substitute the actual values in the NAME column:
bash bootstrap.sh adopt "actual-context-A" "actual-context-B" --yes
source ./activate.sh
```

The optional adopt mode requires admin access to both clusters, connectivity from your host, and working DNS/image pulls on the clusters. NodePort and cross-cluster reachability can vary by networking environment. The labs do not require or configure a mesh. Existing contexts with conflicting cluster/user entry names may require renaming or using the fresh Kind setup. Details: [Kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/) and [kubeconfig documentation](https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/).

Both modes use a separate kubeconfig stored at `$HOME/.cache/ckne-multicluster` (or absolute path `$MC_STATE`); the original config is not modified. Keep that state private; it contains credentials. Each lab uses one disposable namespace named `ckne-mc-NN` on each cluster. Use a separate shell for these labs; exiting that shell restores your original shell environment.

## How to practise

```bash
bash lab.sh setup 01
cat 01-contexts/QUESTION.md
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
