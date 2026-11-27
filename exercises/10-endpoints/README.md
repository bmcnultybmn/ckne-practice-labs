# Lab 10: Repair readiness and endpoint availability

Environment: `standard` | Tutorial, not timed.

Web pods are running but unready. Fix the HTTP readiness probe so it checks / on port 80. Confirm the Service receives ready endpoints.

## Completion checklist
- Readiness probe retained
- Deployment available
- HTTP works

Run `./lab.sh check 10` from the repository root.

## Setup and practice workflow

**Playground:** [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Profile: `standard`. See the [full setup guide](../../SETUP.md) for first-time host installation.

The unready pods are intentional. Do not wait indefinitely for deployment availability before starting.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 10 --yes
./lab.sh question 10
./lab.sh check 10
./lab.sh shell 10
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get pods -o wide
k describe deploy web
k get deploy web -o yaml
k get endpointslice -l kubernetes.io/service-name=web -o yaml
k get events --sort-by=.lastTimestamp | tail -15
```

Compare Running with Ready. Inspect the readiness probe, pod events and endpoint conditions; after your fix, wait for rollout and test HTTP from the client. Do not remove readiness checks to make the exercise pass.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 10 --verbose
./lab.sh hint 10
# Only if stuck, reveal the reference answer:
./lab.sh solution 10
# After completion, on the same disposable context:
./lab.sh cleanup 10 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 10 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
