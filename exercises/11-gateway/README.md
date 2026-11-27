# Lab 11 — Route HTTP using Gateway API

**Environment:** `cilium` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The cilium profile installs Gateway API CRDs/controller. Setup creates web, its Service and allowed in ckne-11. You create the Gateway and route.

From the repository root, with host tools installed:

```bash
./lab.sh env cilium --yes
```


```bash
./lab.sh setup 11 --yes
kubectl config current-context
./lab.sh shell 11
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-11`. Use normal `kubectl -n ckne-11` outside that shell.

## 2. Your task

Route HTTP through a Gateway to the existing web Service.

1. Create a Gateway named public using GatewayClass cilium, with an HTTP listener on TCP port 80.
2. Create an HTTPRoute named web-route attached to public, matching path prefix / and forwarding to Service web on port 80.
3. Verify the route is Accepted and the Gateway is Programmed; inspect any ResolvedRefs condition.
4. Verify HTTP connectivity from allowed through the generated Service cilium-gateway-public.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get gatewayclass
kubectl api-resources --api-group=gateway.networking.k8s.io
k get gateway,httproute,svc
kubectl explain gateway.spec.listeners
kubectl explain httproute.spec.rules
```

## 4. Check your progress

The automated checker evaluates:
- Gateway public exists
- HTTPRoute web-route Accepted
- HTTP through generated Gateway Service succeeds

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 11 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 11
./lab.sh solution 11
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 11 --yes
# To restart instead:
# ./lab.sh reset 11 --yes
```

## Limitations and manual verification

The checker does not independently inspect every listener, class or route field. Verify Gateway status and configuration manually. Use in-cluster access or port forwarding if external access is unavailable.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
