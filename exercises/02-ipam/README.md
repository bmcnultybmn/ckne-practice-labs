# Lab 02: Inspect IPAM and validate Pod CIDRs

Environment: `cilium` | Tutorial, not timed.

Create a file `answer.env` containing `IPAM_MODE=...`, `POD_CIDR=...` (the first worker node’s IPv4 CIDR) and `POD_IP=...` (the web pod IP). Verify that the allocated address belongs to the CIDR of its scheduled node.

## Completion checklist
- IPAM mode recorded
- First worker CIDR recorded
- Pod IP recorded and inside its own node CIDR

Run `./lab.sh check 02` from the repository root.
Investigation drill; modifying CIDR allocation itself is not covered in this lab.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Use the preinstalled Cilium profile; this is an investigation lab, not a CIDR migration.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 02 --yes
./lab.sh question 02
./lab.sh check 02
./lab.sh shell 02
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get nodes -o wide
kubectl get nodes -o custom-columns=NAME:.metadata.name,CIDR:.spec.podCIDR
kubectl -n kube-system get cm cilium-config -o yaml
k get pods -o wide
ls -l
```

Use the pod's actual scheduled node when checking address membership. Save answer.env in the lab shell directory. Example file format (replace every placeholder): `IPAM_MODE=<mode>`, `POD_CIDR=<cidr>`, `POD_IP=<address>`, one assignment per line. Do not use sample addresses as answers.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 02 --verbose
./lab.sh hint 02
# Only if stuck, reveal the reference answer:
./lab.sh solution 02
# After completion, on the same disposable context:
./lab.sh cleanup 02 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 02 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
