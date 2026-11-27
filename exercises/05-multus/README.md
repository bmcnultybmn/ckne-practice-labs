# Lab 05: Add a secondary network interface

Environment: `multus` | Tutorial, not timed.

Create a NetworkAttachmentDefinition called extra-net using a bridge named cknebr0 and host-local IPAM in 192.168.77.0/24. Create pod dual with that attachment, then verify net1.

## Completion checklist
- Attachment exists
- Pod has second interface
- Secondary address allocated

Run `./lab.sh check 05` from the repository root.
Multus thick installation and secondary plugin binaries need live validation; if bridge/host-local are absent install the standard CNI plugins on the lab nodes.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `multus`. See the [full setup guide](../../SETUP.md) for first-time host installation.

The dedicated Multus profile installs the thick plugin. Bridge and host-local binaries must be installed on the lab nodes; inspect availability before attempting the exercise.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env multus --yes
./lab.sh setup 05 --yes
./lab.sh question 05
./lab.sh check 05
./lab.sh shell 05
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get crd network-attachment-definitions.k8s.cni.cncf.io
kubectl -n kube-system get pods | grep -i multus
k get network-attachment-definitions
k get pods -o wide
# After creating dual:
k describe pod dual
k exec dual -- ip addr
```

A secondary interface is not a second Kubernetes Service. Check pod events if attachment fails; verify the assigned address and interface inside the new pod. See [Multus usage](https://github.com/k8snetworkplumbingwg/multus-cni/blob/master/docs/how-to-use.md).

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 05 --verbose
./lab.sh hint 05
# Only if stuck, reveal the reference answer:
./lab.sh solution 05
# After completion, on the same disposable context:
./lab.sh cleanup 05 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 05 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
