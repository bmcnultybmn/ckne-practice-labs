# Egress Gateway 4/6 — Destination exception

**12 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 4 --yes && cd 04
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

Create ckne-egress-revision-main for app=exporter in ckne-egress-revision. Route the entire legacy network 172.31.0.0/24 via node01 interface legacy0 except target B (/32). Do not narrow the destination to target A. A must work; B and unselected controlplane pods must remain unreachable.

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
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/04 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

A vendor network is represented by the real Docker bridge CIDR from environment.json. Both external services A and B live inside it.

Create `ckne-egress-revision-main` for exporter pods in `ckne-egress-revision`. Route the entire vendor CIDR via the gateway worker, except target B. Use the gateway's default egress IP without explicit interface or IP.

Do not replace the broad destination with only A: the requirement is the entire vendor network except B. Other workloads must remain unaffected. Verify that A sees the gateway source while B sees the source worker IP. Internal Service must still function.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
