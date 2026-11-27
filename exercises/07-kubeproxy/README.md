# Lab 07 — Verify kube-proxy replacement

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The cilium profile already has Cilium kube-proxy replacement enabled, with no kube-proxy DaemonSet. Setup creates web and allowed, but no Service.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 07 --yes
kubectl config current-context
./lab.sh shell 07
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-07`. Use normal `kubectl -n ckne-07` outside that shell.

## 2. Your task

Verify the replacement configuration and prove it handles Service traffic.

1. Confirm there is no kube-proxy DaemonSet and Cilium replacement is enabled.
2. Expose the existing web deployment using a ClusterIP Service named web on TCP port 80.
3. Verify allowed can access http://web.
4. Save the Cilium agent status output in `status.txt` in the exercise directory, including the KubeProxyReplacement line.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl -n kube-system get ds
kubectl -n kube-system get cm cilium-config -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg status
k get deploy,pods,svc -o wide
```

## 4. Check your progress

The automated checker evaluates:
- No kube-proxy DaemonSet
- Replacement enabled
- Service reachable
- Status evidence saved

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 07 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 07
./lab.sh solution 07
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 07 --yes
# To restart instead:
# ./lab.sh reset 07 --yes
```

## Limitations and manual verification

This is a verification exercise, not a migration from kube-proxy. Do not remove kube-proxy from the standard cluster.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
