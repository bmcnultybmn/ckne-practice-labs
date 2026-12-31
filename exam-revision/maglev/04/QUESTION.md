# Maglev 04 — Recover a failing Maglev NodePort and verify backend removal

**Exam-style | Target: 12–18 min** (original practice, not an actual exam question)

## Setup (before starting the timer)

Open [KillerCoda CKNE](https://killercoda.com/course/ckne) → **Playground Two Nodes (Cilium)**, a fresh disposable cluster with Helm and Cilium kube-proxy replacement already enabled. Wait for the playground to finish starting. Run this one command in the controlplane terminal:

```bash
mkdir -p "$HOME/ckne-maglev/04" && cd "$HOME/ckne-maglev/04" && curl -fsSL 'https://raw.githubusercontent.com/bmcnultybmn/ckne-practice-labs/main/exam-revision/maglev/lab.sh' -o lab.sh && bash lab.sh setup 04 --yes
```

Wait for READY; the setup prints the chart version, namespace, and node addresses. If BLOCKED, stop and resolve the prerequisite rather than attempting the question. No Kind installation.

## Question

Maglev is enabled globally, but requests to Service `web` on NodePort 31081 fail. The deployment `web` in namespace `ckne-maglev` has three healthy replicas.

1. Troubleshoot the Service using its selectors, EndpointSlices and Cilium service tables. Restore connectivity without changing the Service name or ports, disabling Maglev, or changing the pod labels.
2. With three ready backends, save the service and Maglev map output from every Cilium agent to `before.txt`.
3. Scale Deployment `web` to two replicas. Wait until two ready endpoints remain. Verify the NodePort still responds.
4. Save the new service and Maglev tables from every agent to `after.txt`. Compare the results and explain briefly why backend removal does not require reassigning every existing hash bucket (write `answer.txt`).

## Permitted practice references

- [Maglev consistent hashing](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#maglev-consistent-hashing)
- [Debug service load balancing](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_service_list/)
- [EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
- [Cilium Maglev map command](https://docs.cilium.io/en/stable/cmdref/cilium-dbg_bpf_lb_maglev_list/)
- [Cilium Helm values](https://docs.cilium.io/en/stable/helm-values/)

These are public vendor docs for exam-like practice; verify the current actual exam resource rules separately.

## Verify and finish

```bash
bash lab.sh check 04
bash lab.sh maps 04
```

The checker tests settings, workload state and NodePort reachability. Correlate service IDs and Maglev map entries manually; a host curl alone does not demonstrate external consistent hashing. A PASS is practice feedback, not an exam score.

[Solution (only after attempting)](solution.md).

Use a new playground for the next question, or restore this cluster with `bash lab.sh cleanup 04 --yes` before switching. Cleanup rolls back the Cilium release and deletes the lab namespace; do not make unrelated Helm changes during the lab.
