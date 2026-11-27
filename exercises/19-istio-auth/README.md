# Lab 19: Enforce mTLS and service account authorization

Environment: `istio` | Tutorial, not timed.

In a sidecar-mode Istio mesh, enforce STRICT mTLS and allow only ServiceAccount allowed to call web. Verify an allowed request succeeds and a denied request returns HTTP 403.

## Completion checklist
- STRICT mTLS configured
- Authorization policy exists
- Allowed identity succeeds
- Denied identity receives 403

Run `./lab.sh check 19` from the repository root.
Use sidecar-mode Istio playground with automatic injection; ambient mode requires a different setup. Some playgrounds use a different trust domain.

## Setup and practice workflow

**Playground:** [Istio playground](https://kodekloud.com/playgrounds/playground-k8s-with-istio). Profile: `istio`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Use an existing sidecar-mode Istio playground. Verify injection and actual trust domain before attempting the authorization task.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env istio --yes
./lab.sh setup 19 --yes
./lab.sh question 19
./lab.sh check 19
./lab.sh shell 19
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get ns istio-system
kubectl -n istio-system get pods
k get pods -o wide
k get serviceaccounts
k get peerauthentication,authorizationpolicy
# If installed:
# istioctl proxy-status
```

Inspect whether the workload has an istio-proxy container and which ServiceAccount each client uses. Verify both permitted and denied requests; a 403 is different from a connection failure. See [Istio security tasks](https://istio.io/latest/docs/tasks/security/).

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 19 --verbose
./lab.sh hint 19
# Only if stuck, reveal the reference answer:
./lab.sh solution 19
# After completion, on the same disposable context:
./lab.sh cleanup 19 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 19 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
