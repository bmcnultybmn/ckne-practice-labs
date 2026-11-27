# Lab 06 — Create ClusterIP and NodePort Services

**Environment:** `standard` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** Setup creates deployment web (nginx on TCP 80) and the allowed client in ckne-06. No Services exist yet.

From the repository root, with host tools installed:

```bash
./lab.sh env standard --yes
```


```bash
./lab.sh setup 06 --yes
kubectl config current-context
./lab.sh shell 06
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-06`. Use normal `kubectl -n ckne-06` outside that shell.

## 2. Your task

Expose the same workload internally and via a NodePort.

1. Create a ClusterIP Service named web, TCP port 8080, targetPort 80, selecting the existing web deployment.
2. Create a NodePort Service named web-node, TCP port 80, targetPort 80, nodePort 30081, selecting the same deployment.
3. Verify the internal Service responds from allowed at http://web:8080. Inspect both Services and their endpoints. If a node address is reachable, test NodePort 30081 too.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
k get deploy,pods -o wide --show-labels
k get svc,endpointslice
kubectl get nodes -o wide
kubectl explain service.spec.ports
```

## 4. Check your progress

The automated checker evaluates:
- ClusterIP type, port and targetPort match
- HTTP through ClusterIP succeeds
- NodePort type and number match

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 06 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 06
./lab.sh solution 06
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 06 --yes
# To restart instead:
# ./lab.sh reset 06 --yes
```

## Limitations and manual verification

The checker does not independently check web-node's selector, targetPort or external reachability. Inspect those manually.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
