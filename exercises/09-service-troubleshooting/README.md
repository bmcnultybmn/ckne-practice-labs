# Lab 09 — Repair a broken Service

**Environment:** `standard` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates a healthy web deployment, a broken Service named web and the allowed client in ckne-09.

From the repository root, with host tools installed:

```bash
./lab.sh env standard --yes
```


```bash
./lab.sh setup 09 --yes
kubectl config current-context
./lab.sh shell 09
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-09`. Use normal `kubectl -n ckne-09` outside that shell.

## 2. Your task

Restore HTTP access through the existing Service without recreating the deployment.

1. Inspect the web pod's labels and container listening port.
2. Correct the existing web Service selector to match the deployment.
3. Correct the targetPort so traffic reaches nginx on TCP port 80; keep Service port 80.
4. Confirm a ready EndpointSlice exists and an HTTP request from allowed to http://web succeeds.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get deploy,pods,svc -o wide
k get pods --show-labels
k describe svc web
k get endpointslice -l kubernetes.io/service-name=web -o yaml
k exec allowed -- curl -v --max-time 5 http://web
```

## 4. Check your progress

The automated checker evaluates:
- Selector matches web
- TargetPort is 80
- Ready EndpointSlice populated
- HTTP request succeeds

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 09 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 09
./lab.sh solution 09
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 09 --yes
# To restart instead:
# ./lab.sh reset 09 --yes
```

## Limitations and manual verification

Do not replace the deployment. The checker tests resource state and connectivity, not object identity.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
