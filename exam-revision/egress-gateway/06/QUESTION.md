# Egress Gateway 6/6 — Simulator-style — Two independent gateways

**22 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

Two teams share one cluster. Both namespaces have an exporter labelled `app=exporter`. The primary namespace also contains a reporter and an unrelated workload. The secondary namespace's exporter is scheduled on the designated gateway worker.

Create exactly two policies:
- `ckne-egress-revision-main`: select exporter AND reporter workloads in `ckne-egress-revision` (two separate pod selectors); route target A (/32) via the designated gateway worker using its secondary IP.
- `ckne-egress-revision-other`: select the exporter in `ckne-egress-revision-other` only; route target B (/32) via the source worker (use its existing primary IP explicitly).
- All cross-target traffic and unrelated workloads must maintain normal routing. Internal Service/DNS must still work.
- Save the two BPF egress maps in `evidence.txt` and verify both source IPs on the external observers.

Do not change workload or node labels, Pod placement, node interfaces, the external test servers, or Cilium configuration.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
