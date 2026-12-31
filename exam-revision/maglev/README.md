# Maglev — four progressive CKNE practice exercises

Independent original labs for the [KillerCoda CKNE](https://killercoda.com/course/ckne) **Playground Two Nodes (Cilium)**. Each question page has a one-command setup, reference links, tasks, checks and a separate solution. Use a fresh cluster per question or clean up first.

| Exercise | Difficulty | Target |
|---|---|---|
| [01 — Enable Maglev globally](01/QUESTION.md) | Easy | 5–8 min |
| [02 — Select Maglev for one Service only](02/QUESTION.md) | Exam-style | 10–15 min |
| [03 — Tune the Maglev lookup table and hash seed](03/QUESTION.md) | Exam-style | 10–15 min |
| [04 — Recover a failing Maglev NodePort and verify backend removal](04/QUESTION.md) | Exam-style | 12–18 min |

The labs require an existing Helm-managed Cilium release named `cilium` in `kube-system` with kube-proxy replacement enabled, a working two-node cluster, Python 3, kubectl, Helm, curl and access to the matching Cilium chart and nginx image. Setup changes cluster-wide Cilium settings; run ONLY in a disposable playground. Do not run these scripts on a production cluster. Setup does not migrate kube-proxy. If the prerequisite fails, choose a playground with kube-proxy replacement enabled or complete that separate migration first.

The checker reports configuration and connectivity; correlate service IDs to maps manually. No claim is made that node-local curl proves north-south hashing. These labs are not yet live-tested against KillerCoda. Timing is estimated, not official.

[Maglev documentation](https://docs.cilium.io/en/stable/network/kubernetes/kubeproxy-free/#maglev-consistent-hashing).
