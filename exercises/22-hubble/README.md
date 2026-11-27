# Lab 22: Audit permitted and denied network flows

Environment: `cilium` | Tutorial, not timed.

Install the supplied ingress policy, generate allowed and denied requests, and use Hubble to save forwarded and dropped flow evidence to flows.txt.

## Completion checklist
- Allowed request works
- Denied request blocked
- Forwarded flow captured
- Dropped flow captured

Run `./lab.sh check 22` from the repository root.
Hubble text evidence checks are pattern-based; they do not establish provenance. Review actual source/destination identities and verdicts.

## Setup and practice workflow

**Playground:** [Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu-24-04-multi-node) or disposable Ubuntu VM. Profile: `cilium`. See the [full setup guide](../../SETUP.md).

The Cilium profile enables Hubble Relay. Check the Hubble CLI is installed; if not, use the version-compatible CLI installation instructions in the [Hubble documentation](https://docs.cilium.io/en/stable/observability/hubble/setup/). The setup script already applies the exercise's supplied policy, so inspect it before generating traffic.

From the repository root (clone once using `git clone https://github.com/bmcnultybmn/ckne-practice-labs.git`):

```bash
./lab.sh preflight
./lab.sh env cilium --yes
./lab.sh setup 22 --yes
./lab.sh question 22
./lab.sh check 22
./lab.sh shell 22
```

The initial checker may report TODO; that is expected. In the lab shell, `k` is kubectl scoped to the exercise namespace and the working directory is the exercise folder.

### Example investigation commands (not the solution)

```bash
k get pods --show-labels -o wide
k get networkpolicy,ciliumnetworkpolicy
kubectl -n kube-system get svc,pods | grep hubble
hubble version
# Start a Relay port forward in another terminal if needed:
# cilium hubble port-forward
# Once the relay is accessible:
# hubble status
# hubble observe --namespace ckne-22 --last 20
```

Generate traffic from both clients and filter observed flows by namespace, source/destination and verdict. Save actual forwarded and dropped events to flows.txt in the exercise folder. Use bounded observations rather than leaving a follow command running indefinitely. Inspect identity and destination as well as verdict; the text checks alone do not prove the traffic originated from the intended pods.

### Check progress and finish

Exit the lab shell to return to the repository root. Repeat the checker after each change; PASS means satisfied, TODO means work remains, and BLOCKED indicates a missing prerequisite or timeout.

```bash
./lab.sh check 22 --verbose
./lab.sh hint 22
# Only if stuck:
./lab.sh solution 22
# After completion, on the same disposable context:
./lab.sh cleanup 22 --yes
# Alternatively, restart the current lab:
# ./lab.sh reset 22 --yes
```

Stop any port-forward process you started. These commands are examples for the development release, not live-tested KodeKloud results.
