# Egress Gateway 5/6 — Simulator-style — Diagnose and repair

**18 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

An existing policy named `ckne-egress-revision-main` is supposed to apply to exporter pods in `ckne-egress-revision`, but the intended source NAT is not occurring.

Inspect the existing policy, pods, node labels and gateway IPv4/interface. Repair the existing policy. Requirements:
- Only exporter pods in `ckne-egress-revision` should use the existing secondary egress IP on the gateway worker.
- Only target A (/32) uses the gateway. Target B and other pods must not change.
- Do not add a competing policy, change node interfaces or redeploy Cilium.
- Verify against the external server and save the two live BPF maps to `evidence.txt`.

There are multiple issues. Diagnose from live resources instead of starting from a reference solution.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
