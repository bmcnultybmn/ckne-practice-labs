# Lab 02: Inspect IPAM and validate Pod CIDRs

Environment: `cilium` | Tutorial, not timed.

Create a file `answer.env` containing `IPAM_MODE=...`, `POD_CIDR=...` (the first worker node’s IPv4 CIDR) and `POD_IP=...` (the web pod IP). Verify that the allocated address belongs to the CIDR of its scheduled node.

## Completion checklist
- IPAM mode recorded
- First worker CIDR recorded
- Pod IP recorded and inside its own node CIDR

Run `./lab.sh check 02` from the repository root.
Investigation drill; modifying CIDR allocation itself is not covered in this lab.
