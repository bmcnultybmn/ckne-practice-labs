# Lab 17: Enable Cilium WireGuard encryption

Environment: `cilium` | Tutorial, not timed.

Enable WireGuard transparent pod traffic encryption and verify Cilium agents report encryption active. Preserve service connectivity. Investigate node encryption support and limitations separately.

## Completion checklist
- Encryption configured
- Agent reports WireGuard
- Service remains available

Run `./lab.sh check 17` from the repository root.
Cluster-wide change. Checker validates configuration, agent state and service reachability; it does not prove all packets are encrypted or node-level encryption. Use cross-node tcpdump/WireGuard counters as follow-up. Run on a disposable dedicated cluster.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Dedicated disposable cluster only: WireGuard configuration changes the entire Cilium deployment. The host kernel must support WireGuard.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 17 --yes
./lab.sh question 17
./lab.sh check 17
./lab.sh shell 17
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
helm list -n kube-system
helm get values cilium -n kube-system
kubectl -n kube-system get cm cilium-config -o yaml
kubectl -n kube-system exec ds/cilium -- cilium-dbg status
k get pods -o wide
```

Compare configuration and agent state, and inspect cross-node paths. Wait for any Cilium rollout to finish before checking connectivity. For follow-up, inspect WireGuard peer counters or capture traffic on the appropriate node interface; the built-in checker does not prove encryption of every packet.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 17 --verbose
./lab.sh hint 17
# Only if stuck, reveal the reference answer:
./lab.sh solution 17
# After completion, on the same disposable context:
./lab.sh cleanup 17 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 17 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
