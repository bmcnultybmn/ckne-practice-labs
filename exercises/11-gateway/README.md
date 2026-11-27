# Lab 11: Route HTTP using Gateway API

Environment: `cilium` | Tutorial, not timed.

Create Gateway public using GatewayClass cilium and HTTPRoute web-route for path / to web:80. Verify acceptance and HTTP connectivity through the generated Gateway Service.

## Completion checklist
- Gateway exists
- HTTPRoute accepted
- Gateway serves backend

Run `./lab.sh check 11` from the repository root.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or a disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md) for first-time host installation.

The Cilium profile installs Gateway API CRDs and enables its controller. Verify the GatewayClass exists before attempting the task.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 11 --yes
./lab.sh question 11
./lab.sh check 11
./lab.sh shell 11
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
kubectl get gatewayclass
kubectl api-resources --api-group=gateway.networking.k8s.io
k get gateway,httproute,svc
kubectl explain gateway.spec.listeners
kubectl explain httproute.spec.rules
```

After creating the Gateway and HTTPRoute, inspect status conditions (Accepted, Programmed, ResolvedRefs) and the generated Service. Use in-cluster connectivity or port forwarding if the playground does not expose a LoadBalancer address.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 11 --verbose
./lab.sh hint 11
# Only if stuck, reveal the reference answer:
./lab.sh solution 11
# After completion, on the same disposable context:
./lab.sh cleanup 11 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 11 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
