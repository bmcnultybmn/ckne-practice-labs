# Lab 01: Install Cilium on an unconfigured cluster

Environment: `bare` | Tutorial, not timed.

Install Cilium using Helm with Kubernetes IPAM and retain kube-proxy. Bring all nodes to Ready and make a test workload operational.

## Completion checklist
- Cilium DaemonSet ready
- All nodes Ready
- Web workload available

Run `./lab.sh check 01` from the repository root.
Use only the dedicated bare cluster. Removing its CNI breaks connectivity until reinstalled.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `bare`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Expect NotReady nodes before Cilium is installed. Helm and kubectl are required; the bare profile deliberately retains kube-proxy. Do not run this lab in the standard playground.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env bare --yes
./lab.sh setup 01 --yes
./lab.sh question 01
./lab.sh check 01
./lab.sh shell 01
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get nodes -o wide
kubectl -n kube-system get ds,pods -o wide
helm list -n kube-system
kubectl get events -A --sort-by=.lastTimestamp | tail -15
```

Read the DaemonSet desired/ready counts and node conditions. If the install is incomplete, inspect agent and operator logs. Once the nodes are Ready, inspect the lab workload. See the [Cilium Helm installation guide](https://docs.cilium.io/en/stable/installation/kind/).

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 01 --verbose
./lab.sh hint 01
# Only if stuck, reveal the reference answer:
./lab.sh solution 01
# After completion, on the same disposable context:
./lab.sh cleanup 01 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 01 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
