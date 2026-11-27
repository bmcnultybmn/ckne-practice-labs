# Lab 16: Enforce least-privilege network access

Environment: `cilium` | Tutorial, not timed.

Allow only pods labeled role=allowed to access web TCP 80. Deny the other client. Preserve DNS and do not modify client labels.

## Completion checklist
- Policy exists
- Allowed client succeeds
- Denied client still resolves service
- Denied client blocked

Run `./lab.sh check 16` from the repository root.
