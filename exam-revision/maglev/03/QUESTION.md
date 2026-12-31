# Maglev 03 — Tune the Maglev lookup table and hash seed

**Exam-style | Target: 10–15 min** (original practice, not an actual exam question)

## Setup (before starting the timer)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Two Nodes (Cilium)**, a fresh disposable cluster with Helm and Cilium kube-proxy replacement already enabled. Wait for the playground to finish starting. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-maglev/03" && cd "$HOME/ckne-maglev/03" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/maglev/lab.sh' -o lab.sh && bash lab.sh setup 03 --yes
```

Wait for READY; the setup prints the chart version, namespace, and node addresses. If BLOCKED, stop and resolve the prerequisite rather than attempting the question. No Kind installation.

## Question

Maglev is already enabled globally. The platform team plans for at most 40 backends per Service and wants to reduce the memory used by its lookup tables. Deployment `web` and NodePort Service `web` are already working.

1. Select the smallest Cilium-supported Maglev lookup table size strictly greater than 100 times the maximum expected backend count.
2. Set the cluster-wide hash seed to the supplied base64 string `Y2tuZS1tYWdsZXYh` (a lab-only 12-byte seed).
3. Apply changes to the existing Cilium release without changing the version or disabling kube-proxy replacement. All agents must converge on the same settings.
4. Verify the web NodePort still responds, and inspect Maglev lookup tables on both agents.

## Permitted practice references

- [Maglev table size and hash seed](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#maglev-consistent-hashing)
- [Cilium Maglev map command](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_lb_maglev_list/)
- [Cilium Helm values](https://docs.cilium.io/en/stable/helm-values/)

These are public vendor docs for exam-like practice; verify the current actual exam resource rules separately.

## Verify and finish

```bash
bash lab.sh check 03
bash lab.sh maps 03
```

The checker tests settings, workload state and NodePort reachability. Correlate service IDs and Maglev map entries manually; a host curl alone does not demonstrate external consistent hashing. A PASS is practice feedback, not an exam score.

[Solution (only after attempting)](solution.md).

Use a new playground for the next question, or restore this cluster with `bash lab.sh cleanup 03 --yes` before switching. Cleanup rolls back the Cilium release and deletes the lab namespace; do not make unrelated Helm changes during the lab.
