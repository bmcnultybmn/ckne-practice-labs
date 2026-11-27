# Lab 07: Verify kube-proxy replacement

Environment: `cilium` | Tutorial, not timed.

Confirm kube-proxy replacement is enabled; create a ClusterIP Service named web and demonstrate reachability. Save the Cilium status output to status.txt.

## Completion checklist
- No kube-proxy DaemonSet
- Replacement enabled
- Service reachable
- Status saved

Run `./lab.sh check 07` from the repository root.
Verification exercise, not a live migration from kube-proxy.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

The Cilium profile already enables kube-proxy replacement; this lab checks that configuration rather than performing a migration.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 07 --yes
./lab.sh question 07
./lab.sh check 07
./lab.sh shell 07
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl -n kube-system get ds
kubectl -n kube-system get cm cilium-config -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg status
k get deploy,pods,svc -o wide
```

Inspect agent status for replacement state and confirm Service connectivity. Save the actual status output to status.txt in the lab directory. The exact command output varies by Cilium version.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 07 --verbose
./lab.sh hint 07
# Only if stuck, reveal the reference answer:
./lab.sh solution 07
# After completion, on the same disposable context:
./lab.sh cleanup 07 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 07 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
