# CKNE 01 — Cilium per-Service load balancing
Difficulty: Hard | Time: 12 minutes | Marks: 10

## Scenario
The finance team needs consistent hashing for incoming payments traffic. Other services must retain the default random algorithm.

## Tasks
1. Enable per-Service load-balancing algorithm selection through the existing Cilium Helm release. Keep the global algorithm random. (3)
2. Configure finance/payments-svc to use Maglev. Ensure the configuration takes effect in the datapath, not just Kubernetes metadata. (3)
3. Keep finance/catalog-svc unchanged. Both services must be reachable from the client pod after your change and Cilium must be healthy. (3)
4. Use native Cilium diagnostics to identify the Maglev table for the payments NodePort. Save relevant command output to evidence.txt. (1, manual)

Do not change the deployment selectors or replica counts. Preserve Service type and port. Brief interruption of the target Service is acceptable. Documentation allowed; no hints on the timed attempt.

Run `bash check.sh` from the setup directory when finished. The automated checks award up to 9 marks; the final mark requires manual review. They do not prove the actual live Maglev table or Helm provenance by themselves.

Prerequisites: disposable cluster with Helm-managed Cilium in kube-system, kube-proxy replacement enabled, global random algorithm and per-service selection initially disabled. If baseline differs, use a fresh suitable playground. Setup recreates only the two named lab services and client pod in finance; use no production cluster.
