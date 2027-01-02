# Exam revision — targeted weak-area labs

Original timed practice questions, not real CKNE exam materials. Designed for a disposable cluster with kubectl access, pulling public images. These are **not yet validated against a live Kubernetes cluster**; checkers perform partial automated verification.

| Question | Theme | Duration |
| --- | --- | --- |
| [17 — nftables redirect](17-nftables/QUESTION.md) | TCP port redirection using native sidecar | 20 min |
| [18 — conntrack evidence](18-conntrack/QUESTION.md) | Connection tracking | 20 min |
| [19 — tcpdump receiver](19-tcpdump/QUESTION.md) | Packet capture and IP correlation | 25 min |
| [Maglev — four labs](maglev/README.md) | Global hashing, per-Service selection, table tuning and recovery | 5–18 min each |
| [BGP — three labs](bgp/README.md) | Peering, selective Service advertisements and troubleshooting | 12–20 min each |

**Maglev:** each numbered question page has its own one-command KillerCoda setup. Follow that page instead of the general setup below.

Clone (or download repository ZIP from GitHub), then run from the chosen lab folder:

```bash
bash setup.sh
cat QUESTION.md
# solve
bash check.sh
```

Read `solution.md` only after attempting. Use separate namespaces to avoid conflicts with older labs. Checkers validate parts of each scenario; a PASS does not guarantee CKNE exam readiness. The nftables task specifically needs Kubernetes v1.29+ for native sidecars.
