# Lab 16 — Enforce least-privilege network access

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, its Service and two clients labeled role=allowed and role=denied in ckne-16. No exercise policy exists initially.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 16 --yes
kubectl config current-context
./lab.sh shell 16
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-16`. Use normal `kubectl -n ckne-16` outside that shell.

## 2. Your task

Allow the approved client to use web and block the other client without breaking DNS.

1. Create a Kubernetes NetworkPolicy named web-policy targeting the existing web pods.
2. Allow ingress from pods labeled role=allowed on TCP port 80. Do not allow the denied client.
3. Preserve DNS for both clients and do not modify their labels.
4. Verify allowed can access http://web, denied still resolves web, and denied's HTTP request times out.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get pods --show-labels -o wide
k get svc,endpointslice
k get networkpolicy
k exec allowed -- curl -v --max-time 5 http://web
k exec denied -- curl -v --max-time 5 http://web
```

## 4. Check your progress

The automated checker evaluates:
- NetworkPolicy web-policy exists
- Allowed HTTP succeeds
- Denied client still resolves Service
- Denied HTTP blocked

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 16 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 16
./lab.sh solution 16
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 16 --yes
# To restart instead:
# ./lab.sh reset 16 --yes
```

## Limitations and manual verification

Checker evaluates positive and negative requests; it does not independently prove every policy field or unchanged labels. Inspect those manually.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
