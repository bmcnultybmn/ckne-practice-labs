# Lab 15 — Connect two clusters and discover a remote service

**Environment:** `multicluster` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates ckne-15 in kind-ckne-mesh1 and kind-ckne-mesh2. Cluster one has an allowed client and web Service but no local web pods; cluster two has web deployment and Service.

From the repository root, with host tools installed:

```bash
./lab.sh env multicluster --yes
```


```bash
./lab.sh setup 15 --yes
kubectl config current-context
./lab.sh shell 15
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-15`. Use normal `kubectl -n ckne-15` outside that shell.

## 2. Your task

Connect the clusters and make the remote workload accessible through the local Service.

1. Enable ClusterMesh on both contexts and wait for both control planes to become ready.
2. Connect kind-ckne-mesh1 to kind-ckne-mesh2.
3. Make the existing web Service globally shared in both clusters using Cilium global Service configuration.
4. From allowed in cluster one, request http://web. Do not create any local web pods in cluster one.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl config get-contexts
kubectl --context kind-ckne-mesh1 -n ckne-15 get pods,svc
kubectl --context kind-ckne-mesh2 -n ckne-15 get pods,svc
cilium clustermesh status --context kind-ckne-mesh1
```

## 4. Check your progress

The automated checker evaluates:
- Global Service annotation in both clusters
- No local web pods in cluster one
- Remote Service serves HTTP

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 15 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 15
./lab.sh solution 15
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 15 --yes
# To restart instead:
# ./lab.sh reset 15 --yes
```

## Limitations and manual verification

Use explicit contexts. Two clusters need substantial memory; verify ClusterMesh health manually. See https://docs.cilium.io/en/stable/network/clustermesh/setup/. This uses Cilium global Services, not the MCS API. Mesh remains enabled after cleanup.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
