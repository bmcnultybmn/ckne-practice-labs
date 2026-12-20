# Egress Gateway 1/6 — Warm-up — Basic policy

**8 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

The workload `client` in `ckne-egress-revision` has label `app=exporter`. Target A is the first external IP in environment.json.

Create cluster-scoped policy `ckne-egress-revision-main` so that:
- Only exporter pods in this namespace are selected.
- Only traffic to target A (/32) uses the gateway worker listed in environment.json.
- Select the gateway by its existing hostname label. Let Cilium choose its default egress IP (do not specify interface or egressIP).
- Other workloads and traffic to target B retain their normal source IP.

Confirm connectivity and the observed source IP with check.sh.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
