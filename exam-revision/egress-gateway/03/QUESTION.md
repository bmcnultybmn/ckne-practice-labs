# Egress Gateway 3/6 — Enable and configure

**15 minutes | 8 practice marks**

## Setup — KillerCoda (recommended)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Cilium Egress Gateway**. Wait for the preinstalled environment to finish loading. Use a fresh, disposable playground. Paste this **single command** into the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-egress-killercoda" && cd "$HOME/ckne-egress-killercoda" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/egress-gateway/killercoda.py' -o killercoda.py && python3 killercoda.py setup 3 --yes && cd 03
```

Wait for READY. Setup displays the question and real addresses; `environment.json` is in the current directory. No Kind installation is needed. The adapter checks the environment and requires SSH access to node01 and working image downloads. If it says BLOCKED, stop and inspect the message. Live playground compatibility has not yet been tested.

## Question — KillerCoda

After setup, open `cat QUESTION.md` in the lab directory for the question with your session’s actual IP addresses. The `environment.json` file identifies **Target A** as `target_a` and **Target B** as `target_b`; both are external HTTP servers on the legacy network. The addresses are allocated at setup, not fixed across sessions.

Egress Gateway was disabled by setup. Enable it in kube-system/cilium-config and restart the agent and operator; configure ckne-egress-revision-main for app=exporter in ckne-egress-revision. Route 0.0.0.0/0 through node01 using the provided secondary IP EXCEPT the actual Pod and Service CIDRs. Save both agents' BPF maps to evidence.txt. A and B must work with that source; internal HTTP/DNS stay healthy.

## Documentation — exam-style references

- [Enable Egress Gateway and prerequisites](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/#enable-egress-gateway)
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
cd "$HOME" && git clone https://github.com/bmcnultybmn/ckne-practice-labs.git && cd ckne-practice-labs && bash environments/install-ubuntu.sh && bash lab.sh env cilium --yes && cd exam-revision/egress-gateway/03 && bash setup.sh --yes && cat environment.json
```

### Original standalone question

Egress Gateway is disabled in this otherwise working BPF kube-proxy replacement cluster.

1. Enable Egress Gateway by editing `kube-system/cilium-config`; confirm the prerequisites and ensure changes take effect on agent and operator.
2. Complete the generated `policy-template.yaml` and create `ckne-egress-revision-main`. Match only `app=exporter` in `ckne-egress-revision` and route all IPv4 destinations except the actual Pod and Service CIDRs (discover them from kubeadm or environment.json).
3. Select the designated gateway node by hostname and use its existing secondary IP.
4. Save both agents' BPF egress maps to `evidence.txt` in this directory.
5. External traffic to A and B must be SNATed with the selected address. Internal DNS/HTTP and unrelated pods must continue working.

Do not change any node network configuration.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
