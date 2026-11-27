# Lab 04: Repair pod-to-pod traffic

Environment: `cilium` | Tutorial, not timed.

The allowed client cannot reach the web pod even by IP. Repair the policy so allowed can connect but denied cannot. Do not remove the policy.

## Completion checklist
- Policy still exists
- Allowed reaches pod IP
- Denied cannot reach pod IP

Run `./lab.sh check 04` from the repository root.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Cilium and both client pods must be healthy. A timeout from the denied client is expected after the repair.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 04 --yes
./lab.sh question 04
./lab.sh check 04
./lab.sh shell 04
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get pods -o wide --show-labels
k get networkpolicy -o yaml
k get ciliumnetworkpolicy -o yaml
k describe pod allowed
kubectl -n kube-system get pods -l k8s-app=cilium
```

Compare policy selectors with the actual source and destination labels. Obtain the backend pod IP from the pod listing, then test each client using curl --connect-timeout 3 --max-time 6. Do not delete the policy or change the client labels.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 04 --verbose
./lab.sh hint 04
# Only if stuck, reveal the reference answer:
./lab.sh solution 04
# After completion, on the same disposable context:
./lab.sh cleanup 04 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 04 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
