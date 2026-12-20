# Egress Gateway 3/6 — Exam-level — Enable and configure

**15 minutes | 8 marks**

Run `bash setup.sh --yes` in this directory first. Read `environment.json` for actual addresses and node names.

Egress Gateway is disabled in this otherwise working BPF kube-proxy replacement cluster.

1. Enable Egress Gateway by editing `kube-system/cilium-config`; confirm the prerequisites and ensure changes take effect on agent and operator.
2. Complete the generated `policy-template.yaml` and create `ckne-egress-revision-main`. Match only `app=exporter` in `ckne-egress-revision` and route all IPv4 destinations except the actual Pod and Service CIDRs (discover them from kubeadm or environment.json).
3. Select the designated gateway node by hostname and use its existing secondary IP.
4. Save both agents' BPF egress maps to `evidence.txt` in this directory.
5. External traffic to A and B must be SNATed with the selected address. Internal DNS/HTTP and unrelated pods must continue working.

Do not change any node network configuration.

Run `bash check.sh` after your attempt. Reference answer: `solution.md` (open only after attempting). Cleanup: `bash cleanup.sh --yes`.

[Official documentation](https://docs.cilium.io/en/stable/network/egress-gateway/egress-gateway/)
