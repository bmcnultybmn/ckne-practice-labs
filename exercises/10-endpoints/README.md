# Lab 10 — Repair readiness and endpoint availability

**Environment:** `standard` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates web, its Service and allowed, then deliberately breaks the web HTTP readiness probe. Running but unready pods or a rollout in progress are expected.

From the repository root, with host tools installed:

```bash
./lab.sh env standard --yes
```


```bash
./lab.sh setup 10 --yes
kubectl config current-context
./lab.sh shell 10
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-10`. Use normal `kubectl -n ckne-10` outside that shell.

## 2. Your task

Restore web readiness and Service endpoint availability without deleting the probe.

1. Inspect the readiness probe and pod events.
2. Fix the HTTP readiness probe on the existing web Deployment's nginx container to check path / on port 80.
3. Wait for the Deployment to become Available.
4. Confirm ready endpoints and a successful request from allowed to http://web.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get pods -o wide
k describe deploy web
k get deploy web -o yaml
k get endpointslice -l kubernetes.io/service-name=web -o yaml
k get events --sort-by=.lastTimestamp | tail -15
```

## 4. Check your progress

The automated checker evaluates:
- HTTP readiness probe path is /
- Deployment Available
- HTTP request succeeds

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 10 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 10
./lab.sh solution 10
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 10 --yes
# To restart instead:
# ./lab.sh reset 10 --yes
```

## Limitations and manual verification

The original checker validates the probe path, availability and HTTP, but does not independently validate probe port or EndpointSlice readiness. Inspect those manually.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
