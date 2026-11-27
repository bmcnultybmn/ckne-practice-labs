# Lab 17 — Enable Cilium WireGuard encryption

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup saves original Cilium Helm values and creates web, Service and allowed in the dedicated kind-ckne-cilium context.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 17 --yes
kubectl config current-context
./lab.sh shell 17
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-17`. Use normal `kubectl -n ckne-17` outside that shell.

## 2. Your task

Enable transparent pod traffic encryption while preserving connectivity.

1. Enable WireGuard encryption in the existing Cilium Helm release, retaining other required settings.
2. Wait for Cilium agents to finish rolling out and inspect their reported encryption status.
3. Verify allowed can still access http://web.
4. As a manual follow-up, inspect cross-node WireGuard counters or packet captures and investigate node encryption support separately.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
helm list -n kube-system
helm get values cilium -n kube-system
kubectl -n kube-system get cm cilium-config -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg status
k get pods -o wide
```

## 4. Check your progress

The automated checker evaluates:
- WireGuard configured in Cilium
- Agent reports WireGuard encryption
- Service still available

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 17 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 17
./lab.sh solution 17
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 17 --yes
# To restart instead:
# ./lab.sh reset 17 --yes
```

## Limitations and manual verification

Cluster-wide change on a disposable cluster only; requires kernel WireGuard support. Cleanup uses saved Helm values. The checker does not prove all packets are encrypted or node-level encryption.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
