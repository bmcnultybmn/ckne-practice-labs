# Egress Gateway 6/6 — Independent policies on one gateway

**22 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 6 --yes && cd 06
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

Create two policies. ckne-egress-revision-main selects exporter AND reporter in ckne-egress-revision (two separate pod selectors) for target A (/32) via node01, using the secondary IP. ckne-egress-revision-other selects only exporter in ckne-egress-revision-other for target B (/32) via node01, using the bridge primary IP explicitly. Cross-target and unrelated controlplane traffic remains unreachable. Save both BPF maps to evidence.txt. The original Kind lab remains the two-physical-gateway exercise.

## Documentation — exam-style references

- [Policy metadata and namespace scope](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#metadata)
- [Selecting source pods](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-source-pods)
- [Selecting the destination](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-the-destination)
- [Selecting and configuring the gateway node](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#selecting-and-configuring-the-gateway-node)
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
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/06 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

Two teams share one cluster. Both namespaces have an exporter labelled `app=exporter`. The primary namespace also contains a reporter and an unrelated workload. The secondary namespace's exporter is scheduled on the designated gateway worker.

Create exactly two policies:
- `ckne-egress-revision-main`: select exporter AND reporter workloads in `ckne-egress-revision` (two separate pod selectors); route target A (/32) via the designated gateway worker using its secondary IP.
- `ckne-egress-revision-other`: select the exporter in `ckne-egress-revision-other` only; route target B (/32) via the source worker (use its existing primary IP explicitly).
- All cross-target traffic and unrelated workloads must maintain normal routing. Internal Service/DNS must still work.
- Save the two BPF egress maps in `evidence.txt` and verify both source IPs on the external observers.

Do not change workload or node labels, Pod placement, node interfaces, the external test servers, or Cilium configuration.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
