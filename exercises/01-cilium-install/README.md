# Lab 01: Install Cilium on an unconfigured cluster

Environment: `bare` | Tutorial, not timed.

Install Cilium using Helm with Kubernetes IPAM and retain kube-proxy. Bring all nodes to Ready and make a test workload operational.

## Completion checklist
- Cilium DaemonSet ready
- All nodes Ready
- Web workload available

Run `./lab.sh check 01` from the repository root.
Use only the dedicated bare cluster. Removing its CNI breaks connectivity until reinstalled.
