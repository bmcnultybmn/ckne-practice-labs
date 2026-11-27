# Lab 22 — Audit permitted and denied network flows

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, allowed and denied clients, and applies the supplied ingress policy. Hubble Relay is enabled in the Cilium profile.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 22 --yes
kubectl config current-context
./lab.sh shell 22
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-22`. Use normal `kubectl -n ckne-22` outside that shell.

## 2. Your task

Generate and inspect actual allowed and blocked traffic, then save flow evidence.

1. Generate an HTTP request from allowed to web; it should succeed.
2. Generate an HTTP request from denied to web; it should time out.
3. Use Hubble to inspect recent flows for namespace ckne-22, checking source, destination and verdict.
4. Save actual FORWARDED and DROPPED (or Policy denied) flow records into `flows.txt` in the exercise directory. Include the namespace in the records.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get pods --show-labels -o wide
k get networkpolicy,ciliumnetworkpolicy
kubectl -n kube-system get pods,svc | grep hubble
# If the host Hubble CLI is available, use a Relay port forward.
# Otherwise inspect relevant Cilium agents with their bundled Hubble CLI.
```

## 4. Check your progress

The automated checker evaluates:
- Allowed request works
- Denied request blocked
- Forwarded namespace flow captured
- Dropped namespace flow captured

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 22 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 22
./lab.sh solution 22
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 22 --yes
# To restart instead:
# ./lab.sh reset 22 --yes
```

## Limitations and manual verification

Hubble CLI may need separate installation if using Relay from the host. The checker uses text patterns and cannot prove provenance or identity of every recorded flow. Inspect actual flows manually.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
