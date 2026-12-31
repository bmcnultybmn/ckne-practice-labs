# Maglev 02 — Select Maglev for one Service only

**Exam-style | Target: 10–15 min** (original practice, not an actual exam question)

## Setup (before starting the timer)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Two Nodes (Cilium)**, a fresh disposable cluster with Helm and Cilium kube-proxy replacement already enabled. Wait for the playground to finish starting. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-maglev/02" && cd "$HOME/ckne-maglev/02" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/maglev/lab.sh' -o lab.sh && bash lab.sh setup 02 --yes
```

Wait for READY; the setup prints the chart version, namespace, and node addresses. If BLOCKED, stop and resolve the prerequisite rather than attempting the question. No Kind installation.

## Question

Two Services in namespace `ckne-maglev` expose the same three-replica backend: `web` (NodePort 31081) and `catalog` (NodePort 31082). Both currently use random selection.

1. Enable the Cilium feature that permits a Service to choose its own load-balancing algorithm. Keep the global default random.
2. Make only `web` use Maglev. Keep its name, selector, Service port 80, target port 80, NodePort 31081 and externalTrafficPolicy Cluster. Recreating this lab Service is permitted; its ClusterIP may change.
3. Leave `catalog` unannotated and using random selection. Both Services must remain reachable.
4. Use the Cilium service and Maglev maps to distinguish the two NodePorts.

## Permitted practice references

- [Annotation-based load balancing algorithm selection](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#annotation-based-load-balancing-algorithm-selection)
- [Maglev consistent hashing](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#maglev-consistent-hashing)
- [Cilium Maglev map command](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_lb_maglev_list/)
- [Cilium Helm values](https://docs.cilium.io/en/stable/helm-values/)

These are public vendor docs for exam-like practice; verify the current actual exam resource rules separately.

## Verify and finish

```bash
bash lab.sh check 02
bash lab.sh maps 02
```

The checker tests settings, workload state and NodePort reachability. Correlate service IDs and Maglev map entries manually; a host curl alone does not demonstrate external consistent hashing. A PASS is practice feedback, not an exam score.

[Solution (only after attempting)](solution.md).

Use a new playground for the next question, or restore this cluster with `bash lab.sh cleanup 02 --yes` before switching. Cleanup rolls back the Cilium release and deletes the lab namespace; do not make unrelated Helm changes during the lab.
