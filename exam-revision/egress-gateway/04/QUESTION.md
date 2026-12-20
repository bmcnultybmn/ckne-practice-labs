# Egress Gateway 4/6 — Exam-level — Destination exception

**12 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

A vendor network is represented by the real Docker bridge CIDR from environment.json. Both external services A and B live inside it.

Create `ckne-egress-revision-main` for exporter pods in `ckne-egress-revision`. Route the entire vendor CIDR via the gateway worker, except target B. Use the gateway's default egress IP without explicit interface or IP.

Do not replace the broad destination with only A: the requirement is the entire vendor network except B. Other workloads must remain unaffected. Verify that A sees the gateway source while B sees the source worker IP. Internal Service must still function.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
