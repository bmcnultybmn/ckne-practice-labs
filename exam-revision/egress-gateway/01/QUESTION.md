# Egress Gateway 1/6 — Basic policy

**8 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 1 --yes && cd 01
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

Create a `CiliumEgressGatewayPolicy` named `ckne-egress-revision-main`.

- Select only pods with `app=exporter` in `ckne-egress-revision`.
- Send traffic to Target A (`target_a` plus `/32`) via `node01`, selecting the node by hostname.
- Use the `legacy0` interface, not an explicit `egressIP`.
- Target B (`target_b`) and unrelated pods must remain unreachable from the controlplane.

Expected: `client` reaches Target A, but not Target B; `bystander` cannot reach Target A.

## Documentation — exam-style references

- [Selecting source pods](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods)
- [Selecting the destination](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination)
- [Selecting and configuring the gateway node](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node)
- [Example Egress Gateway policy](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#example-policy)

Use these public vendor references during practice; check the current exam's permitted resources separately.

## Verify and finish

```bash
bash check.sh
```

Reference answer (only after attempting): `bash solution.sh`. Cleanup before another exercise: `bash cleanup.sh --yes`.

## Alternative setup — KodeKloud / standalone VM

Open [KodeKloud Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu) as a root user in a fresh session (or use a disposable full Ubuntu VM). This version builds its own Kind cluster. KodeKloud has previously blocked BPF mounts; if that happens, use KillerCoda instead. Do not run this command inside KillerCoda or on an existing Kubernetes cluster.

```bash
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/01 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

The workload `client` in `ckne-egress-revision` has label `app=exporter`. Target A is the first external IP in environment.json.

Create cluster-scoped policy `ckne-egress-revision-main` so that:
- Only exporter pods in this namespace are selected.
- Only traffic to target A (/32) uses the gateway worker listed in environment.json.
- Select the gateway by its existing hostname label. Let Cilium choose its default egress IP (do not specify interface or egressIP).
- Other workloads and traffic to target B retain their normal source IP.

Confirm connectivity and the observed source IP with check.sh.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
