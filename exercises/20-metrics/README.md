# Lab 20 — Inspect Cilium Prometheus metrics

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The Cilium profile enables agent metrics. Setup creates web, Service and allowed. No Prometheus server is required for the scored part.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 20 --yes
kubectl config current-context
./lab.sh shell 20
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-20`. Use normal `kubectl -n ckne-20` outside that shell.

## 2. Your task

Collect real agent metrics and identify a network counter.

1. Find a Cilium agent and its Prometheus metrics endpoint (normally TCP 9962). Use port forwarding if needed.
2. Save the full raw Prometheus scrape as `metrics.txt` in the exercise directory, including HELP lines.
3. Choose an existing Cilium drop counter or another network counter available in this version. Write `METRIC=...` in `answer.env` using the metric name alone, without labels.
4. Generate traffic and compare two scrapes as a manual follow-up. Stop any port-forward process after practice.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl -n kube-system get pods -l k8s-app=cilium
kubectl -n kube-system get cm cilium-config -o yaml | grep -i prometheus
# In a second terminal, if necessary:
# kubectl -n kube-system port-forward ds/cilium 19962:9962
```

## 4. Check your progress

The automated checker evaluates:
- Raw metrics include Cilium HELP metadata
- Valid metric name recorded
- Recorded metric exists in saved scrape

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 20 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 20
./lab.sh solution 20
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 20 --yes
# To restart instead:
# ./lab.sh reset 20 --yes
```

## Limitations and manual verification

Check actual metrics port. The checker does not verify counter type/deltas or deploy Prometheus/PromQL alerts. Review the metric meaning manually.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
