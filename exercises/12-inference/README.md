# Lab 12: Route inference traffic to a model pool

Environment: `inference` | Tutorial, not timed.

Create an InferencePool named models selecting the mock model-serving pods on port 8000; attach an HTTPRoute backendRef to this pool. Inspect Accepted status and send a model request through a compatible gateway.

## Completion checklist
- InferencePool selects models
- Pool targets port 8000
- Route references model pool
- Route accepted by compatible controller

Run `./lab.sh check 12` from the repository root.
ADVANCED / MANUAL PREREQUISITE: requires a compatible inference controller, its endpoint picker and an appropriate Gateway named inference in this namespace. The basic Cilium profile does not provide these. Mock HTTP backends are not real LLMs; functional model routing and optimization need separate manual verification. Templates are a starting point, not a complete one-click installation.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `inference`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Manual prerequisite: the baseline installs Cilium only, not the inference controller or endpoint picker. Install a compatible implementation, its CRDs and the appropriate Gateway in ckne-12 using the upstream version-specific guide before running setup. Do not proceed if these dependencies are missing.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env inference --yes
# STOP: install the compatible inference controller, CRDs, endpoint picker and Gateway before setup.
./lab.sh setup 12 --yes
./lab.sh question 12
./lab.sh check 12
./lab.sh shell 12
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get crd | grep -i inference
kubectl get gatewayclass
kubectl api-resources --api-group=inference.networking.k8s.io
k get gateway,httproute,svc,pods
k get inferencepool -o yaml
```

Consult the [Gateway API Inference Extension guides](https://gateway-api-inference-extension.sigs.k8s.io/guides/). Confirm pool API version, endpoint picker configuration and controller compatibility. The mock nginx models are not real inference servers; resource acceptance does not establish successful inference scheduling.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 12 --verbose
./lab.sh hint 12
# Only if stuck, reveal the reference answer:
./lab.sh solution 12
# After completion, on the same disposable context:
./lab.sh cleanup 12 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 12 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
