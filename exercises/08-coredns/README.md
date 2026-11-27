# Lab 08: Create a custom CoreDNS hostname

Environment: `standard` | Tutorial, not timed.

Add a CoreDNS hosts entry mapping `ckne-web.test` to the web Service IP. Preserve existing Kubernetes DNS, then resolve and reach that hostname from the client.

## Completion checklist
- Custom hostname configured
- Custom hostname works
- Ordinary DNS still works

Run `./lab.sh check 08` from the repository root.
Cluster-wide change: only on disposable playground. Cleanup restores original Corefile; do not run concurrent DNS labs.
