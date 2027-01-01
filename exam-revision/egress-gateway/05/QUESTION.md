# Egress Gateway 5/6 — Diagnose and repair

**18 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 5 --yes && cd 05
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

The existing ckne-egress-revision-main policy is broken. Find and fix the selector and gateway while preserving the name. Only app=exporter in ckne-egress-revision should reach target A (/32) via node01 using the secondary IP. Target B and unrelated pods must remain unreachable. Save BPF maps to evidence.txt. Do not modify interfaces or redeploy Cilium.

## Documentation — exam-style references

- [Selecting source pods](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods)
- [Selecting and configuring the gateway node](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node)
- [Troubleshooting Egress Gateway](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#troubleshooting)
- [Cilium BPF egress map command](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_egress_list/)

Use these public vendor references during practice; check the current exam's permitted resources separately.

## Verify and finish

```bash
bash maps.sh > evidence.txt
bash check.sh
```

Reference answer (only after attempting): `bash solution.sh`. Cleanup before another exercise: `bash cleanup.sh --yes`.

## Alternative setup — KodeKloud / standalone VM

Open [KodeKloud Ubuntu playground](https://kodekloud.com/playgrounds/playground-ubuntu) as a root user in a fresh session (or use a disposable full Ubuntu VM). This version builds its own Kind cluster. KodeKloud has previously blocked BPF mounts; if that happens, use KillerCoda instead. Do not run this command inside KillerCoda or on an existing Kubernetes cluster.

```bash
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/05 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

An existing policy named `ckne-egress-revision-main` is supposed to apply to exporter pods in `ckne-egress-revision`, but the intended source NAT is not occurring.

Inspect the existing policy, pods, node labels and gateway IPv4/interface. Repair the existing policy. Requirements:
- Only exporter pods in `ckne-egress-revision` should use the existing secondary egress IP on the gateway worker.
- Only target A (/32) uses the gateway. Target B and other pods must not change.
- Do not add a competing policy, change node interfaces or redeploy Cilium.
- Verify against the external server and save the two live BPF maps to `evidence.txt`.

There are multiple issues. Diagnose from live resources instead of starting from a reference solution.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
