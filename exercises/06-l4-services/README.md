# Lab 06: Create ClusterIP and NodePort Services

Environment: `standard` | Tutorial, not timed.

Expose web internally as web on TCP port 8080 targeting port 80. Create a second Service web-node on port 80, NodePort 30081. Both must select the deployment.

## Completion checklist
- ClusterIP type and port
- HTTP through ClusterIP
- NodePort configured

Run `./lab.sh check 06` from the repository root.

## Setup and practice workflow

**Playground:** [Kubernetes multi-node](https://kodekloud.com/playgrounds/playground-kubernetes-multi-node-latest). Profile: `standard`. See the [full setup guide](../../SETUP.md) for first-time host installation.

Standard Kubernetes is sufficient; check node port availability if creation fails.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env standard --yes
./lab.sh setup 06 --yes
./lab.sh question 06
./lab.sh check 06
./lab.sh shell 06
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace, and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get deploy,pods -o wide --show-labels
k get svc,endpointslice -o wide
kubectl get nodes -o wide
kubectl explain service.spec.ports
kubectl explain service.spec.type
```

Inspect selectors and distinguish port, targetPort and nodePort. After creating your Services, test the ClusterIP from an in-cluster client and, where supported by the playground network, test the NodePort from a reachable node address.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means the objective is satisfied, TODO means work remains, and BLOCKED means a prerequisite or timeout needs investigation. Use verbose output for diagnostics.

```bash
./lab.sh check 06 --verbose
./lab.sh hint 06
# Only if stuck, reveal the reference answer:
./lab.sh solution 06
# After completion, on the same disposable context:
./lab.sh cleanup 06 --yes
# Alternatively, to restart the current lab:
# ./lab.sh reset 06 --yes
```

These commands are examples for the development release, not live-tested KodeKloud results. Check the original completion checklist above; do not treat example inspection output as proof of passing.
