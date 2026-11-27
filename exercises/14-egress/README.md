# Lab 14: Configure a Cilium egress gateway

Environment: `cilium` | Tutorial, not timed.

Select one worker as gateway by lab label. Route traffic from pod allowed to an external target on the Kind Docker network via that gateway, using CiliumEgressGatewayPolicy. Verify the actual external source address.

## Completion checklist
- Gateway node selected
- Egress policy exists
- External HTTP works
- Target sees gateway node source IP

Run `./lab.sh check 14` from the repository root.
Requires Docker access and external target reachability on Kind network; feature may depend on kernel capabilities. The policy is scoped to this lab namespace.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Use the dedicated kind-ckne-cilium context with Docker access. Setup creates an external nginx container and writes its IP to target.txt. Egress gateway and BPF masquerading are enabled in the baseline.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 14 --yes
./lab.sh question 14
./lab.sh check 14
./lab.sh shell 14
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get nodes -o wide --show-labels
k get pod allowed -o wide --show-labels
kubectl get ciliumegressgatewaypolicies
cat target.txt
docker inspect ckne14-target
docker logs --tail 10 ckne14-target
```

Inspect source pod and gateway-node selection. Compare external HTTP access and the source address logged by the external target. Successful HTTP alone does not prove traffic traversed the selected egress node.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 14 --verbose
./lab.sh hint 14
# Only if stuck, reveal the reference answer:
./lab.sh solution 14
# After completion, on the same disposable context:
./lab.sh cleanup 14 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 14 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
