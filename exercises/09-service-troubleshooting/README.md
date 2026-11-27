# Lab 09: Repair a broken Service

Environment: `standard` | Tutorial, not timed.

The web deployment is healthy but clients cannot access Service web. Repair its selector and target port without recreating the workload.

## Completion checklist
- Selector matches web
- Target port correct
- Ready EndpointSlice populated
- HTTP request succeeds

Run `./lab.sh check 09` from the repository root.

## Setup and practice workflow

**Playground:** [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Profile: `standard`. See the [full setup guide](../../SETUP.md) for first-time host installation.

This is the recommended first exercise. Setup creates a healthy deployment and a deliberately broken Service.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 09 --yes
./lab.sh question 09
./lab.sh check 09
./lab.sh shell 09
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get deploy,pods,svc -o wide
k get pods --show-labels
k describe svc web
k get endpointslice -l kubernetes.io/service-name=web -o yaml
k exec allowed -- curl -v --max-time 5 http://web
```

Compare the actual pod labels, Service selector, container listening port and targetPort. An empty EndpointSlice points to a different layer than an incorrect target port. Repeat the checker after each fix to see partial credit.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 09 --verbose
./lab.sh hint 09
# Only if stuck, reveal the reference answer:
./lab.sh solution 09
# After completion, on the same disposable context:
./lab.sh cleanup 09 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 09 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
