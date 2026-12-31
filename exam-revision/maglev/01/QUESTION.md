# Maglev 01 — Enable Maglev globally

**Easy | Target: 5–8 min** (original practice, not an actual exam question)

## Setup (before starting the timer)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Two Nodes (Cilium)**, a fresh disposable cluster with Helm and Cilium kube-proxy replacement already enabled. Wait for the playground to finish starting. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-maglev/01" && cd "$HOME/ckne-maglev/01" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/maglev/lab.sh' -o lab.sh && bash lab.sh setup 01 --yes
```

Wait for READY; the setup prints the chart version, namespace, and node addresses. If BLOCKED, stop and resolve the prerequisite rather than attempting the question. No Kind installation.

## Question

The cluster uses Cilium's default random backend selection. Deployment `web` has three replicas and Service `web` exposes TCP port 80 via NodePort 31081 in namespace `ckne-maglev`.

1. Configure Cilium to use Maglev globally using its existing Helm release. Keep its installed chart version and other settings.
2. Ensure Cilium is healthy and the Service still responds through NodePort 31081.
3. Inspect the Maglev lookup table on both Cilium agents and identify the entry belonging to the web NodePort using the service list.

## Permitted practice references

- [Maglev consistent hashing](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#maglev-consistent-hashing)
- [Cilium Maglev map command](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_lb_maglev_list/)
- [Cilium Helm values](https://docs.cilium.io/en/stable/helm-values/)

These are public vendor docs for exam-like practice; verify the current actual exam resource rules separately.

## Verify and finish

```bash
bash lab.sh check 01
bash lab.sh maps 01
```

The checker tests settings, workload state and NodePort reachability. Correlate service IDs and Maglev map entries manually; a host curl alone does not demonstrate external consistent hashing. A PASS is practice feedback, not an exam score.

[Solution (only after attempting)](solution.md).

Use a new playground for the next question, or restore this cluster with `bash lab.sh cleanup 01 --yes` before switching. Cleanup rolls back the Cilium release and deletes the lab namespace; do not make unrelated Helm changes during the lab.
