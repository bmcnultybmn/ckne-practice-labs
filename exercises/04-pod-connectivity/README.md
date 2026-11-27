# Lab 04 — Repair pod-to-pod traffic

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, its Service, clients allowed and denied, and a deliberately broken NetworkPolicy named web-ingress in ckne-04.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 04 --yes
kubectl config current-context
./lab.sh shell 04
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-04`. Use normal `kubectl -n ckne-04` outside that shell.

## 2. Your task

Repair direct pod-IP connectivity without removing the security boundary.

1. Inspect the web pod IP, client labels and the existing web-ingress policy.
2. Modify web-ingress so the client with role=allowed can connect directly to the web pod on TCP port 80.
3. Ensure the denied client cannot connect to the same pod IP.
4. Retain the existing policy and client labels; do not bypass the task using a different workload.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get pods -o wide --show-labels
k get networkpolicy web-ingress -o yaml
k get svc
k describe pod allowed
```

## 4. Check your progress

The automated checker evaluates:
- NetworkPolicy web-ingress exists
- Allowed client reaches the web pod IP
- Denied client's request times out

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 04 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 04
./lab.sh solution 04
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 04 --yes
# To restart instead:
# ./lab.sh reset 04 --yes
```

## Limitations and manual verification

Test the actual pod IP, not just the Service. The checker verifies behaviour and policy existence; it does not independently prove client labels were unchanged.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
