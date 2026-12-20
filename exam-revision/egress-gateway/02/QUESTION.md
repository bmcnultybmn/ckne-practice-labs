# Egress Gateway 2/6 — Warm-up — Explicit secondary address

**10 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

Both outside servers are reachable. A real secondary IPv4 address is already assigned to the gateway worker, listed in environment.json.

Create `ckne-egress-revision-main`:
- Match exporter pods only in `ckne-egress-revision`.
- Route target A only (/32) through the designated gateway worker.
- Use the existing secondary IP explicitly, rather than the primary node address.
- Do not modify interfaces or any other workload.

Inspect the gateway interface (docker exec or the agent) and verify the external observer sees the secondary IP. Check that target B uses normal egress.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
