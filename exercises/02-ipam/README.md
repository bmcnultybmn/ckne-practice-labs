# Lab 02 — Inspect IPAM and validate Pod CIDRs

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The Cilium cluster is already running. Setup creates namespace ckne-02 and the web deployment; no changes to cluster networking are needed.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 02 --yes
kubectl config current-context
./lab.sh shell 02
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-02`. Use normal `kubectl -n ckne-02` outside that shell.

## 2. Your task

Record the real IPAM and addressing information for the existing workload.

1. Identify Cilium's configured IPAM mode.
2. Identify the IPv4 pod CIDR of the first worker returned by `kubectl get nodes -l '!node-role.kubernetes.io/control-plane'` (the control plane is excluded).
3. Identify the web pod's IPv4 address and its scheduled node. Confirm that the pod IP belongs to that node's CIDR, which may differ from the first worker's.
4. Create `answer.env` in this exercise directory with three lines: `IPAM_MODE=...`, `POD_CIDR=...`, `POD_IP=...`. Replace the placeholders with actual values.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get nodes -o wide
kubectl get nodes -o custom-columns=NAME:.metadata.name,CIDR:.spec.podCIDR
kubectl -n kube-system get cm cilium-config -o yaml
k get pods -o wide
```

## 4. Check your progress

The automated checker evaluates:
- IPAM mode matches the configuration
- First worker CIDR matches the node
- Web IP matches the pod and is inside its own node CIDR

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 02 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 02
./lab.sh solution 02
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 02 --yes
# To restart instead:
# ./lab.sh reset 02 --yes
```

## Limitations and manual verification

Do not alter IPAM or CIDRs. This is an investigation exercise, not an IPAM migration.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
