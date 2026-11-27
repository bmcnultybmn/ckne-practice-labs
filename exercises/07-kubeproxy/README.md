# Lab 07: Verify kube-proxy replacement

Environment: `cilium` | Tutorial, not timed.

Confirm kube-proxy replacement is enabled; create a ClusterIP Service named web and demonstrate reachability. Save the Cilium status output to status.txt.

## Completion checklist
- No kube-proxy DaemonSet
- Replacement enabled
- Service reachable
- Status saved

Run `./lab.sh check 07` from the repository root.
Verification exercise, not a live migration from kube-proxy.
