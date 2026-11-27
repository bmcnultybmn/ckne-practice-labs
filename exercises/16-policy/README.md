# Lab 16: Enforce least-privilege network access

Environment: `cilium` | Tutorial, not timed.

Allow only pods labeled role=allowed to access web TCP 80. Deny the other client. Preserve DNS and do not modify client labels.

## Completion checklist
- Policy exists
- Allowed client succeeds
- Denied client still resolves service
- Denied client blocked

Run `./lab.sh check 16` from the repository root.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Use the Cilium baseline. The allowed and denied clients deliberately have different labels; do not change those labels.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 16 --yes
./lab.sh question 16
./lab.sh check 16
./lab.sh shell 16
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get pods --show-labels -o wide
k get svc,endpointslice
k get networkpolicy
k get ciliumnetworkpolicy
k exec allowed -- curl -v --max-time 5 http://web
k exec denied -- curl -v --max-time 5 http://web
```

Use positive and negative tests together. The denied client should still resolve the Service name. Curl timeout alone is not proof of policy correctness unless the allowed path works and DNS is intact.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 16 --verbose
./lab.sh hint 16
# Only if stuck, reveal the reference answer:
./lab.sh solution 16
# After completion, on the same disposable context:
./lab.sh cleanup 16 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 16 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
