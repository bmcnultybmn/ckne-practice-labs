# Lab 12 — Route inference traffic to a model pool

**Environment:** `inference` | **Mode:** guided tutorial, no timer.

## 1. Prepare the environment

Open [Ubuntu 24.04 multi-node playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a full disposable Ubuntu VM. Follow the matching complete setup block in the [environment guide](../../environments/README.md). Only use disposable training infrastructure.

**Starting state:** The inference profile creates only a Cilium base cluster. Install a compatible inference controller and v1 InferencePool CRD BEFORE running setup; setup then creates the mock models deployment in ckne-12. Provision the endpoint picker and Gateway in the exercise namespace after setup as required by your implementation.

From the repository root, with host tools installed:

```bash
./lab.sh env inference --yes
```

**Stop after environment creation until the inference controller and CRDs are installed.** Follow the manual prerequisite above; the lab setup will fail without the CRD.


```bash
./lab.sh setup 12 --yes
kubectl config current-context
./lab.sh shell 12
```

The lab shell starts in this exercise directory, with `k` scoped to namespace `ckne-12`. Use normal `kubectl -n ckne-12` outside that shell.

## 2. Your task

Configure a model pool and an inference-aware HTTP route.

1. Create an InferencePool named models selecting app=models on target port 8000.
2. Configure its endpointPickerRef to the working endpoint picker service for your controller (the supplied template uses models-epp, port 9002).
3. Create HTTPRoute models-route attached to Gateway inference, with backendRefs pointing to InferencePool models, group inference.networking.k8s.io, port 8000.
4. Verify Accepted/ResolvedRefs status and send a model request via the compatible Gateway; inspect routing manually.

Use the existing resources unless the task explicitly asks you to create new ones. Do not run the reference solution until you have attempted the question.

## 3. Useful investigation commands

These are inspection examples, not an automated answer. Run them one at a time in the lab shell; commands referring to resources you have not created yet may return NotFound.

```bash
kubectl get crd | grep -i inference
kubectl get gatewayclass
kubectl api-resources --api-group=inference.networking.k8s.io
k get gateway,httproute,svc,pods
k get inferencepool -o yaml
```

## 4. Check your progress

The automated checker evaluates:
- Pool selects app=models
- Pool target port is 8000
- Route backend kind/name matches InferencePool models
- Route Accepted

From the exercise directory (including the lab shell):

```bash
./check.sh --verbose
```

Or from the repository root:

```bash
./lab.sh check 12 --verbose
```

PASS = objective satisfied; TODO = work remains; BLOCKED = missing prerequisite or timeout. An initial incomplete result is normal. Repeat checks after each change.

## 5. If stuck

From the repository root:

```bash
./lab.sh hint 12
./lab.sh solution 12
```

The reference solution teaches individual commands and a short memory aid. You do not need to memorize automation pipelines.

## 6. Finish or repeat

Exit the lab shell before running these commands from the repository root:

```bash
./lab.sh cleanup 12 --yes
# To restart instead:
# ./lab.sh reset 12 --yes
```

## Limitations and manual verification

MANUAL PREREQUISITE: no inference controller, endpoint picker or Gateway is installed automatically. See https://gateway-api-inference-extension.sigs.k8s.io/guides/. Mock HTTP backends are not real LLMs. The checker does not prove functional model routing, endpoint selection or optimization.

The setup and examples are development recipes; live KodeKloud compatibility has not been comprehensively tested. Passing the automated checks does not replace the manual criteria listed above.
