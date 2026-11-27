# Lab 17: Enable Cilium WireGuard encryption

Environment: `cilium` | Tutorial, not timed.

Enable WireGuard transparent pod traffic encryption and verify Cilium agents report encryption active. Preserve service connectivity. Investigate node encryption support and limitations separately.

## Completion checklist
- Encryption configured
- Agent reports WireGuard
- Service remains available

Run `./lab.sh check 17` from the repository root.
Cluster-wide change. Checker validates configuration, agent state and service reachability; it does not prove all packets are encrypted or node-level encryption. Use cross-node tcpdump/WireGuard counters as follow-up. Run on a disposable dedicated cluster.
