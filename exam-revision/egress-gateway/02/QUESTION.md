# Egress Gateway 2/6 — Explicit secondary address

**10 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 2 --yes && cd 02
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

Create ckne-egress-revision-main for app=exporter in ckne-egress-revision only. Send target A (/32) through node01, explicitly selecting the secondary IP already assigned to legacy0. Do not edit node interfaces. Verify the source address; target B and other controlplane pods remain unreachable.

## Documentation — exam-style references

- [Selecting source pods](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods)
- [Selecting and configuring the gateway node](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node)
- [Selection of the egress network interface](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selection-of-the-egress-network-interface)
- [Testing and verifying the setup](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#verify-the-setup)

Use these public vendor references during practice; check the current exam's permitted resources separately.

## Verify and finish

```bash
bash check.sh
```

Reference answer (only after attempting): `bash solution.sh`. Cleanup before another exercise: `bash cleanup.sh --yes`.

## Alternative setup — KodeKloud / standalone VM

Open [KodeKloud Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu) as a root user in a fresh session (or use a disposable full Ubuntu VM). This version builds its own Kind cluster. KodeKloud has previously blocked BPF mounts; if that happens, use KillerCoda instead. Do not run this command inside KillerCoda or on an existing Kubernetes cluster.

```bash
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/02 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

Both outside servers are reachable. A real secondary IPv4 address is already assigned to the gateway worker, listed in environment.json.

Create `ckne-egress-revision-main`:
- Match exporter pods only in `ckne-egress-revision`.
- Route target A only (/32) through the designated gateway worker.
- Use the existing secondary IP explicitly, rather than the primary node address.
- Do not modify interfaces or any other workload.

Inspect the gateway interface (docker exec or the agent) and verify the external observer sees the secondary IP. Check that target B uses normal egress.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
